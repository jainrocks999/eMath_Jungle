import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../stage_bits.dart';
import '../job_session.dart';

/// Ordering: arrange ants in the right order.
class AntParadeScreen extends StatefulWidget {
  const AntParadeScreen({super.key});

  @override
  State<AntParadeScreen> createState() => _AntParadeScreenState();
}

class _AntParadeScreenState extends State<AntParadeScreen> with JobSession {
  late ParadeRound _roundData;
  late List<int> _numbers;
  int? _selected;

  @override
  String get moduleId => RewardModuleIds.sequencing;

  @override
  void setUpRound() {
    _roundData = ParadeRound.create(random, level, round);
    _numbers = List<int>.from(_roundData.numbers);
    _selected = null;
  }

  @override
  String mission(BuildContext context) =>
      jobText(_roundData.climbing ? 'mission_up' : 'mission_down');

  void _tapIndex(int index) {
    if (!open) return;
    JungleSound.pop.play();
    setState(() {
      if (_selected == null) {
        _selected = index;
      } else if (_selected == index) {
        _selected = null;
      } else {
        final temp = _numbers[_selected!];
        _numbers[_selected!] = _numbers[index];
        _numbers[index] = temp;
        _selected = null;
        note = null;
      }
    });
  }

  void _swapByDrag(int from, int to) {
    if (!open || from == to) return;
    setState(() {
      final temp = _numbers[from];
      _numbers[from] = _numbers[to];
      _numbers[to] = temp;
      _selected = null;
      note = null;
    });
    JungleSound.pop.play();
  }

  void _march() {
    if (!open) return;
    if (sameOrder(_numbers, _roundData.inOrder)) {
      solve(item: _roundData.inOrder.join(', '), praise: jobText('praise'));
    } else {
      miss(jobText(_roundData.climbing ? 'hint_up' : 'hint_down'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.garden,
      stage: _buildStage,
      actions: [
        PlankButton(
          icon: Icons.flag_rounded,
          label: jobText('march'),
          onTap: open ? _march : null,
        ),
      ],
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final mid = size.width / 2;
    final count = _numbers.length;
    final spacing = math.min(110.0, (size.width - 30) / count);
    final startX = mid - (count - 1) * spacing / 2;
    final y = size.height * 0.55;

    return Stack(
      children: [
        StageItem(
          center: Offset(mid, 50),
          width: 260,
          height: 56,
          child: PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _roundData.climbing ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  _roundData.climbing ? jobText('small_to_big') : jobText('big_to_small'),
                  style: AppTypography.bodyStrong,
                ),
              ],
            ),
          ),
        ),
        // ground line
        Positioned(
          left: 20,
          right: 20,
          top: y + 50,
          height: 10,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF9A6A3A),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        for (var i = 0; i < count; i++)
          StageItem(
            center: Offset(startX + i * spacing, y),
            width: 92,
            height: 120,
            child: DragTarget<int>(
              onWillAcceptWithDetails: (d) => d.data != i,
              onAcceptWithDetails: (d) => _swapByDrag(d.data, i),
              builder: (context, candidates, _) {
                final isTarget = candidates.isNotEmpty;
                final ant = _AntCard(
                  number: _numbers[i],
                  selected: _selected == i,
                  highlighted: isTarget,
                  onTap: () => _tapIndex(i),
                );
                return Draggable<int>(
                  data: i,
                  feedback: Material(color: Colors.transparent, child: SizedBox(width: 92, height: 120, child: ant)),
                  childWhenDragging: Opacity(opacity: 0.35, child: ant),
                  child: ant,
                );
              },
            ),
          ),
      ],
    );
  }
}

class _AntCard extends StatelessWidget {
  const _AntCard({
    required this.number,
    required this.selected,
    required this.highlighted,
    required this.onTap,
  });

  final int number;
  final bool selected;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? AppColors.accent
        : (highlighted ? AppColors.primary : AppColors.plankDark);
    return TapSpot(
      label: '$number',
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF3C4) : AppColors.paper,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: selected ? 3 : 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const JungleArt('ant', width: 48, height: 40),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.plankDark),
              ),
              child: Text('$number', style: AppTypography.numeral.copyWith(fontSize: 24)),
            ),
          ],
        ),
      ),
    );
  }
}
