import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import 'jungle_sound.dart';

/// Shared timing and motion choices for the jungle UI.
class JungleMotion {
  JungleMotion._();

  static const Duration tap = Duration(milliseconds: 90);
  static const Duration pop = Duration(milliseconds: 350);
  static const Duration glide = Duration(milliseconds: 450);
  static const Duration hop = Duration(milliseconds: 550);
  static const Duration idle = Duration(milliseconds: 2400);
  static const Curve popCurve = Curves.elasticOut;
  static const Curve glideCurve = Curves.easeOutCubic;

  /// Whether decorative motion should be omitted for this context.
  static bool still(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}

/// A tappable wrapper that briefly shrinks and springs back.
class Squishy extends StatefulWidget {
  /// The shared press effect for buttons and game pieces.
  const Squishy({
    super.key,
    required this.child,
    this.onTap,
    this.pressDown = false,
    this.tapSound = false,
    this.haptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool pressDown;
  final bool tapSound;
  final bool haptic;

  @override
  State<Squishy> createState() => _SquishyState();
}

class _SquishyState extends State<Squishy> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: JungleMotion.tap,
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.94), weight: 45),
    TweenSequenceItem(tween: Tween(begin: 0.94, end: 1.04), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.04, end: 1.0), weight: 25),
  ]).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  ));
  bool _down = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pressDown() {
    if (widget.onTap == null || JungleMotion.still(context)) return;
    setState(() => _down = true);
  }

  void _pressUp() {
    if (widget.onTap == null) return;
    setState(() => _down = false);
  }

  void _tap() {
    if (widget.onTap == null) return;
    if (JungleMotion.still(context)) {
      widget.onTap!();
      return;
    }
    if (widget.tapSound) JungleSound.pop.play(volume: 0.22);
    if (widget.haptic) HapticFeedback.selectionClick();
    _controller.forward(from: 0);
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final still = JungleMotion.still(context);
    final child = still
        ? widget.child
        : AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, _down && widget.pressDown ? 3 : 0),
              child: Transform.scale(
                scale: _down ? 0.94 : _scale.value,
                child: child,
              ),
            ),
            child: widget.child,
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _pressDown(),
      onTapCancel: _pressUp,
      onTapUp: (_) => _pressUp(),
      onTap: _tap,
      child: child,
    );
  }
}

