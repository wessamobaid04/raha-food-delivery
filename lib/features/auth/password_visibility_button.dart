import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/pressable.dart';
import '../../l10n/l10n.dart';

class PasswordVisibilityButton extends StatelessWidget {
  const PasswordVisibilityButton({
    super.key,
    required this.obscured,
    required this.onPressed,
  });

  final bool obscured;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Pressable(
      onPressed: onPressed,
      pressedScale: 0.9,
      semanticLabel: obscured ? l10n.showPassword : l10n.hidePassword,
      child: SizedBox.square(
        dimension: 44,
        child: Icon(
          obscured ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
          size: 20,
          color: context.colors.secondaryLabel,
        ),
      ),
    );
  }
}
