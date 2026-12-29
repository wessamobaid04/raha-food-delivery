import 'package:flutter/foundation.dart';

import '../data/models/order.dart';
import '../data/models/store.dart';

/// The cart holds items from one store at a time.
class CartController extends ChangeNotifier {
  Store? _store;
  final _quantities = <String, int>{};

  Store? get store => _store;
  bool get isEmpty => _quantities.isEmpty;

  int get itemCount => _quantities.values.fold(0, (sum, q) => sum + q);

  List<CartLine> get lines => [
    for (final MapEntry(key: id, value: quantity) in _quantities.entries)
      if (_store?.itemById(id) case final item?)
        CartLine(item: item, quantity: quantity),
  ];

  int get subtotal => lines.fold(0, (sum, line) => sum + line.total);

  int get deliveryFee => _store?.deliveryFee ?? 0;

  int get total => subtotal + deliveryFee;

  /// How much more is needed to reach the store's minimum order, or zero.
  int get shortOfMinimum {
    final minimum = _store?.minimumOrder ?? 0;
    return subtotal >= minimum ? 0 : minimum - subtotal;
  }

  int quantityOf(Store store, MenuItem item) =>
      _store?.id == store.id ? _quantities[item.id] ?? 0 : 0;

  /// Whether adding from [store] would replace a cart from another store.
  bool conflictsWith(Store store) =>
      _store != null && _store!.id != store.id && !isEmpty;

  /// Adds one [item]. When the cart belongs to another store it is emptied
  /// first, so check [conflictsWith] and confirm with the person before.
  void add(Store store, MenuItem item) {
    if (_store?.id != store.id) {
      _quantities.clear();
      _store = store;
    }
    _quantities.update(item.id, (q) => q + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void remove(MenuItem item) {
    final quantity = _quantities[item.id];
    if (quantity == null) return;
    if (quantity <= 1) {
      _quantities.remove(item.id);
      if (_quantities.isEmpty) _store = null;
    } else {
      _quantities[item.id] = quantity - 1;
    }
    notifyListeners();
  }

  void clear() {
    if (_store == null && _quantities.isEmpty) return;
    _quantities.clear();
    _store = null;
    notifyListeners();
  }
}
