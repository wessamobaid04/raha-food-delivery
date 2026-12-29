import 'package:flutter/foundation.dart';

import 'store.dart';

@immutable
class CartLine {
  const CartLine({required this.item, required this.quantity});

  final MenuItem item;
  final int quantity;

  int get total => item.price * quantity;
}

enum OrderStatus { preparing, onTheWay, delivered, cancelled }

@immutable
class OrderLine {
  const OrderLine({
    required this.name,
    required this.unitPrice,
    required this.quantity,
  });

  factory OrderLine.fromJson(Map<String, Object?> json) => OrderLine(
    name: json['name'] as String,
    unitPrice: json['unitPrice'] as int,
    quantity: json['quantity'] as int,
  );

  final String name;
  final int unitPrice;
  final int quantity;

  Map<String, Object?> toJson() => {
    'name': name,
    'unitPrice': unitPrice,
    'quantity': quantity,
  };
}

/// A placed order. Lines are a snapshot so later menu changes don't alter
/// what was ordered.
@immutable
class Order {
  const Order({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.storePhotoId,
    required this.lines,
    required this.deliveryFee,
    required this.placedAt,
    this.address,
    this.cancelled = false,
  });

  factory Order.fromJson(Map<String, Object?> json) => Order(
    id: json['id'] as String,
    storeId: json['storeId'] as String,
    storeName: json['storeName'] as String,
    storePhotoId: json['storePhotoId'] as String,
    address: json['address'] as String?,
    cancelled: json['cancelled'] as bool? ?? false,
    lines:
        (json['lines'] as List<Object?>)
            .map((l) => OrderLine.fromJson(l! as Map<String, Object?>))
            .toList(),
    deliveryFee: json['deliveryFee'] as int,
    placedAt: DateTime.fromMillisecondsSinceEpoch(
      json['placedAt'] as int,
      isUtc: true,
    ),
  );

  final String id;
  final String storeId;
  final String storeName;
  final String storePhotoId;
  final List<OrderLine> lines;
  final int deliveryFee;
  final DateTime placedAt;

  /// Where the order is delivered; null on orders placed before addresses
  /// were collected.
  final String? address;

  /// True once the person has cancelled the order. Cancelling is only
  /// offered while [statusAt] is still [OrderStatus.preparing] — the same
  /// window real delivery apps give, before the store has started cooking.
  final bool cancelled;

  int get subtotal =>
      lines.fold(0, (sum, line) => sum + line.unitPrice * line.quantity);

  int get total => subtotal + deliveryFee;

  /// There is no live tracking backend yet, so status is estimated from the
  /// time since the order was placed.
  OrderStatus statusAt(DateTime now) {
    if (cancelled) return OrderStatus.cancelled;
    final elapsed = now.difference(placedAt);
    if (elapsed < const Duration(minutes: 15)) return OrderStatus.preparing;
    if (elapsed < estimatedDelivery) return OrderStatus.onTheWay;
    return OrderStatus.delivered;
  }

  /// Whether the order can still be cancelled or have its address changed —
  /// only while the store hasn't started preparing it yet.
  bool canModifyAt(DateTime now) => statusAt(now) == OrderStatus.preparing;

  /// How long an order is assumed to take from placement to the door.
  static const estimatedDelivery = Duration(minutes: 40);

  Order copyWith({String? address, bool? cancelled}) => Order(
    id: id,
    storeId: storeId,
    storeName: storeName,
    storePhotoId: storePhotoId,
    lines: lines,
    deliveryFee: deliveryFee,
    placedAt: placedAt,
    address: address ?? this.address,
    cancelled: cancelled ?? this.cancelled,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'storeId': storeId,
    'storeName': storeName,
    'storePhotoId': storePhotoId,
    if (address != null) 'address': address,
    if (cancelled) 'cancelled': cancelled,
    'lines': lines.map((l) => l.toJson()).toList(),
    'deliveryFee': deliveryFee,
    'placedAt': placedAt.toUtc().millisecondsSinceEpoch,
  };
}
