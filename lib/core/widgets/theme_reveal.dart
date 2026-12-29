import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Animates a light/dark switch as a circle of the new theme spreading out
/// from the control that was tapped.
///
/// It takes a picture of the app in the old theme, lets the theme change
/// underneath, then cuts a growing hole in the picture so the new theme
/// shows through. Wrap the whole app in it via `MaterialApp.builder`.
class ThemeReveal extends StatefulWidget {
  const ThemeReveal({super.key, required this.child});

  final Widget child;

  static ThemeRevealState of(BuildContext context) =>
      context.findAncestorStateOfType<ThemeRevealState>()!;

  @override
  State<ThemeReveal> createState() => ThemeRevealState();
}

class ThemeRevealState extends State<ThemeReveal>
    with SingleTickerProviderStateMixin {
  final _boundaryKey = GlobalKey();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  ui.Image? _snapshot;
  Offset _origin = Offset.zero;

  /// Runs [change] (which should switch the theme) and reveals the result
  /// in a circle growing from [origin], in global coordinates.
  void run({required Offset origin, required VoidCallback change}) {
    final boundary = _boundaryKey.currentContext?.findRenderObject();
    final animate =
        !MediaQuery.disableAnimationsOf(context) &&
        !_controller.isAnimating &&
        boundary is RenderRepaintBoundary;
    if (!animate) {
      change();
      return;
    }

    ui.Image snapshot;
    try {
      snapshot = boundary.toImageSync(
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
    } on Object {
      // Some renderers cannot snapshot; switch without the flourish.
      change();
      return;
    }

    setState(() {
      _snapshot = snapshot;
      _origin = origin;
    });
    change();
    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() => _snapshot = null);
      snapshot.dispose();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(key: _boundaryKey, child: widget.child),
        if (snapshot != null)
          IgnorePointer(
            child: CustomPaint(
              painter: _HolePainter(
                image: snapshot,
                origin: _origin,
                progress: CurvedAnimation(
                  parent: _controller,
                  curve: Curves.easeInOutCubic,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Paints the old-theme picture with a circular hole growing from [origin].
class _HolePainter extends CustomPainter {
  _HolePainter({
    required this.image,
    required this.origin,
    required this.progress,
  }) : super(repaint: progress);

  final ui.Image image;
  final Offset origin;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final farthest = [
      bounds.topLeft,
      bounds.topRight,
      bounds.bottomLeft,
      bounds.bottomRight,
    ].map((corner) => (corner - origin).distance).reduce(math.max);

    canvas.saveLayer(bounds, Paint());
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      bounds,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.drawCircle(
      origin,
      farthest * progress.value,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HolePainter oldDelegate) =>
      image != oldDelegate.image || origin != oldDelegate.origin;
}
