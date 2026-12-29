import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'pressable.dart';

enum _Variant { filled, tinted, plain }

/// Capsule button in the three iOS emphasis levels: filled, tinted and plain.
class AppButton extends StatelessWidget {
  const AppButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : _variant = _Variant.filled,
       color = null;

  const AppButton.tinted({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : _variant = _Variant.tinted,
       color = null;

  const AppButton.plain({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
  }) : _variant = _Variant.plain,
       loading = false,
       expand = false;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;

  /// Overrides the label color of a plain button.
  final Color? color;
  final _Variant _variant;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null && !loading;

    final (Color background, Color foreground) = switch (_variant) {
      _Variant.filled when onPressed == null => (c.fill, c.tertiaryLabel),
      _Variant.filled => (c.accent, c.onAccent),
      _Variant.tinted => (c.accentSoft, c.accent),
      _Variant.plain => (
        Colors.transparent,
        onPressed == null ? c.tertiaryLabel : (color ?? c.accent),
      ),
    };

    final content =
        loading
            ? CupertinoActivityIndicator(color: foreground)
            : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: foreground),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppText.headline.copyWith(color: foreground),
                  ),
                ),
              ],
            );

    final isPlain = _variant == _Variant.plain;
    return Pressable(
      onPressed: enabled ? onPressed : null,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: BoxConstraints(
          minHeight: isPlain ? 44 : 52,
          minWidth: expand ? double.infinity : 44,
        ),
        padding: EdgeInsets.symmetric(horizontal: isPlain ? 8 : 24),
        decoration: ShapeDecoration(
          color: background,
          shape: const StadiumBorder(),
        ),
        alignment: Alignment.center,
        child: ExcludeSemantics(child: content),
      ),
    );
  }
}

/// A round icon-only button, used for close and back actions.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.background,
    this.foreground,
    this.size = 36,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String semanticLabel;
  final Color? background;
  final Color? foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onPressed: onPressed,
      pressedScale: 0.9,
      semanticLabel: semanticLabel,
      // Keep the hit target at 44×44 even when the visible circle is smaller.
      child: SizedBox.square(
        dimension: size < 44 ? 44 : size,
        child: Center(
          child: Container(
            width: size,
            height: size,
            decoration: ShapeDecoration(
              color: background ?? c.fill,
              shape: const CircleBorder(),
            ),
            child: Icon(icon, size: size * 0.5, color: foreground ?? c.label),
          ),
        ),
      ),
    );
  }
}
