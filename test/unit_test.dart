import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talabat_syria/data/catalog.dart';
import 'package:talabat_syria/data/models/order.dart';
import 'package:talabat_syria/data/models/store.dart';
import 'package:talabat_syria/data/services/auth_api.dart';
import 'package:talabat_syria/data/services/local_store.dart';
import 'package:talabat_syria/features/auth/auth_validators.dart';
import 'package:talabat_syria/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:talabat_syria/state/cart_controller.dart';
import 'package:talabat_syria/state/orders_controller.dart';

void main() {
  final cafe = Catalog.storeById('mazaj');
  final burgers = Catalog.storeById('burger-house');
  final yasmine = Catalog.storeById('yasmine');

  group('CartController', () {
    test('sums quantities, subtotal and delivery fee', () {
      final cart = CartController();
      final cappuccino = cafe.itemById('mz-cappuccino')!;
      final cookies = cafe.itemById('mz-cookies')!;

      cart
        ..add(cafe, cappuccino)
        ..add(cafe, cappuccino)
        ..add(cafe, cookies);

      expect(cart.itemCount, 3);
      expect(cart.subtotal, cappuccino.price * 2 + cookies.price);
      expect(cart.total, cart.subtotal + cafe.deliveryFee);
      expect(cart.quantityOf(cafe, cappuccino), 2);
    });

    test('removing the last item empties the cart', () {
      final cart = CartController();
      final latte = cafe.itemById('mz-latte')!;
      cart
        ..add(cafe, latte)
        ..remove(latte);

      expect(cart.isEmpty, isTrue);
      expect(cart.store, isNull);
    });

    test('flags and resolves a conflict with another store', () {
      final cart = CartController()..add(cafe, cafe.items.first);

      expect(cart.conflictsWith(burgers), isTrue);
      expect(cart.conflictsWith(cafe), isFalse);

      cart.add(burgers, burgers.items.first);
      expect(cart.store!.id, burgers.id);
      expect(cart.itemCount, 1);
    });

    test('reports how far the cart is below the minimum order', () {
      final cart =
          CartController()..add(yasmine, yasmine.itemById('ys-cupcake')!);
      expect(cart.shortOfMinimum, yasmine.minimumOrder - 120);
    });
  });

  group('Catalog.search', () {
    test('matches store names regardless of letter forms', () {
      final results = Catalog.search('الشامى');
      expect(results.map((r) => r.store.id), ['al-shami']);
    });

    test('matches dishes and reports which one matched', () {
      final results = Catalog.search('فتوش');
      expect(results.single.store.id, 'al-shami');
      expect(results.single.matchedDish, 'فتوش');
    });

    test('filters by category', () {
      final results = Catalog.search('', category: StoreCategory.cafes);
      expect(results.map((r) => r.store.id), ['mazaj']);
    });
  });

  group('AuthApi', () {
    test('parses the user from a successful login', () async {
      final api = AuthApi(
        baseUrl: 'http://test',
        client: MockClient((request) async {
          expect(request.url.path, '/api/user/login');
          expect(jsonDecode(request.body), {
            'identifier': 'a@b.com',
            'password': 'secret1',
          });
          return utf8Response(
            jsonEncode({
              'user': {'name': 'وسام الدين', 'email': 'a@b.com'},
            }),
            200,
          );
        }),
      );

      final user = await api.login(identifier: 'a@b.com', password: 'secret1');
      expect(user.name, 'وسام الدين');
      expect(user.firstName, 'وسام');
    });

    test('surfaces the server message on failure', () async {
      final api = AuthApi(
        baseUrl: 'http://test',
        client: MockClient(
          (_) async =>
              utf8Response(jsonEncode({'msg': 'الحساب غير موجود'}), 400),
        ),
      );

      expect(
        () => api.login(identifier: 'a@b.com', password: 'secret1'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiErrorKind.server)
              .having((e) => e.serverMessage, 'message', 'الحساب غير موجود'),
        ),
      );
    });

    test('maps connection failures to a network error', () async {
      final api = AuthApi(
        baseUrl: 'http://test',
        client: MockClient((_) async => throw http.ClientException('refused')),
      );

      expect(
        () => api.login(identifier: 'a@b.com', password: 'secret1'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.network,
          ),
        ),
      );
    });

    test('tolerates a non-JSON error page', () async {
      final api = AuthApi(
        baseUrl: 'http://test',
        client: MockClient((_) async => utf8Response('<html>502</html>', 502)),
      );

      expect(
        () => api.login(identifier: 'a@b.com', password: 'secret1'),
        throwsA(
          isA<ApiException>().having((e) => e.serverMessage, 'message', isNull),
        ),
      );
    });
  });

  group('AuthValidators', () {
    final validators = AuthValidators(
      lookupAppLocalizations(const Locale('ar')),
    );

    test('accepts Syrian mobile formats, including Arabic digits', () {
      for (final phone in ['0912345678', '+963912345678', '٠٩١٢ ٣٤٥ ٦٧٨']) {
        expect(validators.phone(phone), isNull, reason: phone);
      }
      expect(validators.phone('12345'), isNotNull);
    });

    test('accepts any well-formed email', () {
      expect(validators.email('name@example.sy'), isNull);
      expect(validators.email('not-an-email'), isNotNull);
    });
  });

  test('orders survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();
    final cart = CartController()..add(cafe, cafe.itemById('mz-latte')!);
    final placed = OrdersController(store).place(cart);
    await Future<void>.delayed(Duration.zero);

    final restored = OrdersController(store).orders;
    expect(restored.single.id, placed.id);
    expect(restored.single.total, placed.total);
  });

  group('order cancellation and editing', () {
    late LocalStore store;
    late OrdersController orders;
    late String orderId;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      store = await LocalStore.open();
      orders = OrdersController(store);
      final cart = CartController()..add(cafe, cafe.itemById('mz-latte')!);
      orderId =
          orders
              .place(
                cart,
                address: 'مزة، شارع ١',
                now: DateTime.utc(2026, 1, 1, 12),
              )
              .id;
    });

    test('can be cancelled while still preparing', () {
      final now = DateTime.utc(2026, 1, 1, 12, 5);
      expect(orders.orders.single.canModifyAt(now), isTrue);

      orders.cancelOrder(orderId);

      final order = orders.orders.single;
      expect(order.cancelled, isTrue);
      expect(order.statusAt(now), OrderStatus.cancelled);
      // Cancelled orders no longer count toward spending or reward points.
      expect(orders.totalSpent, 0);
      expect(orders.rewardPoints, 0);
    });

    test('cannot be cancelled once it is on the way', () {
      final onTheWay = DateTime.utc(2026, 1, 1, 12, 20);
      expect(orders.orders.single.canModifyAt(onTheWay), isFalse);
      // The UI checks canModifyAt before offering cancel; the controller
      // itself still only flips the flag, which the UI won't call here.
    });

    test('the delivery address can be changed while preparing', () {
      orders.updateOrderAddress(orderId, 'كفرسوسة، بناء ٥');
      expect(orders.orders.single.address, 'كفرسوسة، بناء ٥');
    });
  });
}

/// Like `http.Response`, but encodes the body as UTF-8 so Arabic is allowed.
http.Response utf8Response(String body, int statusCode) =>
    http.Response.bytes(utf8.encode(body), statusCode);
