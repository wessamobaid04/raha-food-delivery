import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/physics.dart';

import '../state/app_scope.dart';
import 'auth/login_screen.dart';
import 'shell/home_shell.dart';

abstract final class AppRoutes {
  /// Replaces the whole stack with the tab shell, starting on Home.
  ///
  /// Pass [snapshot] (a picture of the screen being left) and [origin]
  /// (where it should tear open from, in global coordinates) to open the
  /// shell behind a growing, spring-driven hole instead of a plain push —
  /// used when leaving the splash screen.
  static void showHome(
    BuildContext context, {
    ui.Image? snapshot,
    Offset? origin,
  }) {
    AppScope.of(context).shell.reset();
    _replace(context, const HomeShell(), snapshot: snapshot, origin: origin);
  }

  /// Replaces the whole stack with the sign-in screen. See [showHome] for
  /// [snapshot] and [origin].
  static void showLogin(
    BuildContext context, {
    ui.Image? snapshot,
    Offset? origin,
  }) {
    _replace(context, const LoginScreen(), snapshot: snapshot, origin: origin);
  }

  static void _replace(
    BuildContext context,
    Widget page, {
    ui.Image? snapshot,
    Offset? origin,
  }) {
    final navigator = Navigator.of(context);

    if (snapshot == null) {
      navigator.pushAndRemoveUntil(
        CupertinoPageRoute<void>(builder: (_) => page),
        (_) => false,
      );
      return;
    }

    // Read everything the overlay needs from `context` before pushing: the
    // splash screen is about to be unmounted, which would invalidate it.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final overlay = Overlay.of(context, rootOverlay: true);
    final effectiveOrigin =
        origin ?? MediaQuery.sizeOf(context).center(Offset.zero);

    // The destination is pushed instantly, fully built and interactive right
    // away. A separate overlay then tears a hole in the old screenshot to
    // reveal it. Clipping the live destination widget tree every frame (the
    // previous approach) forces the engine to repaint that whole tree on
    // every frame of the animation and stutters once the page has any real
    // content; punching a hole in one flat, already-rasterized image does
    // not — the page underneath is never re-clipped or re-painted for this.
    navigator.pushAndRemoveUntil(
      PageRouteBuilder<void>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => page,
      ),
      (_) => false,
    );

    if (reduceMotion) {
      snapshot.dispose();
      return;
    }

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder:
          (_) => _SpringReveal(
            snapshot: snapshot,
            origin: effectiveOrigin,
            onDone: () => entry.remove(),
          ),
    );
    overlay.insert(entry);
  }
}

/// Tears a growing hole in [snapshot] to reveal the real screen underneath,
/// starting from [origin] and driven by a spring rather than a fixed curve
/// — the slight overshoot-then-settle is what reads as "elastic" rather
/// than mechanical. Because the hole is punched in a static image instead
/// of clipping live content, it costs almost nothing per frame, so it stays
/// smooth however heavy the destination page is.
class _SpringReveal extends StatefulWidget {
  const _SpringReveal({
    required this.snapshot,
    required this.origin,
    required this.onDone,
  });

  final ui.Image snapshot;
  final Offset origin;
  final VoidCallback onDone;

  @override
  State<_SpringReveal> createState() => _SpringRevealState();
}

class _SpringRevealState extends State<_SpringReveal>
    with SingleTickerProviderStateMixin {
  // Underdamped (damping ratio ≈ 0.8): the hole overshoots its target size
  // by a touch, then settles, instead of arriving at a dead stop.
  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 500,
    damping: 36,
  );

  late final AnimationController _controller = AnimationController(vsync: this);
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller
        .animateWith(SpringSimulation(_spring, 0, 1, 0))
        .whenComplete(_finish);
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.snapshot.dispose();
    widget.onDone();
  }

  @override
  void dispose() {
    _controller.dispose();
    if (!_finished) {
      _finished = true;
      widget.snapshot.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _HoleRevealPainter(
            image: widget.snapshot,
            origin: widget.origin,
            progress: _controller,
          ),
        ),
      ),
    );
  }
}

class _HoleRevealPainter extends CustomPainter {
  _HoleRevealPainter({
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
    // A little headroom for the spring's overshoot; once the radius passes
    // the farthest corner the hole already covers everything regardless.
    final t = progress.value.clamp(0.0, 1.15);

    canvas.saveLayer(bounds, Paint());
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      bounds,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.drawCircle(
      origin,
      farthest * t,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HoleRevealPainter oldDelegate) =>
      image != oldDelegate.image || origin != oldDelegate.origin;
}
