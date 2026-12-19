import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'jungle_motion.dart';

/// The kinds of small ambient life a backdrop can show.
enum AmbientKind { butterfly, leaf, bird, ripple, firefly }

/// Calm ambient life for a jungle scene, drawn behind game pieces.
class JungleAmbient extends StatefulWidget {
  const JungleAmbient({
    super.key,
    required this.sceneName,
    this.hide = const {},
  });

  /// The scene name (camp, garden, canopy, river, night).
  final String sceneName;
  final Set<AmbientKind> hide;

  @override
  State<JungleAmbient> createState() => _JungleAmbientState();
}

class _JungleAmbientState extends State<JungleAmbient>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _tick =
      AnimationController(vsync: this, duration: const Duration(seconds: 16));
  late final List<_AmbientItem> _items = _buildItems();

  List<_AmbientItem> _buildItems() {
    final random = math.Random(widget.sceneName.hashCode ^ 0x51A);
    final items = <_AmbientItem>[];
    switch (widget.sceneName) {
      case 'camp':
        if (!widget.hide.contains(AmbientKind.butterfly)) {
          items.addAll(_butterflies(random, 2));
        }
        break;
      case 'garden':
        if (!widget.hide.contains(AmbientKind.butterfly)) {
          items.addAll(_butterflies(random, 2));
        }
        if (!widget.hide.contains(AmbientKind.leaf)) {
          items.addAll(_fallingLeaves(random, 2, period: 8));
        }
        break;
      case 'canopy':
        if (!widget.hide.contains(AmbientKind.leaf)) {
          items.addAll(_fallingLeaves(random, 3, period: 7));
        }
        if (!widget.hide.contains(AmbientKind.bird)) {
          items.add(_bird(random));
        }
        break;
      case 'river':
        if (!widget.hide.contains(AmbientKind.ripple)) {
          items.addAll(_ripples(random, 4));
        }
        break;
      case 'night':
        if (!widget.hide.contains(AmbientKind.firefly)) {
          items.addAll(_fireflies(random, 7));
        }
        break;
    }
    return items;
  }

  List<_AmbientItem> _butterflies(math.Random random, int count) {
    return List.generate(count, (i) {
      final baseX = 0.15 + random.nextDouble() * 0.6;
      final baseY = 0.12 + random.nextDouble() * 0.35;
      return _AmbientItem(
        kind: AmbientKind.butterfly,
        asset: 'butterfly',
        size: 28 + random.nextDouble() * 10,
        opacity: 0.55,
        phase: random.nextDouble(),
        speed: 0.18 + random.nextDouble() * 0.08,
        dx: 0.08 + random.nextDouble() * 0.08,
        dy: 0.05 + random.nextDouble() * 0.04,
        baseX: baseX,
        baseY: baseY + i * 0.12,
        flutter: true,
      );
    });
  }

  List<_AmbientItem> _fallingLeaves(math.Random random, int count,
      {required int period}) {
    return List.generate(count, (i) {
      return _AmbientItem(
        kind: AmbientKind.leaf,
        asset: 'leaf',
        size: 18 + random.nextDouble() * 10,
        opacity: 0.45,
        phase: i / count,
        speed: 1 /
            period, // cycles per controller loop (16s) -> one fall per period
        dx: 0.03 + random.nextDouble() * 0.04,
        dy: 0,
        baseX: 0.12 + random.nextDouble() * 0.76,
        baseY: -0.08,
        fall: true,
        fallPeriod: period.toDouble(),
        fallDrift: (random.nextDouble() - 0.5) * 0.08,
      );
    });
  }

  _AmbientItem _bird(math.Random random) {
    return _AmbientItem(
      kind: AmbientKind.bird,
      asset: 'bird',
      size: 34,
      opacity: 0.5,
      phase: random.nextDouble() * 0.4,
      speed: 1 / 15,
      dx: 0,
      dy: 0,
      baseX: -0.15,
      baseY: 0.08 + random.nextDouble() * 0.1,
      cross: true,
      crossPeriod: 15,
    );
  }

  List<_AmbientItem> _ripples(math.Random random, int count) {
    return List.generate(count, (i) {
      return _AmbientItem(
        kind: AmbientKind.ripple,
        asset: null,
        size: 26 + random.nextDouble() * 18,
        opacity: 0.22,
        phase: i / count,
        speed: 0.18 + random.nextDouble() * 0.06,
        dx: 0,
        dy: 0,
        baseX: 0.12 + random.nextDouble() * 0.76,
        baseY: 0.68 + random.nextDouble() * 0.22,
        ripple: true,
      );
    });
  }

  List<_AmbientItem> _fireflies(math.Random random, int count) {
    return List.generate(count, (i) {
      final baseX = 0.08 + random.nextDouble() * 0.84;
      final baseY = 0.10 + random.nextDouble() * 0.65;
      return _AmbientItem(
        kind: AmbientKind.firefly,
        asset: 'firefly',
        size: 10 + random.nextDouble() * 8,
        opacity: 0.75,
        phase: random.nextDouble(),
        speed: 0.06 + random.nextDouble() * 0.05,
        dx: 0.03 + random.nextDouble() * 0.04,
        dy: 0.025 + random.nextDouble() * 0.035,
        baseX: baseX,
        baseY: baseY,
        glow: true,
        glowPeriod: 2.0 + random.nextDouble() * 1.4,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _syncMotion(lifecycle: state);
  }

  void _syncMotion({AppLifecycleState? lifecycle}) {
    final hidden = lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.inactive ||
        lifecycle == AppLifecycleState.hidden;
    if (hidden || JungleMotion.still(context) || _items.isEmpty) {
      _tick.stop();
    } else if (!_tick.isAnimating) {
      _tick.repeat();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    if (JungleMotion.still(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            return AnimatedBuilder(
              animation: _tick,
              builder: (context, _) {
                final t = _tick.value * 16.0; // seconds in 16s loop
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final item in _items) _positioned(item, t, w, h),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _positioned(_AmbientItem item, double t, double w, double h) {
    if (item.ripple) return _ripple(item, t, w, h);
    if (item.fall) return _falling(item, t, w, h);
    if (item.cross) return _crossing(item, t, w, h);

    final phase = item.phase * math.pi * 2;
    final x = item.baseX * w +
        math.sin(t * item.speed * math.pi * 2 + phase) * item.dx * w;
    final y = item.baseY * h +
        math.cos(t * item.speed * math.pi * 2 * 0.8 + phase) * item.dy * h;

    double opacity = item.opacity;
    double scale = 1.0;
    double rotation = 0.0;
    if (item.flutter) {
      rotation = math.sin(t * 3.2 + phase) * 0.18;
      scale = 1 + math.sin(t * 2.4 + phase) * 0.04;
    }
    if (item.glow) {
      final pulse =
          (math.sin(t * (2 * math.pi / item.glowPeriod) + phase) + 1) / 2;
      opacity = 0.25 + pulse * 0.55;
      scale = 0.85 + pulse * 0.35;
    }

    return Positioned(
      left: x - item.size / 2,
      top: y - item.size / 2,
      width: item.size,
      height: item.size,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: rotation,
          child: Transform.scale(
            scale: scale,
            child: _art(item),
          ),
        ),
      ),
    );
  }

  Widget _falling(_AmbientItem item, double t, double w, double h) {
    final period = item.fallPeriod;
    final local = ((t / period) + item.phase) % 1.0; // 0..1
    // visible most of the fall, then reset
    final y = (-0.08 + local * 1.2) * h;
    final x = item.baseX * w +
        math.sin(local * math.pi * 2) * item.dx * w +
        item.fallDrift * w * local;
    final rot = math.sin(local * math.pi * 2 + item.phase) * 0.5;
    final opacity = local < 0.1
        ? item.opacity * (local / 0.1)
        : local > 0.85
            ? item.opacity * ((1 - local) / 0.15)
            : item.opacity;
    return Positioned(
      left: x - item.size / 2,
      top: y,
      width: item.size,
      height: item.size,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.rotate(angle: rot, child: _art(item)),
      ),
    );
  }

  Widget _crossing(_AmbientItem item, double t, double w, double h) {
    // Crosses once per crossPeriod; invisible otherwise.
    final period = item.crossPeriod;
    final local = ((t / period) + item.phase) % 1.0;
    // Cross during first 35% of period.
    final activeWindow = 0.35;
    if (local > activeWindow) return const SizedBox.shrink();
    final p = local / activeWindow;
    final x = (-0.15 + p * 1.3) * w;
    final y = item.baseY * h + math.sin(p * math.pi) * -18;
    final flap = math.sin(t * 6) * 0.12;
    return Positioned(
      left: x,
      top: y,
      width: item.size,
      height: item.size,
      child: Opacity(
        opacity: item.opacity,
        child: Transform.rotate(
          angle: flap,
          child: _art(item),
        ),
      ),
    );
  }

  Widget _ripple(_AmbientItem item, double t, double w, double h) {
    final local = ((t * item.speed) + item.phase) % 1.0;
    final size = item.size + local * 34;
    final opacity = (1 - local) * item.opacity;
    return Positioned(
      left: item.baseX * w - size / 2,
      top: item.baseY * h - size / 2,
      width: size,
      height: size,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFEAF8FF),
              width: 1.6,
            ),
          ),
        ),
      ),
    );
  }

  Widget _art(_AmbientItem item) {
    final asset = item.asset;
    if (asset == null) return const SizedBox.shrink();
    return SvgPicture.asset(
      'assets/jungle/art/$asset.svg',
      excludeFromSemantics: true,
    );
  }
}

class _AmbientItem {
  const _AmbientItem({
    required this.kind,
    required this.asset,
    required this.size,
    required this.opacity,
    required this.phase,
    required this.speed,
    required this.dx,
    required this.dy,
    required this.baseX,
    required this.baseY,
    this.flutter = false,
    this.glow = false,
    this.glowPeriod = 2.2,
    this.fall = false,
    this.fallPeriod = 8,
    this.fallDrift = 0,
    this.cross = false,
    this.crossPeriod = 15,
    this.ripple = false,
  });

  final AmbientKind kind;
  final String? asset;
  final double size;
  final double opacity;
  final double phase;
  final double speed;
  final double dx;
  final double dy;
  final double baseX;
  final double baseY;
  final bool flutter;
  final bool glow;
  final double glowPeriod;
  final bool fall;
  final double fallPeriod;
  final double fallDrift;
  final bool cross;
  final int crossPeriod;
  final bool ripple;
}
