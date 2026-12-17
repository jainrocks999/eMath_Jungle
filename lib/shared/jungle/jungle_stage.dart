import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A drawing board for hands-on jobs.
///
/// [builder] gets a size in stage units that is never smaller than
/// [minWidth] x [minHeight] and always has the shape of the space available.
/// The stage is then scaled to fit, so one layout works on a small phone and
/// on a tablet in landscape.
class JungleStage extends StatelessWidget {
  const JungleStage({super.key, required this.builder});

  static const double minWidth = 360;
  static const double minHeight = 400;

  final Widget Function(BuildContext context, Size size) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          constraints.maxWidth / minWidth,
          constraints.maxHeight / minHeight,
        );
        if (!scale.isFinite || scale <= 0) return const SizedBox.shrink();
        final size = Size(
          constraints.maxWidth / scale,
          constraints.maxHeight / scale,
        );
        return FittedBox(
          fit: BoxFit.fill,
          child: SizedBox.fromSize(size: size, child: builder(context, size)),
        );
      },
    );
  }
}

/// Places [child] so its middle sits on [center] of a [Stack].
class StageItem extends StatelessWidget {
  const StageItem({
    super.key,
    required this.center,
    required this.width,
    required this.height,
    required this.child,
    this.move = Duration.zero,
    this.curve = Curves.easeOutCubic,
  });

  final Offset center;
  final double width;
  final double height;
  final Widget child;

  /// How long it takes to glide when [center] changes.
  final Duration move;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final left = center.dx - width / 2;
    final top = center.dy - height / 2;
    if (move == Duration.zero) {
      return Positioned(
        left: left,
        top: top,
        width: width,
        height: height,
        child: child,
      );
    }
    return AnimatedPositioned(
      duration: move,
      curve: curve,
      left: left,
      top: top,
      width: width,
      height: height,
      child: child,
    );
  }
}

/// Shakes its child sideways each time [count] goes up.
class Wobble extends StatelessWidget {
  const Wobble({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(count),
      tween: Tween(begin: count == 0 ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 420),
      builder: (context, t, child) => Transform.translate(
        offset: Offset(math.sin(t * math.pi * 5) * 9 * (1 - t), 0),
        child: child,
      ),
      child: child,
    );
  }
}
