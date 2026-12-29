import 'package:flutter/widgets.dart';

import '../data/services/auth_api.dart';
import 'cart_controller.dart';
import 'orders_controller.dart';
import 'session_controller.dart';
import 'settings_controller.dart';
import 'shell_controller.dart';

/// Provides the app-wide controllers to the widget tree. The controllers
/// themselves are listenable; widgets rebuild by listening to them, not to
/// this scope.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.authApi,
    required this.session,
    required this.cart,
    required this.orders,
    required this.shell,
    required this.settings,
    required super.child,
  });

  final AuthApi authApi;
  final SessionController session;
  final CartController cart;
  final OrdersController orders;
  final ShellController shell;
  final SettingsController settings;

  static AppScope of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in context');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      authApi != oldWidget.authApi ||
      session != oldWidget.session ||
      cart != oldWidget.cart ||
      orders != oldWidget.orders ||
      shell != oldWidget.shell ||
      settings != oldWidget.settings;
}
