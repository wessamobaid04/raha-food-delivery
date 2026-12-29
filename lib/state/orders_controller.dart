import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/order.dart';
import '../data/services/local_store.dart';
import 'cart_controller.dart';

class OrdersController extends ChangeNotifier {
  OrdersController(this._store) : _orders = [..._store.readOrders()];

  final LocalStore _store;
  final List<Order> _orders;

  /// Newest first.
  List<Order> get orders => List.unmodifiable(_orders);

  int get totalSpent => _orders
      .where((order) => !order.cancelled)
      .fold(0, (sum, order) => sum + order.total);

  /// One reward point for every 100 pounds spent.
  int get rewardPoints => totalSpent ~/ 100;

  /// Records the cart's contents as a new order. The caller empties the
  /// cart when appropriate.
  Order place(CartController cart, {String? address, DateTime? now}) {
    final store = cart.store;
    if (store == null || cart.isEmpty) {
      throw StateError('Cannot place an order from an empty cart.');
    }
    final placedAt = (now ?? DateTime.now()).toUtc();
    final order = Order(
      id: placedAt.microsecondsSinceEpoch.toRadixString(36),
      storeId: store.id,
      storeName: store.name,
      storePhotoId: store.coverPhotoId,
      lines: [
        for (final line in cart.lines)
          OrderLine(
            name: line.item.name,
            unitPrice: line.item.price,
            quantity: line.quantity,
          ),
      ],
      deliveryFee: store.deliveryFee,
      placedAt: placedAt,
      address: address,
    );
    _orders.insert(0, order);
    notifyListeners();
    unawaited(_store.writeOrders(_orders));
    return order;
  }

  /// Cancels an order. Only meaningful while [Order.canModifyAt] is still
  /// true; callers check that before offering the action.
  void cancelOrder(String orderId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) throw StateError('Order not found: $orderId');
    _orders[index] = _orders[index].copyWith(cancelled: true);
    notifyListeners();
    unawaited(_store.writeOrders(_orders));
  }

  /// Updates where an order is delivered to. Only meaningful while
  /// [Order.canModifyAt] is still true.
  void updateOrderAddress(String orderId, String address) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) throw StateError('Order not found: $orderId');
    _orders[index] = _orders[index].copyWith(address: address);
    notifyListeners();
    unawaited(_store.writeOrders(_orders));
  }

  Future<void> clear() async {
    _orders.clear();
    notifyListeners();
    await _store.writeOrders(_orders);
  }
}
