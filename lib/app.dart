import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/theme_reveal.dart';
import 'data/services/auth_api.dart';
import 'data/services/local_store.dart';
import 'features/splash/splash_screen.dart';
import 'l10n/l10n.dart';
import 'state/app_scope.dart';
import 'state/cart_controller.dart';
import 'state/orders_controller.dart';
import 'state/session_controller.dart';
import 'state/settings_controller.dart';
import 'state/shell_controller.dart';

class TalabatApp extends StatefulWidget {
  const TalabatApp({super.key, required this.store, this.authApi});

  final LocalStore store;

  /// Injected in tests; defaults to the real backend client.
  final AuthApi? authApi;

  @override
  State<TalabatApp> createState() => _TalabatAppState();
}

class _TalabatAppState extends State<TalabatApp> {
  late final AuthApi _authApi = widget.authApi ?? AuthApi();
  late final SessionController _session = SessionController(widget.store);
  late final OrdersController _orders = OrdersController(widget.store);
  final CartController _cart = CartController();
  final ShellController _shell = ShellController();
  late final SettingsController _settings = SettingsController(widget.store);

  @override
  void dispose() {
    _session.dispose();
    _orders.dispose();
    _cart.dispose();
    _shell.dispose();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      authApi: _authApi,
      session: _session,
      cart: _cart,
      orders: _orders,
      shell: _shell,
      settings: _settings,
      child: ListenableBuilder(
        listenable: _settings,
        builder:
            (context, _) => MaterialApp(
              onGenerateTitle: (context) => context.l10n.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: _settings.themeMode,
              // ThemeReveal animates the change itself, so the colors
              // underneath switch at once.
              themeAnimationDuration: Duration.zero,
              builder: (context, child) => ThemeReveal(child: child!),
              locale: _settings.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                ...AppLocalizations.localizationsDelegates,
                // Country names in the phone-number country picker.
                CountryLocalizations.delegate,
              ],
              home: const SplashScreen(),
            ),
      ),
    );
  }
}
