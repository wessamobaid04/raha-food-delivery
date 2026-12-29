import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_photo.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/grouped_section.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../data/models/store.dart';
import '../../../l10n/l10n.dart';
import '../../../state/app_scope.dart';

/// Adds [item] to the cart, first asking to replace a cart that holds items
/// from a different store.
Future<void> addToCart(BuildContext context, Store store, MenuItem item) async {
  final cart = AppScope.of(context).cart;
  if (cart.conflictsWith(store)) {
    final l10n = context.l10n;
    final replace = await showConfirmDialog(
      context,
      title: l10n.newCartTitle,
      message: l10n.newCartMessage(cart.store!.name, store.name),
      confirmLabel: l10n.newCartConfirm,
      destructive: true,
    );
    if (!replace) return;
  }
  HapticFeedback.lightImpact();
  cart.add(store, item);
}

class MenuItemTile extends StatelessWidget {
  const MenuItemTile({super.key, required this.store, required this.item});

  final Store store;
  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final cart = AppScope.of(context).cart;

    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final quantity = cart.quantityOf(store, item);
        return GroupedTile(
          onTap: () => addToCart(context, store, item),
          semanticLabel: l10n.addToCart(item.name),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: AppText.headline.copyWith(color: c.label),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.subheadline.copyWith(
                          color: c.secondaryLabel,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.price(item.price),
                              style: AppText.callout.copyWith(
                                color: c.label,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder:
                                (child, animation) => ScaleTransition(
                                  scale: animation,
                                  child: child,
                                ),
                            child:
                                quantity > 0
                                    ? QuantityStepper(
                                      key: const ValueKey('stepper'),
                                      quantity: quantity,
                                      onIncrement: () {
                                        HapticFeedback.lightImpact();
                                        cart.add(store, item);
                                      },
                                      onDecrement: () {
                                        HapticFeedback.selectionClick();
                                        cart.remove(item);
                                      },
                                    )
                                    : const SizedBox(
                                      key: ValueKey('none'),
                                      height: 40,
                                    ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                SizedBox.square(
                  dimension: 100,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: ClipRSuperellipse(
                          borderRadius: BorderRadius.circular(16),
                          child: AppPhoto(item.photoId, width: 100),
                        ),
                      ),
                      PositionedDirectional(
                        end: 1,
                        bottom: 1,
                        child: _AddBadge(
                          quantity: quantity,
                          semanticLabel: l10n.addToCart(item.name),
                          onPressed: () => addToCart(context, store, item),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A round + on the dish photo; shows the count once the dish is in the cart.
class _AddBadge extends StatelessWidget {
  const _AddBadge({
    required this.quantity,
    required this.semanticLabel,
    required this.onPressed,
  });

  final int quantity;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inCart = quantity > 0;
    return Pressable(
      onPressed: onPressed,
      pressedScale: 0.88,
      semanticLabel: semanticLabel,
      // 44×44 hit target around a 34pt visible circle.
      child: SizedBox.square(
        dimension: 44,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: inCart ? c.accent : c.elevatedCard,
              shape: const CircleBorder(),
              shadows: [
                BoxShadow(
                  color: c.shadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ExcludeSemantics(
              child:
                  inCart
                      ? Text(
                        '$quantity',
                        style: AppText.subheadline.copyWith(
                          color: c.onAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                      : Icon(CupertinoIcons.plus, size: 18, color: c.accent),
            ),
          ),
        ),
      ),
    );
  }
}
