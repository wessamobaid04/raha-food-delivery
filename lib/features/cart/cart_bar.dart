import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/pressable.dart';
import '../../data/models/store.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';

/// Floats at the bottom of a store page while its cart has items.
class CartBar extends StatelessWidget {
  const CartBar({super.key, required this.store, required this.onPressed});

  final Store store;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final cart = AppScope.of(context).cart;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 320);

    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final visible = cart.store?.id == store.id && !cart.isEmpty;
        return IgnorePointer(
          ignoring: !visible,
          child: AnimatedSlide(
            offset: visible ? Offset.zero : const Offset(0, 1.4),
            duration: duration,
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: duration,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  16,
                  0,
                  16,
                  math.max(bottomInset, 16),
                ),
                child: Pressable(
                  onPressed: onPressed,
                  pressedScale: 0.98,
                  semanticLabel:
                      '${l10n.viewCart}، ${l10n.cartItemsCount(cart.itemCount)}، ${context.price(cart.subtotal)}',
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 58),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: ShapeDecoration(
                      color: c.accent,
                      shape: const StadiumBorder(),
                      shadows: [
                        BoxShadow(
                          color: c.accent.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ExcludeSemantics(
                      child: Row(
                        children: [
                          Container(
                            constraints: const BoxConstraints(minWidth: 38),
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            alignment: Alignment.center,
                            decoration: ShapeDecoration(
                              color: c.onAccent.withValues(alpha: 0.22),
                              shape: const StadiumBorder(),
                            ),
                            // The count pops each time it changes.
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey(cart.itemCount),
                              tween: Tween(begin: 1.6, end: 1),
                              duration: const Duration(milliseconds: 380),
                              curve: Curves.easeOutBack,
                              builder:
                                  (context, scale, child) => Transform.scale(
                                    scale: scale,
                                    child: child,
                                  ),
                              child: Text(
                                '${cart.itemCount}',
                                style: AppText.headline.copyWith(
                                  color: c.onAccent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.viewCart,
                              style: AppText.headline.copyWith(
                                color: c.onAccent,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 10),
                            child: Text(
                              context.price(cart.subtotal),
                              style: AppText.headline.copyWith(
                                color: c.onAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
