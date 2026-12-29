import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The Raha logo: «راحه» in square Kufic on a brown stamp, with a rocking
/// chair in the corner. Drawn in code so it stays sharp at any size; the
/// same artwork lives in `assets/brand/raha_logo.svg`.
///
/// Pass [drawing] to have the strokes write themselves on: the letters
/// first, then the chair, then its blue rocker.
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 96, this.drawing});

  final double size;

  /// 0 shows an empty stamp, 1 the finished logo. Null means finished.
  final Animation<double>? drawing;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      size: Size.square(size),
      painter: _RahaMarkPainter(outlined: dark, drawing: drawing),
    );
  }
}

class _RahaMarkPainter extends CustomPainter {
  _RahaMarkPainter({required this.outlined, this.drawing})
    : super(repaint: drawing);

  /// On dark backgrounds the brown stamp needs a faint edge to stand out.
  final bool outlined;
  final Animation<double>? drawing;

  static final Path _letters =
      Path()
        // ر
        ..moveTo(84, 18)
        ..lineTo(84, 44)
        ..lineTo(52, 44)
        // ا
        ..moveTo(66, 14)
        ..lineTo(66, 30)
        // حه
        ..moveTo(58, 60)
        ..lineTo(84, 60)
        ..lineTo(84, 84)
        ..lineTo(16, 84)
        ..lineTo(16, 62)
        ..lineTo(40, 62)
        ..lineTo(40, 84);

  static final Path _chair =
      Path()
        ..moveTo(20, 14)
        ..lineTo(24, 33)
        ..lineTo(40, 33)
        ..moveTo(24, 33)
        ..lineTo(24, 40)
        ..moveTo(40, 33)
        ..lineTo(40, 40);

  static final Path _rocker =
      Path()
        ..moveTo(14, 39)
        ..quadraticBezierTo(31, 50, 46, 38);

  /// The first [fraction] of [path], measured along its length across all
  /// of its separate strokes.
  static Path _trim(Path path, double fraction) {
    if (fraction >= 1) return path;
    final result = Path();
    if (fraction <= 0) return result;
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
    var remaining = total * fraction;
    for (final PathMetric metric in metrics) {
      if (remaining <= 0) break;
      final take = remaining < metric.length ? remaining : metric.length;
      result.addPath(metric.extractPath(0, take), Offset.zero);
      remaining -= take;
    }
    return result;
  }

  /// Maps overall progress onto one stroke group's own 0–1 window.
  static double _window(double t, double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    // The artwork is authored on a 100×100 grid.
    canvas.scale(size.width / 100);
    final t = drawing?.value ?? 1;

    final stamp = RRect.fromRectAndRadius(
      const Rect.fromLTWH(1, 1, 98, 98),
      const Radius.circular(22),
    );
    canvas.drawRRect(stamp, Paint()..color = Brand.brown);
    if (outlined) {
      canvas.drawRRect(
        stamp,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Brand.cream.withValues(alpha: 0.18),
      );
    }

    Paint stroke(Color color, double width) =>
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color;

    canvas.drawPath(
      _trim(_letters, Curves.easeInOut.transform(_window(t, 0, 0.62))),
      stroke(Brand.cream, 9),
    );
    canvas.drawPath(
      _trim(_chair, Curves.easeOut.transform(_window(t, 0.55, 0.85))),
      stroke(Brand.cream, 4.5),
    );
    canvas.drawPath(
      _trim(_rocker, Curves.easeOut.transform(_window(t, 0.8, 1))),
      stroke(Brand.blue, 4.5),
    );
  }

  @override
  bool shouldRepaint(_RahaMarkPainter oldDelegate) =>
      outlined != oldDelegate.outlined || drawing != oldDelegate.drawing;
}

/// The logo as a button that rocks back and forth like its chair when
/// tapped, then settles.
class RockingAppMark extends StatefulWidget {
  const RockingAppMark({super.key, this.size = 44, this.semanticLabel});

  final double size;
  final String? semanticLabel;

  @override
  State<RockingAppMark> createState() => _RockingAppMarkState();
}

class _RockingAppMarkState extends State<RockingAppMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
    value: 1,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTap: () {
          if (!MediaQuery.disableAnimationsOf(context)) {
            _controller.forward(from: 0);
          }
        },
        child: AnimatedBuilder(
          animation: _controller,
          builder:
              (context, child) => Transform.rotate(
                angle: rockingAngle(_controller.value),
                alignment: Alignment.bottomCenter,
                child: child,
              ),
          child: AppMark(size: widget.size),
        ),
      ),
    );
  }
}

/// A damped swing: three rocks that die away as [t] goes from 0 to 1.
double rockingAngle(double t, {double amplitude = 0.2}) =>
    amplitude * (1 - t) * (1 - t) * math.sin(t * math.pi * 6);
