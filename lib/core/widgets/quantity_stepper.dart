import 'package:flutter/cupertino.dart';

import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'pressable.dart';

/// A compact − count + capsule. At a quantity of one, the minus becomes a
/// trash icon so it is clear the next tap removes the item.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Container(
      height: 40,
      decoration: ShapeDecoration(color: c.fill, shape: const StadiumBorder()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: quantity <= 1 ? CupertinoIcons.trash : CupertinoIcons.minus,
            color: quantity <= 1 ? c.destructive : c.label,
            semanticLabel: l10n.decreaseQuantity,
            onPressed: onDecrement,
          ),
          Semantics(
            label: l10n.quantityValue(quantity),
            excludeSemantics: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 22),
              child: Text(
                '$quantity',
                textAlign: TextAlign.center,
                style: AppText.headline.copyWith(color: c.label),
              ),
            ),
          ),
          _StepButton(
            icon: CupertinoIcons.plus,
            color: c.label,
            semanticLabel: l10n.increaseQuantity,
            onPressed: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.color,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onPressed,
      pressedScale: 0.85,
      semanticLabel: semanticLabel,
      child: SizedBox(
        width: 44,
        height: 40,
        child: Icon(icon, size: 17, color: color),
      ),
    );
  }
}
