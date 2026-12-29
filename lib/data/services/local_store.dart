import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/order.dart';

/// Persists the signed-in profile and order history on the device.
///
/// Only profile fields are stored — never passwords or auth tokens.
class LocalStore {
  LocalStore(this._prefs);

  static Future<LocalStore> open() async =>
      LocalStore(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _userKey = 'session.user';
  static const _ordersKey = 'orders.history';
  static const _languageKey = 'settings.language';
  static const _themeKey = 'settings.theme';
  static const _addressKey = 'delivery.address';

  AppUser? readUser() {
    final raw = _prefs.getString(_userKey);
    if (raw == null) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object catch (error) {
      debugPrint('Discarding unreadable saved user: $error');
      return null;
    }
  }

  Future<void> writeUser(AppUser? user) async {
    if (user == null) {
      await _prefs.remove(_userKey);
    } else {
      await _prefs.setString(_userKey, jsonEncode(user.toJson()));
    }
  }

  List<Order> readOrders() {
    final raw = _prefs.getString(_ordersKey);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List<Object?>)
          .map((o) => Order.fromJson(o! as Map<String, Object?>))
          .toList();
    } on Object catch (error) {
      debugPrint('Discarding unreadable order history: $error');
      return const [];
    }
  }

  Future<void> writeOrders(List<Order> orders) => _prefs.setString(
    _ordersKey,
    jsonEncode(orders.map((o) => o.toJson()).toList()),
  );

  /// The chosen language code, or null when the person never picked one.
  String? readLanguage() => _prefs.getString(_languageKey);

  Future<void> writeLanguage(String code) =>
      _prefs.setString(_languageKey, code);

  /// 'light' or 'dark', or null to follow the device.
  String? readTheme() => _prefs.getString(_themeKey);

  Future<void> writeTheme(String name) => _prefs.setString(_themeKey, name);

  /// The last delivery address typed at checkout.
  String readAddress() => _prefs.getString(_addressKey) ?? '';

  Future<void> writeAddress(String address) =>
      _prefs.setString(_addressKey, address);
}
