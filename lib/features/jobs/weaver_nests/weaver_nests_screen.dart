import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_ambient.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../job_session.dart';
import '../stage_bits.dart';

/// Matching: put each bird in the nest with the same number.
class WeaverNestsScreen extends StatefulWidget {
  const WeaverNestsScreen({super.key});

  @override
  State<WeaverNestsScreen> createState() => _WeaverNestsScreenState();
}

class _WeaverNestsScreenState extends State<WeaverNestsScreen> with JobSession {
  late List<int> _numbers;
  final Set<int> _placed = {};
  int? _selected;

  @override
  String get moduleId => RewardModuleIds.matchNumbers;

  @override
  void setUpRound() {
    _numbers = nestNumbers(random, level);
    _placed.clear();
    _selected = null;
  }

  @override
  String mission(BuildContext context) => jobText('mission');

  void _pickBird(int number) {
    if (!open || _placed.contains(number)) return;
    JungleSound.pop.play();
    setState(() {
      _selected = number;
      note = null;
    });
  }

  void _tryNest(int nestNumber) {
    if (!open) return;
    final bird = _selected;
    if (bird == null) {
      miss(jobText('pick_bird'));
      return;
    }
    if (_placed.contains(nestNumber)) return;
    if (bird == nestNumber) {
      JungleSound.right.play();
      tracker.finish('$bird');
      setState(() {
        _placed.add(bird);
        _selected = null;
        note = jobText('praise');
      });
      say(jobText('praise'));
      if (_placed.length == _numbers.length) {
        // All birds placed; complete the round.
        setState(() => _selected = null);
        // Use solve without item since we reported per bird.
        Future<void>.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          // Record round completion via session (no item, already tracked).
          _finishRound();
        });
      }
    } else {
      miss(jobText('wrong_nest'));
    }
  }

  void _finishRound() {
    if (!open) return;
    // solve() would call tracker.finish(item) if item provided; we already did per bird.
    // So we call solve with a dummy approach: mark busy and advance manually via solve-like flow.
    // Easier: use solve with item as the set summary? No, handoff says "Call tracker.finish('$n') per bird, then solve without item".
    // Looking at JobSession.solve: if item != null tracker.finish(item). So pass no item.
    solve(praise: jobText('thanks'), item: null);
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.canopy,
      hideAmbient: const {AmbientKind.bird},
      stage: _buildStage,
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final mid = size.width / 2;
    final nestY = size.height * 0.72;
    final birdY = size.height * 0.28;
    final count = _numbers.length;
    final spacing = math.min(120.0, (size.width - 40) / count);
    final startX = mid - (count - 1) * spacing / 2;

    return Stack(
      children: [
        for (var i = 0; i < count; i++)
          StageItem(
            center: Offset(startX + i * spacing, nestY),
            width: 100,
            height: 110,
            child: _NestTarget(
              number: _numbers[i],
              filled: _placed.contains(_numbers[i]),
              highlighted: _selected != null && !_placed.contains(_numbers[i]),
              onTap: () => _tryNest(_numbers[i]),
              onAccept: (n) {
                setState(() => _selected = n);
                _tryNest(_numbers[i]);
              },
            ),
          ),
        for (var i = 0; i < count; i++)
          if (!_placed.contains(_numbers[i]))
            StageItem(
              center: Offset(startX + i * spacing, birdY),
              width: 96,
              height: 110,
              child: _BirdCard(
                number: _numbers[i],
                selected: _selected == _numbers[i],
                onTap: () => _pickBird(_numbers[i]),
              ),
            ),
      ],
    );
  }
}

class _BirdCard extends StatelessWidget {
  const _BirdCard({
    required this.number,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFFFFF3C4)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? const Color(0xFFF2A93B) : const Color(0xFF8B5A2B),
          width: selected ? 3 : 2,
        ),
        boxShadow: const [
          BoxShadow(
              color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const JungleArt('bird', width: 44, height: 38),
          const SizedBox(height: 4),
          _DotRows(number: number),
        ],
      ),
    );

    return Draggable<int>(
      data: number,
      feedback: Material(
          color: Colors.transparent,
          child: SizedBox(width: 96, height: 110, child: card)),
      childWhenDragging: Opacity(opacity: 0.3, child: card),
      child: TapSpot(label: '$number', onTap: onTap, child: card),
    );
  }
}

class _DotRows extends StatelessWidget {
  const _DotRows({required this.number});
  final int number;

  @override
  Widget build(BuildContext context) {
    final rows = dotRows(number);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final count in rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < count; i++)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.all(1.5),
                  decoration: const BoxDecoration(
                    color: Color(0xFF5B3A1A),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _NestTarget extends StatelessWidget {
  const _NestTarget({
    required this.number,
    required this.filled,
    required this.highlighted,
    required this.onTap,
    required this.onAccept,
  });

  final int number;
  final bool filled;
  final bool highlighted;
  final VoidCallback onTap;
  final ValueChanged<int> onAccept;

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      alignment: Alignment.center,
      children: [
        JungleArt('nest', width: 100, height: 90, label: null),
        Positioned(
          bottom: 18,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: filled ? const Color(0xFFD7F5C6) : const Color(0xFFFFF7E6),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF8B5A2B), width: 2),
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF5B3A1A),
              ),
            ),
          ),
        ),
        if (filled)
          const Positioned(
              top: 0, child: JungleArt('bird', width: 44, height: 38)),
      ],
    );

    final wrapped = AnimatedScale(
      scale: highlighted ? 1.05 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: TapSpot(
          label: '$number', onTap: filled ? null : onTap, child: content),
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => !filled,
      onAcceptWithDetails: (d) => onAccept(d.data),
      builder: (context, candidate, rejected) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: candidate.isNotEmpty
                ? const Color(0x335AAE3A)
                : Colors.transparent,
          ),
          child: wrapped,
        );
      },
    );
  }
}
