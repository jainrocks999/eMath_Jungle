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

/// Division: share bananas fairly among friends.
class FairPicnicScreen extends StatefulWidget {
  const FairPicnicScreen({super.key});

  @override
  State<FairPicnicScreen> createState() => _FairPicnicScreenState();
}

class _FairPicnicScreenState extends State<FairPicnicScreen> with JobSession {
  late PicnicRound _roundData;
  late List<int> _plates; // bananas per monkey

  @override
  String get moduleId => RewardModuleIds.division;

  @override
  void setUpRound() {
    _roundData = PicnicRound.create(random, level);
    _plates = List<int>.filled(_roundData.friends, 0);
  }

  int get _left => _roundData.total - _plates.fold(0, (a, b) => a + b);

  @override
  String mission(BuildContext context) => jobText('mission', {
        'total': '${_roundData.total}',
        'friends': '${_roundData.friends}',
      });

  void _give(int index) {
    if (!open || _left <= 0) return;
    JungleSound.pop.play();
    setState(() {
      _plates[index]++;
      note = null;
    });
    _check();
  }

  void _takeBack(int index) {
    if (!open || _plates[index] <= 0) return;
    JungleSound.pop.play();
    setState(() {
      _plates[index]--;
      note = null;
    });
  }

  void _check() {
    if (_left != 0) return;
    final allSame = _plates.every((p) => p == _roundData.each);
    if (allSame) {
      solve(
        item: '${_roundData.total} ÷ ${_roundData.friends}',
        praise: jobText('praise'),
      );
    } else {
      miss(jobText('not_equal'));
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
          icon: Icons.check_rounded,
          label: jobText('check'),
          onTap: open ? _checkManual : null,
        ),
      ],
    );
  }

  void _checkManual() {
    if (!open) return;
    if (_left > 0) {
      miss(jobText('bananas_left', {'count': '$_left'}));
      return;
    }
    _check();
  }

  Widget _buildStage(BuildContext context, Size size) {
    final mid = size.width / 2;
    final count = _roundData.friends;
    final spacing = math.min(150.0, (size.width - 40) / count);
    final startX = mid - (count - 1) * spacing / 2;

    return Stack(
      children: [
        // pile
        StageItem(
          center: Offset(mid, 70),
          width: 220,
          height: 90,
          child: PaperCard(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const JungleArt('banana', width: 44, height: 44),
                const SizedBox(width: 8),
                Text('x $_left', style: AppTypography.h2),
              ],
            ),
          ),
        ),
        for (var i = 0; i < count; i++)
          StageItem(
            center: Offset(startX + i * spacing, size.height * 0.56),
            width: 120,
            height: 220,
            child: _MonkeyPlate(
              bananas: _plates[i],
              onGive: () => _give(i),
              onTakeBack: () => _takeBack(i),
              giveLabel: jobText('give'),
              takeLabel: jobText('take_back'),
            ),
          ),
      ],
    );
  }
}

class _MonkeyPlate extends StatelessWidget {
  const _MonkeyPlate({
    required this.bananas,
    required this.onGive,
    required this.onTakeBack,
    required this.giveLabel,
    required this.takeLabel,
  });
  final int bananas;
  final VoidCallback onGive;
  final VoidCallback onTakeBack;
  final String giveLabel;
  final String takeLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TapSpot(
          label: giveLabel,
          onTap: onGive,
          child: const JungleArt('monkey', width: 78, height: 78),
        ),
        const SizedBox(height: 6),
        TapSpot(
          label: takeLabel,
          onTap: onTakeBack,
          child: Container(
            width: 100,
            height: 100,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.plankDark, width: 2.5),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      for (var i = 0; i < bananas; i++)
                        const Padding(
                          padding: EdgeInsets.all(1),
                          child: JungleArt('banana', width: 22, height: 22),
                        ),
                      if (bananas == 0)
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text('🍽️', style: TextStyle(fontSize: 26)),
                        ),
                    ],
                  ),
                ),
                Text('$bananas', style: AppTypography.h3),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
