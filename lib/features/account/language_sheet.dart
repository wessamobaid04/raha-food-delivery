import 'package:flutter/cupertino.dart';

import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';

/// Lets the person switch between Arabic and English. The whole app,
/// including its layout direction, follows immediately.
Future<void> showLanguageSheet(BuildContext context) {
  final settings = AppScope.of(context).settings;
  final l10n = context.l10n;
  const style = TextStyle(letterSpacing: 0);

  Widget option(String label, Locale locale) => CupertinoActionSheetAction(
    isDefaultAction: settings.locale == locale,
    onPressed: () {
      Navigator.of(context, rootNavigator: true).pop();
      settings.setLocale(locale);
    },
    child: Text(label, style: style),
  );

  return showCupertinoModalPopup<void>(
    context: context,
    builder:
        (sheetContext) => CupertinoActionSheet(
          title: Text(l10n.accountLanguage, style: style),
          actions: [
            option(l10n.languageArabic, const Locale('ar')),
            option(l10n.languageEnglish, const Locale('en')),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.of(sheetContext).pop(),
            child: Text(l10n.commonCancel, style: style),
          ),
        ),
  );
}
