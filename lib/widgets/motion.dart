import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Timings from the design's animation board.
abstract final class Motion {
  static const water = Duration(milliseconds: 900);
  static const open = Duration(milliseconds: 360);
  static const chart = Duration(milliseconds: 1000);
  static const sky = Duration(milliseconds: 600);
  static const page = Duration(milliseconds: 300);
  static const small = Duration(milliseconds: 180);
  static const curve = Cubic(.2, .8, .2, 1);

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [value], or no time at all when the phone asks for reduced motion.
  static Duration of(BuildContext context, Duration value) =>
      reduced(context) ? Duration.zero : value;
}

/// Runs a value from 0 to 1 again and again, for water, rain and pulses.
/// It rests at [still] when the phone asks for reduced motion.
class Ambient extends StatefulWidget {
  const Ambient({
    super.key,
    required this.period,
    required this.builder,
    this.still = 0,
  });

  final Duration period;
  final double still;
  final Widget Function(BuildContext context, Animation<double> time) builder;

  @override
  State<Ambient> createState() => _AmbientState();
}

class _AmbientState extends State<Ambient> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _controller
        ..stop()
        ..value = widget.still;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

/// Shrinks a little under the finger and gives a light vibration.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.selected,
  });

  final VoidCallback onTap;
  final Widget child;
  final String? label;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) => setState(() => _down = value);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    selected: widget.selected,
    excludeSemantics: widget.label != null,
    onTap: widget.label == null ? null : widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down && !Motion.reduced(context) ? .95 : 1,
        duration: Duration(milliseconds: _down ? 120 : 180),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    ),
  );
}