/// Pops a child in once, with an optional staggered delay.
class PopIn extends StatefulWidget {
  /// Scales and fades in with the shared elastic pop curve.
  const PopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: JungleMotion.pop,
  );
  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: JungleMotion.popCurve,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (JungleMotion.still(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _fade.value,
        child: Transform.scale(
          scale: _scale.value,
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// A calm, slowly floating idle loop.
class IdleBob extends StatefulWidget {
  /// Floats the child up and down with a preselected random-like phase.
  const IdleBob({
    super.key,
    required this.child,
    this.amount = 4,
    this.phase,
  });

  final Widget child;
  final double amount;
  final double? phase;

  @override
  State<IdleBob> createState() => _IdleBobState();
}

class _IdleBobState extends State<IdleBob> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: JungleMotion.idle,
  );
  late final double _phase =
      widget.phase ?? (math.Random().nextDouble() * 2 * math.pi);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (JungleMotion.still(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (JungleMotion.still(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final wave = math.sin((_controller.value * 2 * math.pi) + _phase);
        return Transform.translate(
          offset: Offset(0, wave * widget.amount),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// A restartable squash-and-stretch hop triggered by tap.
class HopOnTap extends StatefulWidget {
  /// Runs one soft hop and forwards taps to [onTap].
  const HopOnTap({
    super.key,
    required this.child,
    this.onTap,
  });

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<HopOnTap> createState() => _HopOnTapState();
}

class _HopOnTapState extends State<HopOnTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: JungleMotion.hop,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tap() {
    widget.onTap?.call();
    if (!JungleMotion.still(context)) _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (JungleMotion.still(context)) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: widget.child,
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final hop = math.sin(t * math.pi);
          final squash = t < 0.16
              ? 1 - (t / 0.16) * 0.08
              : t < 0.32
                  ? 0.92 + ((t - 0.16) / 0.16) * 0.16
                  : t < 0.82
                      ? 1.08 - ((t - 0.32) / 0.50) * 0.06
                      : 1.02 - ((t - 0.82) / 0.18) * 0.02;
          return Transform.translate(
            offset: Offset(0, -10 * hop),
            child: Transform.scale(
              scaleX: squash,
              scaleY: 2 - squash,
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Moves a child along a curved arc from [from] to [to].
class ArcFlight extends StatefulWidget {
  /// Flies [child] along a Bezier arc and invokes [onLanded].
  const ArcFlight({
    super.key,
    required this.child,
    required this.from,
    required this.to,
    this.control,
    this.onLanded,
  });

  final Widget child;
  final Offset from;
  final Offset to;
  final Offset? control;
  final VoidCallback? onLanded;

  @override
  State<ArcFlight> createState() => _ArcFlightState();
}

class _ArcFlightState extends State<ArcFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: JungleMotion.glide,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: JungleMotion.glideCurve,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (JungleMotion.still(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onLanded?.call();
      });
    } else {
      _controller.forward().whenComplete(() => widget.onLanded?.call());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (JungleMotion.still(context)) {
      return Transform.translate(
        offset: widget.to,
        child: widget.child,
      );
    }
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        final t = _curve.value;
        final control = widget.control ??
            Offset(
              (widget.from.dx + widget.to.dx) / 2,
              math.min(widget.from.dy, widget.to.dy) - 80,
            );
        final oneMinusT = 1 - t;
        final dx = oneMinusT * oneMinusT * widget.from.dx +
            2 * oneMinusT * t * control.dx +
            t * t * widget.to.dx;
        final dy = oneMinusT * oneMinusT * widget.from.dy +
            2 * oneMinusT * t * control.dy +
            t * t * widget.to.dy;
        final scale = 1 + math.sin(t * math.pi) * 0.08;
        return Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// A short one-shot burst of small jungle-coloured leaves and stars.
class SparkleBurst extends StatefulWidget {
  /// Draws a brief burst from [point] without intercepting taps.
  const SparkleBurst({
    super.key,
    this.point = Offset.zero,
    this.size = 80,
    this.particleCount = 8,
    this.onComplete,
  });

  final Offset point;
  final double size;
  final int particleCount;
  final VoidCallback? onComplete;

  @override
  State<SparkleBurst> createState() => _SparkleBurstState();
}

class _SparkleBurstState extends State<SparkleBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final List<_SparkleParticle> _particles =
      List.generate(widget.particleCount.clamp(1, 10), (index) {
    final random = math.Random(index * 7919 + 31);
    final angle = (index / 8) * math.pi * 2 + random.nextDouble() * 0.35;
    return _SparkleParticle(
      angle: angle,
      distance: 24 + random.nextDouble() * 20,
      leaf: index.isEven,
      color: [
        AppColors.leafBright,
        AppColors.accent,
        AppColors.primaryLight,
      ][index % 3],
    );
  });
  bool _active = true;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (JungleMotion.still(context)) {
      _active = false;
    } else {
      _controller.forward().whenComplete(() {
        if (!mounted) return;
        setState(() => _active = false);
        widget.onComplete?.call();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_active) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _SparklePainter(
              progress: _controller,
              particles: _particles,
            ),
          ),
        ),
      ),
    );
  }
}

class _SparkleParticle {
  const _SparkleParticle({
    required this.angle,
    required this.distance,
    required this.leaf,
    required this.color,
  });

  final double angle;
  final double distance;
  final bool leaf;
  final Color color;
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter({
    required this.progress,
    required this.particles,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final List<_SparkleParticle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (final particle in particles) {
      final t = progress.value;
      final distance = particle.distance * Curves.easeOut.transform(t);
      final position = center +
          Offset(
            math.cos(particle.angle) * distance,
            math.sin(particle.angle) * distance - 12 * math.sin(t * math.pi),
          );
      final paint = Paint()
        ..color = particle.color.withValues(alpha: 1 - t)
        ..style = PaintingStyle.fill;
      if (particle.leaf) {
        canvas.drawOval(
          Rect.fromCenter(center: position, width: 8, height: 4),
          paint,
        );
      } else {
        final path = Path()
          ..moveTo(position.dx, position.dy - 4)
          ..lineTo(position.dx + 3, position.dy)
          ..lineTo(position.dx, position.dy + 4)
          ..lineTo(position.dx - 3, position.dy)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Rolls a displayed number toward [value] and settles with a tiny bounce.
class CountUp extends StatefulWidget {
  /// Animates between integer values.
  const CountUp({
    super.key,
    required this.value,
    this.style,
  });

  final int value;
  final TextStyle? style;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with TickerProviderStateMixin {
  late int _shownValue = widget.value;
  AnimationController? _rollController;
  late final AnimationController _bounceController = AnimationController(
    vsync: this,
    duration: JungleMotion.tap,
  );

  @override
  void dispose() {
    _rollController?.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _roll();
  }

  void _roll() {
    if (JungleMotion.still(context)) {
      setState(() => _shownValue = widget.value);
      return;
    }
    final oldValue = _shownValue;
    final newValue = widget.value;
    _rollController?.dispose();
    final controller = _rollController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    final animation = Tween<double>(
      begin: oldValue.toDouble(),
      end: newValue.toDouble(),
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOut));
    animation.addListener(() {
      if (!mounted) return;
      setState(() => _shownValue = animation.value.round());
    });
    controller.forward();
    _bounceController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final still = JungleMotion.still(context);
    if (still && _shownValue != widget.value) {
      _shownValue = widget.value;
    }
    return AnimatedBuilder(
      animation: _bounceController,
      builder: (context, child) {
        final t = _bounceController.value;
        final scale = still ? 1.0 : 1 + math.sin(t * math.pi) * 0.06;
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Text(
        still ? widget.value.toString() : _shownValue.toString(),
        style: widget.style,
      ),
    );
  }
}
