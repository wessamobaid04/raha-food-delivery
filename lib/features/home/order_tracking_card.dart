import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/pressable.dart';
import '../../data/models/order.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../../state/shell_controller.dart';

/// Shows the newest undelivered order with a progress ring and the minutes
/// left. Collapses to nothing when there is no active order.
class OrderTrackingCard extends StatefulWidget {
  const OrderTrackingCard({super.key});

  @override
  State<OrderTrackingCard> createState() => _OrderTrackingCardState();
}

class _OrderTrackingCardState extends State<OrderTrackingCard> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return ListenableBuilder(
      listenable: scope.orders,
      builder: (context, _) {
        final now = DateTime.now().toUtc();
        Order? active;
        for (final order in scope.orders.orders) {
          if (order.statusAt(now) != OrderStatus.delivered) {
            active = order;
            break;
          }
        }
        return AnimatedSize(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child:
              active == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: _Card(
                      order: active,
                      now: now,
                      onPressed: () => scope.shell.select(AppTab.orders),
                    ),
                  ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.order,
    required this.now,
    required this.onPressed,
  });

  final Order order;
  final DateTime now;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;

    final elapsed = now.difference(order.placedAt);
    final total = Order.estimatedDelivery;
    final progress = (elapsed.inSeconds / total.inSeconds).clamp(0.04, 1.0);
    final minutesLeft = math.max(1, (total - elapsed).inMinutes);
    final title =
        order.statusAt(now) == OrderStatus.preparing
            ? l10n.trackingPreparing
            : l10n.trackingOnTheWay;
    final subtitle = l10n.trackingRemaining(minutesLeft, order.storeName);

    // A solid brown card on cream; a translucent card on the dark background.
    final background = dark ? c.card : Brand.brown;
    const foreground = Brand.cream;
    final muted = Brand.cream.withValues(alpha: 0.7);

    return Pressable(
      onPressed: onPressed,
      pressedScale: 0.98,
      semanticLabel: '$title، $subtitle',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: ShapeDecoration(
          color: background,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(24),
            side: dark ? BorderSide(color: c.glassBorder) : BorderSide.none,
          ),
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder:
                    (context, value, child) => CustomPaint(
                      painter: _RingPainter(
                        progress: value,
                        color: c.highlight,
                        track: Brand.cream.withValues(alpha: 0.16),
                      ),
                      child: child,
                    ),
                child: SizedBox.square(
                  dimension: 58,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$minutesLeft',
                        style: AppText.headline.copyWith(
                          color: foreground,
                          height: 1,
                        ),
                      ),
                      Text(
                        l10n.trackingMinutesShort,
                        style: AppText.caption2.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.headline.copyWith(color: foreground),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.footnote.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              Icon(CupertinoIcons.forward, size: 18, color: c.highlight),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 5.0;
    final rect = (Offset.zero & size).deflate(width / 2);
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      track != oldDelegate.track;
}
