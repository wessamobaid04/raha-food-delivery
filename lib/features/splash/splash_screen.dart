import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_mark.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../app_routes.dart';

/// The opening sequence: the stamp pops in, the logo writes itself stroke
/// by stroke, rocks like its chair, and the name rises underneath. The next
/// screen then opens out of the logo in a growing circle.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _length = Duration(milliseconds: 2600);

  // Used to snapshot this screen and to find the logo's exact position, so
  // the next screen can tear open starting from the logo.
  final _boundaryKey = GlobalKey();
  final _logoKey = GlobalKey();

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _length,
  );

  Animation<double> _phase(double start, double end, Curve curve) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(start, end, curve: curve),
      );

  late final Animation<double> _pop = _phase(0, 0.22, Curves.easeOutBack);
  late final Animation<double> _appear = _phase(0, 0.12, Curves.easeOut);
  late final Animation<double> _draw = _phase(0.12, 0.62, Curves.linear);
  late final Animation<double> _rock = _phase(0.6, 1, Curves.linear);
  late final Animation<double> _name = _phase(0.56, 0.8, Curves.easeOutCubic);
  late final Animation<double> _tagline = _phase(
    0.68,
    0.92,
    Curves.easeOutCubic,
  );
  late final Animation<double> _halo = _phase(0.1, 0.75, Curves.easeOutCubic);
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    _timer = Timer(
      reduceMotion
          ? const Duration(milliseconds: 500)
          : _length + const Duration(milliseconds: 250),
      _continue,
    );
  }

  void _continue() {
    if (!mounted) return;
    final (snapshot, origin) = _captureReveal();
    if (AppScope.of(context).session.isSignedIn) {
      AppRoutes.showHome(context, snapshot: snapshot, origin: origin);
    } else {
      AppRoutes.showLogin(context, snapshot: snapshot, origin: origin);
    }
  }

  /// A picture of this screen plus the logo's centre, for the next screen
  /// to tear open from. Null when motion is reduced or capture fails.
  (ui.Image?, Offset?) _captureReveal() {
    if (MediaQuery.disableAnimationsOf(context)) return (null, null);

    ui.Image? snapshot;
    final boundary = _boundaryKey.currentContext?.findRenderObject();
    if (boundary is RenderRepaintBoundary) {
      try {
        snapshot = boundary.toImageSync(
          pixelRatio: MediaQuery.devicePixelRatioOf(context),
        );
      } on Object {
        snapshot = null;
      }
    }

    Offset? origin;
    final logoBox = _logoKey.currentContext?.findRenderObject();
    if (logoBox is RenderBox && logoBox.hasSize) {
      origin = logoBox.localToGlobal(logoBox.size.center(Offset.zero));
    }

    return (snapshot, origin);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _rise(Animation<double> animation, Widget child) => FadeTransition(
    opacity: animation,
    child: AnimatedBuilder(
      animation: animation,
      builder:
          (context, child) => Transform.translate(
            offset: Offset(0, 16 * (1 - animation.value)),
            child: child,
          ),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return RepaintBoundary(
      key: _boundaryKey,
      child: Scaffold(
        backgroundColor: c.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KeyedSubtree(
                key: _logoKey,
                child: SizedBox.square(
                  dimension: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // A soft ring that breathes out from behind the stamp.
                      AnimatedBuilder(
                        animation: _halo,
                        builder:
                            (context, _) => Container(
                              width: 120 + 100 * _halo.value,
                              height: 120 + 100 * _halo.value,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c.glowCool.withValues(
                                  alpha:
                                      c.glowCool.a * (1 - _halo.value * 0.55),
                                ),
                              ),
                            ),
                      ),
                      FadeTransition(
                        opacity: _appear,
                        child: ScaleTransition(
                          scale: Tween<double>(
                            begin: 0.55,
                            end: 1,
                          ).animate(_pop),
                          child: AnimatedBuilder(
                            animation: _rock,
                            builder:
                                (context, child) => Transform.rotate(
                                  angle: rockingAngle(
                                    _rock.value,
                                    amplitude: 0.24,
                                  ),
                                  alignment: Alignment.bottomCenter,
                                  child: child,
                                ),
                            child: AppMark(size: 124, drawing: _draw),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _rise(
                _name,
                Text(
                  l10n.appName,
                  style: AppText.largeTitle.copyWith(color: c.label),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: _rise(
                  _tagline,
                  Text(
                    l10n.appTagline,
                    textAlign: TextAlign.center,
                    style: AppText.callout.copyWith(color: c.secondaryLabel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
