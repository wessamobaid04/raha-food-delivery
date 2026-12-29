import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Formats an amount in Syrian pounds, e.g. `1,250 ل.س`.
  String price(int amount) {
    final formatted = NumberFormat.decimalPattern(
      l10n.localeName,
    ).format(amount);
    return l10n.price(formatted);
  }

  /// Formats a rating such as `4.8`.
  String rating(double value) =>
      NumberFormat('0.0', l10n.localeName).format(value);
}
