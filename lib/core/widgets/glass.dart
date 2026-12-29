import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A blurred, translucent surface for controls that float above content,
/// such as the tab bar and the cart bar.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.tint,
    this.blur = 24,
    this.shadow = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final Color? tint;
  final double blur;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow:
            shadow
                ? [
                  BoxShadow(
                    color: c.shadow,
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ]
                : null,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tint ?? c.glass,
              borderRadius: borderRadius,
              border: Border.all(color: c.glassBorder, width: 0.5),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
