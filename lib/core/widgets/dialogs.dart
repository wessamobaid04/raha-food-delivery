import 'package:flutter/cupertino.dart';

import '../../l10n/l10n.dart';

// Cupertino dialogs ship with negative tracking for SF; Arabic letters must
// stay joined, so every dialog string resets it.
const _arabicSafe = TextStyle(letterSpacing: 0);

/// Shows an iOS alert with a single OK button.
Future<void> showAppAlert(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showCupertinoDialog<void>(
    context: context,
    barrierDismissible: true,
    builder:
        (dialogContext) => CupertinoAlertDialog(
          title: Text(title, style: _arabicSafe),
          content: Text(message, style: _arabicSafe),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(context.l10n.commonOk, style: _arabicSafe),
            ),
          ],
        ),
  );
}

/// Shows an iOS alert with Cancel and a confirming action. Resolves to true
/// only when the person confirms.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final confirmed = await showCupertinoDialog<bool>(
    context: context,
    builder:
        (dialogContext) => CupertinoAlertDialog(
          title: Text(title, style: _arabicSafe),
          content: Text(message, style: _arabicSafe),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                cancelLabel ?? context.l10n.commonCancel,
                style: _arabicSafe,
              ),
            ),
            CupertinoDialogAction(
              isDefaultAction: !destructive,
              isDestructiveAction: destructive,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel, style: _arabicSafe),
            ),
          ],
        ),
  );
  return confirmed ?? false;
}

/// Shows an iOS action sheet to confirm a destructive action.
Future<bool> showDestructiveActionSheet(
  BuildContext context, {
  required String message,
  required String confirmLabel,
}) async {
  final confirmed = await showCupertinoModalPopup<bool>(
    context: context,
    builder:
        (sheetContext) => CupertinoActionSheet(
          message: Text(message, style: _arabicSafe),
          actions: [
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.of(sheetContext).pop(true),
              child: Text(confirmLabel, style: _arabicSafe),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(sheetContext).pop(false),
            child: Text(context.l10n.commonCancel, style: _arabicSafe),
          ),
        ),
  );
  return confirmed ?? false;
}
