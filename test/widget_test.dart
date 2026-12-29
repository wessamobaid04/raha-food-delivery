import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talabat_syria/app.dart';
import 'package:talabat_syria/data/services/auth_api.dart';
import 'package:talabat_syria/data/services/local_store.dart';
import 'package:talabat_syria/l10n/app_localizations.dart';

final l10n = lookupAppLocalizations(const Locale('ar'));

Future<LocalStore> _pumpApp(
  WidgetTester tester, {
  MockClient? client,
  Map<String, Object> prefs = const {},
}) async {
  // An iPhone-sized screen.
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(prefs);
  final store = await LocalStore.open();
  await tester.pumpWidget(
    TalabatApp(
      store: store,
      authApi: AuthApi(
        baseUrl: 'http://test',
        client: client ?? MockClient((_) async => utf8Response('', 500)),
      ),
    ),
  );
  // Let the splash screen finish and hand off.
  // Localizations load asynchronously; give them a frame before the splash
  // screen starts its timer.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 3000));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('lays out right to left in Arabic', (tester) async {
    await _pumpApp(tester);
    final context = tester.element(find.text(l10n.loginTitle));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('signed-out launch shows sign in, and validates input', (
    tester,
  ) async {
    await _pumpApp(tester);
    expect(find.text(l10n.loginTitle), findsOneWidget);

    await tester.tap(find.text(l10n.loginButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.validationPhoneInvalid), findsOneWidget);
    expect(find.text(l10n.validationPasswordRequired), findsOneWidget);
  });

  testWidgets('a saved session skips sign in', (tester) async {
    await _pumpApp(
      tester,
      prefs: {
        'session.user': jsonEncode({'name': 'وسام الدين', 'email': 'w@x.com'}),
      },
    );
    expect(find.text(l10n.searchPlaceholder), findsWidgets);
    expect(find.text(l10n.defaultArea), findsOneWidget);
  });

  testWidgets('signing in opens Home and remembers the person', (tester) async {
    final store = await _pumpApp(
      tester,
      client: MockClient(
        (_) async => utf8Response(
          jsonEncode({
            'user': {'name': 'وسام الدين', 'email': 'w@x.com'},
          }),
          200,
        ),
      ),
    );

    await tester.enterText(find.byType(EditableText).at(0), '0912 345 678');
    await tester.enterText(find.byType(EditableText).at(1), 'secret1');
    await tester.tap(find.text(l10n.loginButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.searchPlaceholder), findsWidgets);
    expect(store.readUser()?.email, 'w@x.com');
  });

  testWidgets('a server that cannot be reached shows a clear message', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      client: MockClient((_) async => throw http.ClientException('refused')),
    );

    await tester.enterText(find.byType(EditableText).at(0), '0912 345 678');
    await tester.enterText(find.byType(EditableText).at(1), 'secret1');
    await tester.tap(find.text(l10n.loginButton));
    await tester.pumpAndSettle();

    expect(find.text(l10n.loginFailedTitle), findsOneWidget);
    expect(find.text(l10n.errorNetwork), findsOneWidget);
  });

  testWidgets('a guest can order from a store and see it in Orders', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.text(l10n.loginContinueAsGuest));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.tabStores));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قهوة مزاج'));
    await tester.pumpAndSettle();

    final cappuccino = find.text('كابتشينو');
    await tester.ensureVisible(cappuccino);
    await tester.pumpAndSettle();
    await tester.tap(cappuccino);
    await tester.pumpAndSettle();

    expect(find.text(l10n.viewCart), findsOneWidget);
    await tester.tap(find.text(l10n.viewCart));
    await tester.pumpAndSettle();

    // 180 for the cappuccino plus 40 delivery.
    await tester.enterText(
      find.byKey(const Key('cart-address')),
      'المزة، شارع الجلاء، بناء 4',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cartPlaceOrder(l10n.price('220'))));
    await tester.pumpAndSettle();
    expect(find.text(l10n.orderPlacedTitle), findsOneWidget);

    await tester.tap(find.text(l10n.orderPlacedTrack));
    await tester.pumpAndSettle();

    expect(find.text(l10n.ordersActive), findsOneWidget);
    expect(find.text(l10n.orderStatusPreparing), findsOneWidget);
  });
}

/// Like `http.Response`, but encodes the body as UTF-8 so Arabic is allowed.
http.Response utf8Response(String body, int statusCode) =>
    http.Response.bytes(utf8.encode(body), statusCode);
