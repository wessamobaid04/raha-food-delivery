import 'package:flutter/widgets.dart';

/// Fades and lifts its child into place the first time it appears. Give
/// siblings increasing [order] values to stagger them.
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.order = 0});

  final Widget child;
  final int order;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  static const _stagger = 70;
  static const _travel = 420;

  // One controller covers the wait and the movement, so no timers are left
  // pending if the widget is removed early.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.order * _stagger + _travel),
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.order * _stagger / (widget.order * _stagger + _travel),
      1,
      curve: Curves.easeOutCubic,
    ),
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
    return FadeTransition(
      opacity: _progress,
      child: AnimatedBuilder(
        animation: _progress,
        builder:
            (context, child) => Transform.translate(
              offset: Offset(0, 18 * (1 - _progress.value)),
              child: child,
            ),
        child: widget.child,
      ),
    );
  }
}
