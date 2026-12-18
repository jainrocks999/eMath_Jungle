import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/localization/app_localization.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../stage_bits.dart';

/// Visual order for fireflies stored inside the lantern: bottom row first,
/// left to right (rows of 5).
int lanternSlotOrder(int row, int column) => row * 5 + column;

/// Drifting sky fireflies that can be tapped or dragged into the lantern.
class FireflySky extends StatefulWidget {
  const FireflySky({
    super.key,
    required this.skySize,
    required this.enabled,
    required this.canCatch,
    required this.onCatch,
    required this.catchLabel,
    this.flyingCount = 6,
  });

  final Size skySize;
  final bool enabled;
  final bool canCatch;
  final VoidCallback onCatch;
  final String catchLabel;
  final int flyingCount;

  @override
  State<FireflySky> createState() => _FireflySkyState();
}

class _FireflySkyState extends State<FireflySky>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift;
  final math.Random _random = math.Random();
  final List<_Fly> _flies = [];
  int _nextId = 0;
  int? _activeDragId;

  @override
  void initState() {
    super.initState();
    _drift = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
    for (var i = 0; i < widget.flyingCount; i++) {
      _flies.add(
        _Fly(id: _nextId++, column: i, home: _homeForColumn(i)),
      );
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  Offset _homeForColumn(int column) {
    final count = widget.flyingCount;
    return Offset(
      (column + 0.5) / count,
      0.2 + _random.nextDouble() * 0.6,
    );
  }

  Offset _newHome(int column) => Offset(
        (column + 0.5) / widget.flyingCount,
        0.18 + _random.nextDouble() * 0.64,
      );

  void _respawn(int id) {
    final index = _flies.indexWhere((f) => f.id == id);
    if (index == -1) return;
    final column = _flies[index].column;
    setState(() {
      _flies[index] = _Fly(
        id: _nextId++,
        column: column,
        home: _newHome(column),
        born: DateTime.now(),
      );
    });
  }

  void _handleTap(int id) {
    if (!widget.enabled || !widget.canCatch) return;
    widget.onCatch();
    _respawn(id);
  }

  void _startDrag(int id) {
    if (_activeDragId != null && _activeDragId != id) return;
    setState(() => _activeDragId = id);
    HapticFeedback.selectionClick();
  }

  void _endDrag(int id) {
    if (_activeDragId == id) setState(() => _activeDragId = null);
  }

  void _handleDragCompleted(int id) {
    // Drop was accepted by the lantern target (screen already counted).
    _endDrag(id);
    _respawn(id);
  }

  void _handleDragCanceled(int id) {
    // Rejected/cancelled drop: simply glide back to its drift home.
    _endDrag(id);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SizedBox.fromSize(
      size: widget.skySize,
      child: AnimatedBuilder(
        animation: _drift,
        builder: (context, _) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final fly in _flies) _buildFly(fly, reduceMotion),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFly(_Fly fly, bool reduceMotion) {
    final t = _drift.value * 2 * math.pi;
    final dx = math.sin(t * 2 + fly.id * 1.7) * 9;
    final dy = math.cos(t * 3 + fly.id * 2.3) * 12;
    final center = Offset(
      fly.home.dx * widget.skySize.width + dx,
      28 + fly.home.dy * (widget.skySize.height - 40) + dy,
    );

    final age = DateTime.now().difference(fly.born).inMilliseconds;
    final appear = (age / 260).clamp(0.0, 1.0);

    const hit = 72.0;
    const visualSize = 58.0;

    final visual = Opacity(
      opacity: appear,
      child: Transform.scale(
        scale: 0.7 + 0.3 * appear,
        child: const SizedBox(
            width: visualSize, height: visualSize, child: JungleArt('firefly')),
      ),
    );

    final child = SizedBox(
      width: hit,
      height: hit,
      child: TapSpot(
        label: widget.catchLabel,
        onTap: (widget.enabled && widget.canCatch)
            ? () => _handleTap(fly.id)
            : null,
        child: visual,
      ),
    );

    // When disabled or full, keep drifting but do not allow dragging.
    if (!widget.enabled || !widget.canCatch) {
      return Positioned(
        key: ValueKey('fly-${fly.id}'),
        left: center.dx - hit / 2,
        top: center.dy - hit / 2,
        width: hit,
        height: hit,
        child: child,
      );
    }

    return Positioned(
      key: ValueKey('fly-${fly.id}'),
      left: center.dx - hit / 2,
      top: center.dy - hit / 2,
      width: hit,
      height: hit,
      child: Draggable<int>(
        data: fly.id,
        maxSimultaneousDrags:
            (_activeDragId == null || _activeDragId == fly.id) ? 1 : 0,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: Transform.translate(
          offset: const Offset(-hit / 2, -hit / 2),
          child: const _DragFeedback(size: hit),
        ),
        childWhenDragging: const SizedBox(width: hit, height: hit),
        onDragStarted: () => _startDrag(fly.id),
        onDragCompleted: () => _handleDragCompleted(fly.id),
        onDraggableCanceled: (_, __) => _handleDragCanceled(fly.id),
        child: child,
      ),
    );
  }
}

class _Fly {
  _Fly(
      {required this.id,
      required this.column,
      required this.home,
      DateTime? born})
      : born = born ?? DateTime.fromMillisecondsSinceEpoch(0);

  final int id;
  final int column;
  final Offset home; // fraction of sky
  final DateTime born;
}

class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFF176).withValues(alpha: 0.75),
                blurRadius: 18,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Transform.scale(
            scale: 1.25,
            child: const JungleArt('firefly'),
          ),
        ),
      ),
    );
  }
}

