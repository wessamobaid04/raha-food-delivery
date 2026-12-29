import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../data/models/order.dart';
import '../../l10n/l10n.dart';

/// Celebrates a placed order: a card springs up, a ring closes and a check
/// mark draws itself. Resolves to true when the person chooses to track
/// the order.
Future<bool> showOrderSuccess(BuildContext context, Order order) async {
  HapticFeedback.heavyImpact();
  final track = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.commonClose,
    barrierColor: const Color(0x8A000000),
    transitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (context, _, _) => _OrderSuccessCard(order: order),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.8, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
  return track ?? false;
}

class _OrderSuccessCard extends StatefulWidget {
  const _OrderSuccessCard({required this.order});

  final Order order;

  @override
  State<_OrderSuccessCard> createState() => _OrderSuccessCardState();
}

class _OrderSuccessCardState extends State<_OrderSuccessCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Material(
            color: c.card,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(32),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(
                    size: const Size.square(92),
                    painter: _CheckPainter(
                      progress: _controller,
                      ring: c.highlight,
                      fill: c.accentSoft,
                      check: c.label,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.orderPlacedTitle,
                    textAlign: TextAlign.center,
                    style: AppText.title2.copyWith(color: c.label),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.orderPlacedMessage(widget.order.storeName),
                    textAlign: TextAlign.center,
                    style: AppText.subheadline.copyWith(
                      color: c.secondaryLabel,
                    ),
                  ),
                  const SizedBox(height: 22),
                  AppButton.filled(
                    label: l10n.orderPlacedTrack,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                  AppButton.plain(
                    label: l10n.commonOk,
                    color: c.secondaryLabel,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A ring that closes clockwise, then a check mark that draws itself.
class _CheckPainter extends CustomPainter {
  _CheckPainter({
    required this.progress,
    required this.ring,
    required this.fill,
    required this.check,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color ring;
  final Color fill;
  final Color check;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 4;
    final ringT = Curves.easeOutCubic.transform((t / 0.6).clamp(0.0, 1.0));
    final checkT = Curves.easeOutCubic.transform(
      ((t - 0.5) / 0.5).clamp(0.0, 1.0),
    );

    canvas.drawCircle(center, radius * ringT, Paint()..color = fill);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * ringT,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = ring,
    );

    if (checkT <= 0) return;
    final w = size.width;
    final path =
        Path()
          ..moveTo(w * 0.30, w * 0.52)
          ..lineTo(w * 0.44, w * 0.66)
          ..lineTo(w * 0.71, w * 0.37);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * checkT),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = check,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) =>
      ring != oldDelegate.ring ||
      fill != oldDelegate.fill ||
      check != oldDelegate.check;
}
