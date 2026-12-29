import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/pressable.dart';

class GlassTabItem {
  const GlassTabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// A floating tab bar on a translucent, blurred capsule, after the iOS 26
/// tab bar. It mirrors automatically in right-to-left layouts.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<GlassTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final c = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          20,
          0,
          20,
          math.max(bottomInset, 14),
        ),
        child: Glass(
          borderRadius: BorderRadius.circular(34),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Stack(
              children: [
                // One pill that slides between tabs with a little overshoot.
                Positioned.fill(
                  child: AnimatedAlign(
                    alignment: AlignmentDirectional(
                      -1 + 2 * currentIndex / (items.length - 1),
                      0,
                    ),
                    duration:
                        reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 420),
                    curve: Curves.easeOutBack,
                    child: FractionallySizedBox(
                      widthFactor: 1 / items.length,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: c.fill,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: _TabButton(
                          item: items[i],
                          selected: i == currentIndex,
                          onPressed: () => onSelected(i),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onPressed,
  });

  final GlassTabItem item;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.accent : c.label;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Pressable(
      onPressed: onPressed,
      pressedScale: 0.92,
      selected: selected,
      semanticLabel: item.label,
      child: AnimatedContainer(
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: ShapeDecoration(
          color: Colors.transparent,
          shape: const StadiumBorder(),
        ),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.16 : 1,
                duration:
                    reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 380),
                curve: Curves.easeOutBack,
                child: Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 24,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption2.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
