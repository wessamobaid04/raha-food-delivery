import 'package:flutter/foundation.dart';

import '../data/models/store.dart';

enum AppTab { home, stores, orders, account }

/// Lets any screen switch tabs or open the store list pre-filtered.
class ShellController extends ChangeNotifier {
  AppTab _tab = AppTab.home;
  StoreCategory? _storeCategory;
  int _searchFocusRequests = 0;

  AppTab get tab => _tab;
  StoreCategory? get storeCategory => _storeCategory;

  /// Increments each time a screen asks for the store search field to be
  /// focused; the stores tab reacts when the value changes.
  int get searchFocusRequests => _searchFocusRequests;

  void select(AppTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }

  void setStoreCategory(StoreCategory? category) {
    if (_storeCategory == category) return;
    _storeCategory = category;
    notifyListeners();
  }

  void openStores({StoreCategory? category, bool focusSearch = false}) {
    _tab = AppTab.stores;
    _storeCategory = category;
    if (focusSearch) _searchFocusRequests++;
    notifyListeners();
  }

  void reset() {
    _tab = AppTab.home;
    _storeCategory = null;
    notifyListeners();
  }
}
