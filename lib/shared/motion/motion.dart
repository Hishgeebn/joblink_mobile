import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Motion tokens. Everything is short (under ~350ms) so screens feel alive
/// without making anyone wait, and everything turns off when the system asks
/// for reduced motion.
abstract final class Motion {
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 340);

  /// Gap between items of a staggered entrance.
  static const stagger = Duration(milliseconds: 45);

  /// Later items stop waiting after this many, so long lists don't trickle.
  static const maxStaggered = 8;

  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;
  static const emphasized = Curves.easeOutBack;

  /// Whether the user asked the system to reduce motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Entrance delay for the [index]th item of a list or column.
  static Duration staggerDelay(int index, {Duration base = Duration.zero}) =>
      base + stagger * (index.clamp(0, maxStaggered));
}

/// Fades and rises [child] into place once, when first built.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = Motion.slow,
    this.offset = const Offset(0, 16),
    this.scale = 1,
  });

  /// [FadeSlideIn] for the [index]th item of a list.
  FadeSlideIn.staggered({
    super.key,
    required int index,
    required this.child,
    Duration base = Duration.zero,
    this.duration = Motion.slow,
    this.offset = const Offset(0, 16),
    this.scale = 1,
  }) : delay = Motion.staggerDelay(index, base: base);

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Logical pixels the child starts away from its place.
  final Offset offset;

  /// Starting scale; 1 for none.
  final double scale;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  // The delay is the start of the controller's run rather than a timer, so
  // widget tests can settle it.
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.delay + widget.duration,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds /
          (widget.delay + widget.duration).inMicroseconds,
      1,
      curve: Motion.enter,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (_, child) {
        final t = _curve.value;
        return Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.translate(
            offset: widget.offset * (1 - t),
            child: widget.scale == 1
                ? child
                : Transform.scale(
                    scale: widget.scale + (1 - widget.scale) * t,
                    child: child,
                  ),
          ),
        );
      },
    );
  }
}

/// Shrinks [child] a little while pressed and springs it back, so taps feel
/// answered at once. Purely visual: it doesn't take the tap from the child's
/// own [InkWell] or button.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
    this.enabled = true,
    this.haptic = false,
  });

  final Widget child;

  /// Optional; when null the child handles its own taps.
  final VoidCallback? onTap;
  final double scale;
  final bool enabled;

  /// Light haptic tick on tap.
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && !Motion.reduced(context);
    final child = AnimatedScale(
      scale: active && _down ? widget.scale : 1,
      duration: _down ? const Duration(milliseconds: 90) : Motion.medium,
      curve: _down ? Curves.easeOut : Motion.emphasized,
      child: widget.child,
    );
    final onTap = widget.onTap;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: onTap == null || !widget.enabled
          ? child
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (widget.haptic) HapticFeedback.selectionClick();
                onTap();
              },
              child: child,
            ),
    );
  }
}

/// Counts up from zero (or from the last value) to [value].
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 700),
    this.format,
  });

  final num value;
  final TextStyle? style;
  final Duration duration;

  /// Turns the current number into text; defaults to a rounded integer.
  final String Function(num)? format;

  @override
  Widget build(BuildContext context) {
    final format = this.format ?? (n) => n.round().toString();
    if (Motion.reduced(context)) return Text(format(value), style: style);
    return TweenAnimationBuilder<double>(
      // Without a begin, TweenAnimationBuilder starts at the end value and
      // the first appearance wouldn't count. Later changes animate from the
      // number on screen.
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, n, _) => Text(format(n), style: style),
    );
  }
}

/// Cross-fades between states (loading, error, content), with a small rise
/// for the incoming one. Give each state's child its own [Key].
class FadeSwitcher extends StatelessWidget {
  const FadeSwitcher({
    super.key,
    required this.child,
    this.duration = Motion.medium,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.reduced(context) ? Duration.zero : duration,
      switchInCurve: Motion.enter,
      switchOutCurve: Motion.exit,
      layoutBuilder: (current, previous) =>
          Stack(alignment: alignment, children: [...previous, ?current]),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Gives [child] a quick pop (scale up and settle) whenever [trigger] changes,
/// e.g. a bookmark being toggled or a badge count changing.
class PopOnChange extends StatefulWidget {
  const PopOnChange({
    super.key,
    required this.trigger,
    required this.child,
    this.scale = 1.25,
  });

  final Object? trigger;
  final Widget child;
  final double scale;

  @override
  State<PopOnChange> createState() => _PopOnChangeState();
}

class _PopOnChangeState extends State<PopOnChange>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final _scale = TweenSequence([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: widget.scale,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 35,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: widget.scale,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 65,
    ),
  ]).animate(_controller);

  @override
  void didUpdateWidget(PopOnChange old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !Motion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// Page transition for every pushed route: the new page fades in while
/// rising a few pixels and the old one recedes slightly. Quicker and calmer
/// than the platform default, and the same on Android and iOS.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 280);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 220);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) return child;
    final enter = CurvedAnimation(
      parent: animation,
      curve: Motion.enter,
      reverseCurve: Motion.exit,
    );
    final behind = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Motion.enter,
      reverseCurve: Motion.exit,
    );
    return FadeTransition(
      opacity: enter,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).animate(enter),
        child: ScaleTransition(
          scale: Tween(begin: 1.0, end: 0.97).animate(behind),
          child: child,
        ),
      ),
    );
  }
}
