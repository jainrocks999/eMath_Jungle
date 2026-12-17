import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../job_session.dart';
import '../stage_bits.dart';

/// Recognising numbers: help the frog cross the river by hopping to the number
/// that is called out. Wrong pads sink.
class LilyPadsScreen extends StatefulWidget {
  const LilyPadsScreen({super.key});

  @override
  State<LilyPadsScreen> createState() => _LilyPadsScreenState();
}

class _LilyPadsScreenState extends State<LilyPadsScreen> with JobSession {
  static const Duration _glide = Duration(milliseconds: 650);

  final List<PadRow> _rows = [];
  final Set<int> _sunk = {};

  /// Where the frog sits on the row behind it; 1 is the middle.
  int _frogColumn = 1;

  /// Where the frog has just landed on the current row.
  int? _landed;

  @override
  String get moduleId => RewardModuleIds.findNumber;

  PadRow get _row => _rows[round];

  @override
  void setUpRound() {
    if (round == 0) {
      _rows.clear();
      for (var i = 0; i < rounds; i++) {
        _rows.add(
          PadRow.create(
            random,
            level,
            avoid: _rows.isEmpty ? null : _rows.last.target,
          ),
        );
      }
      _landed = null;
      _frogColumn = 1;
    }
    _frogColumn = _landed ?? _frogColumn;
    _landed = null;
    _sunk.clear();
  }

  @override
  String mission(BuildContext context) => jobText('mission', {
        'word': AppLocalization.numberWord(context, _row.target),
      });

  void _hopTo(int column) {
    if (!open || _sunk.contains(column)) return;
    final number = _row.pads[column];
    if (number == _row.target) {
      JungleSound.plop.play();
      setState(() => _landed = column);
      solve(
        item: '$number',
        praise: jobText('praise', {
          'word': AppLocalization.numberWord(context, number),
        }),
      );
    } else {
      JungleSound.plop.play();
      setState(() => _sunk.add(column));
      miss(
        jobText('sunk', {
          'wrong': AppLocalization.numberWord(context, number),
          'word': AppLocalization.numberWord(context, _row.target),
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.river,
      stage: _buildStage,
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final shore = size.height * 0.84;
    final rowGap = math.min(130.0, size.height * 0.29);
    final columnGap = math.min(150.0, size.width / 3);

    double padX(int column) => size.width / 2 + (column - 1) * columnGap;
    // Once a row is crossed, the river slides down by one row.
    double rowY(int row) => shore - (row - round + 1) * rowGap;

    final landed = _landed;
    final frog = landed == null
        ? Offset(padX(_frogColumn), shore)
        : Offset(padX(landed), rowY(round));

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (round == 0)
          StageItem(
            key: const ValueKey('start'),
            center: Offset(padX(1), shore),
            width: 130,
            height: 92,
            child: const JungleArt('lily_pad'),
          ),
        for (var row = math.max(0, round - 1);
            row < math.min(_rows.length, round + 3);
            row++)
          for (var column = 0; column < _rows[row].pads.length; column++)
            StageItem(
              key: ValueKey('pad-$row-$column'),
              move: _glide,
              center: Offset(padX(column), rowY(row)),
              width: 112,
              height: 80,
              child: _Pad(
                number: _rows[row].pads[column],
                numberVisible: row == round,
                sunk: row == round && _sunk.contains(column),
                onTap: row == round && open ? () => _hopTo(column) : null,
              ),
            ),
        StageItem(
          key: const ValueKey('frog'),
          move: const Duration(milliseconds: 420),
          curve: Curves.easeOutBack,
          center: frog - const Offset(0, 26),
          width: 88,
          height: 88,
          child: const IgnorePointer(child: JungleArt('frog')),
        ),
      ],
    );
  }
}

class _Pad extends StatelessWidget {
  const _Pad({
    required this.number,
    required this.numberVisible,
    required this.sunk,
    required this.onTap,
  });

  final int number;
  final bool numberVisible;
  final bool sunk;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeInBack,
      scale: sunk ? 0.55 : 1,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 360),
        opacity: sunk ? 0.25 : 1,
        child: TapSpot(
          label: numberVisible ? '$number' : '',
          onTap: sunk ? null : onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Positioned.fill(child: JungleArt('lily_pad')),
              if (numberVisible)
                Container(
                  width: 58,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text('$number', style: AppTypography.numeral),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