/// Lantern drop target with glow, shake, and tap-to-let-go.
class LanternDropZone extends StatefulWidget {
  const LanternDropZone({
    super.key,
    required this.count,
    required this.maxCount,
    required this.canAccept,
    required this.onAccept,
    required this.onLetGo,
    required this.letGoLabel,
    required this.shakeCount,
    required this.width,
    required this.height,
  });

  final int count;
  final int maxCount;
  final bool canAccept;
  final ValueChanged<int> onAccept;
  final VoidCallback onLetGo;
  final String letGoLabel;
  final int shakeCount;
  final double width;
  final double height;

  /// Extra transparent margin around the lantern so near-misses still count.
  static const double hitPadding = 18;

  @override
  State<LanternDropZone> createState() => _LanternDropZoneState();
}

class _LanternDropZoneState extends State<LanternDropZone>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake;
  bool _hovering = false;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void didUpdateWidget(covariant LanternDropZone oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeCount != oldWidget.shakeCount && widget.shakeCount > 0) {
      final reduceMotion =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduceMotion) {
        _shake.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final glow = (widget.count / 12).clamp(0.0, 1.0);
    final hoverGlow = _hovering ? 0.35 : 0.0;
    final scale = _hovering ? 1.06 : 1.0;

    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => widget.canAccept,
      onAcceptWithDetails: (details) {
        setState(() => _hovering = false);
        HapticFeedback.mediumImpact();
        widget.onAccept(details.data);
      },
      onMove: (_) {
        if (!_hovering) setState(() => _hovering = true);
      },
      onLeave: (_) {
        if (_hovering) setState(() => _hovering = false);
      },
      builder: (context, candidate, rejected) {
        final hovering = candidate.isNotEmpty;
        final effectiveScale = hovering ? 1.06 : scale;
        final effectiveGlow = glow + (hovering ? 0.35 : hoverGlow);
        return AnimatedScale(
          scale: effectiveScale,
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: AnimatedBuilder(
            animation: _shake,
            builder: (context, child) {
              final t = _shake.value;
              final dx =
                  reduceMotion ? 0.0 : math.sin(t * math.pi * 8) * 8 * (1 - t);
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: TapSpot(
              label: widget.letGoLabel,
              onTap: widget.count > 0 ? widget.onLetGo : null,
              child: Padding(
                padding: const EdgeInsets.all(LanternDropZone.hitPadding),
                child: SizedBox(
                  width: widget.width,
                  height: widget.height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Glow behind lantern
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(widget.width * 0.3),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFE082).withValues(
                                  alpha: 0.18 + effectiveGlow * 0.45),
                              blurRadius: 24 + effectiveGlow * 28,
                              spreadRadius: 4 + effectiveGlow * 10,
                            ),
                          ],
                        ),
                      ),
                      const JungleArt('lantern'),
                      // Warm interior tint
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(widget.width * 0.28),
                              gradient: RadialGradient(
                                center: const Alignment(0, 0.1),
                                radius: 0.55,
                                colors: [
                                  Color.lerp(
                                    const Color(0x00FFF59D),
                                    const Color(0xAAFFE082),
                                    (0.15 + glow * 0.85).clamp(0.0, 1.0),
                                  )!,
                                  const Color(0x00FFF59D),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          widget.width * 0.26,
                          widget.height * 0.28,
                          widget.width * 0.26,
                          widget.height * 0.18,
                        ),
                        child: LanternInside(count: widget.count),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Caught fireflies in rows of five, filling bottom row first, left to right.
class LanternInside extends StatelessWidget {
  const LanternInside({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Column(
      // bottom row (row 0) should appear at visual bottom
      verticalDirection: VerticalDirection.up,
      children: [
        for (var row = 0; row < 4; row++)
          Expanded(
            child: Row(
              children: [
                for (var column = 0; column < 5; column++)
                  Expanded(
                    child: _Slot(
                      filled: lanternSlotOrder(row, column) < count,
                      reduceMotion: reduceMotion,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.filled, required this.reduceMotion});
  final bool filled;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: filled ? 1 : 0,
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      child: const JungleArt('firefly'),
    );
  }
}

/// Count display with a bounce when the number changes.
class CountCard extends StatelessWidget {
  const CountCard({super.key, required this.count, required this.width});

  final int count;
  final double width;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SizedBox(
      width: width,
      child: PaperCard(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 260),
                transitionBuilder: (child, animation) {
                  if (reduceMotion) return child;
                  final bounce = TweenSequence<double>([
                    TweenSequenceItem(
                      tween: Tween(begin: 0.7, end: 1.15)
                          .chain(CurveTween(curve: Curves.easeOut)),
                      weight: 60,
                    ),
                    TweenSequenceItem(
                      tween: Tween(begin: 1.15, end: 1.0)
                          .chain(CurveTween(curve: Curves.easeIn)),
                      weight: 40,
                    ),
                  ]).animate(animation);
                  return ScaleTransition(
                    scale: bounce,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Text(
                  '$count',
                  key: ValueKey(count),
                  style: AppTypography.hero.copyWith(fontSize: 64),
                ),
              ),
              Text(
                AppLocalization.numberWord(context, count),
                style: AppTypography.h3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bouncing arrow + hint text shown when the lantern is empty.
class DragHint extends StatefulWidget {
  const DragHint({super.key, required this.text});

  final String text;

  @override
  State<DragHint> createState() => _DragHintState();
}

class _DragHintState extends State<DragHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob;

  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if ((MediaQuery.maybeDisableAnimationsOf(context) ?? false) &&
        _bob.isAnimating) {
      _bob.stop();
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.south_rounded, color: AppColors.accent, size: 34),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.paper.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.plankDark, width: 2),
          ),
          child: Text(
            widget.text,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: AppColors.bark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    if (reduceMotion) return content;
    return AnimatedBuilder(
      animation: _bob,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, 6 * (1 - _bob.value)),
        child: child,
      ),
      child: content,
    );
  }
}
