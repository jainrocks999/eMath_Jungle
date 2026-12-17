import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../job_session.dart';
import '../stage_bits.dart';

/// Subtraction: climb down the tree by N steps.
class SlothTreeScreen extends StatefulWidget {
  const SlothTreeScreen({super.key});

  @override
  State<SlothTreeScreen> createState() => _SlothTreeScreenState();
}

class _SlothTreeScreenState extends State<SlothTreeScreen> with JobSession {
  late ClimbRound _roundData;
  int _wrongTries = 0;
  bool _showSteps = false;
  int? _slothAt;

  @override
  String get moduleId => RewardModuleIds.subtraction;

  @override
  void setUpRound() {
    _roundData = ClimbRound.create(random, level);
    _wrongTries = 0;
    _showSteps = false;
    _slothAt = _roundData.start;
  }

  @override
  String mission(BuildContext context) => jobText('mission', {
        'start': '${_roundData.start}',
        'steps': '${_roundData.steps}',
      });

  void _pick(int branch) {
    if (!open) return;
    if (branch == _roundData.stop) {
      JungleSound.right.play();
      setState(() => _slothAt = branch);
      solve(
        item: '${_roundData.start} − ${_roundData.steps}',
        praise: jobText('praise'),
      );
    } else {
      _wrongTries++;
      if (_wrongTries >= 2) {
        setState(() => _showSteps = true);
      }
      miss(_wrongTries >= 2 ? jobText('hint_steps') : jobText('try_again'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.canopy,
      stage: _buildStage,
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final mid = size.width / 2;
    final branches = <int>[];
    for (var n = _roundData.highest; n >= _roundData.lowest; n--) {
      branches.add(n);
    }
    final top = 40.0;
    final bottom = size.height - 40.0;
    final usable = bottom - top;
    final gap = branches.length <= 1 ? 0.0 : usable / (branches.length - 1);

    double yFor(int n) {
      final index = _roundData.highest - n;
      return top + index * gap;
    }

    final slothY = yFor(_slothAt ?? _roundData.start);

    return Stack(
      children: [
        // trunk
        Positioned(
          left: mid - 28,
          top: 10,
          width: 56,
          height: size.height - 20,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF8B5A2B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF5B3A1A), width: 2),
            ),
          ),
        ),
        for (final n in branches)
          StageItem(
            center: Offset(mid + (n.isEven ? 55 : -55), yFor(n)),
            width: 120,
            height: 44,
            child: _Branch(
              number: n,
              onTap: open ? () => _pick(n) : null,
              isStart: n == _roundData.start,
              isStop: _showSteps && n == _roundData.stop,
              inPath: _showSteps &&
                  n <= _roundData.start &&
                  n >= _roundData.stop,
            ),
          ),
        // sloth
        StageItem(
          center: Offset(mid + ((_slothAt ?? _roundData.start).isEven ? 20 : -20), slothY - 34),
          width: 72,
          height: 72,
          child: const JungleArt('sloth'),
        ),
        // formula hint
        StageItem(
          center: Offset(size.width - 70, 50),
          width: 120,
          height: 60,
          child: PaperCard(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: Text(
                '${_roundData.start} − ${_roundData.steps} = ?',
                style: AppTypography.h3.copyWith(fontSize: 20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Branch extends StatelessWidget {
  const _Branch({
    required this.number,
    required this.onTap,
    required this.isStart,
    required this.isStop,
    required this.inPath,
  });

  final int number;
  final VoidCallback? onTap;
  final bool isStart;
  final bool isStop;
  final bool inPath;

  @override
  Widget build(BuildContext context) {
    Color bg = const Color(0xFFC8924C);
    if (isStop) {
      bg = const Color(0xFFA8E07A);
    } else if (isStart) {
      bg = const Color(0xFFFFD88A);
    } else if (inPath) {
      bg = const Color(0xFFEED59A);
    }

    return TapSpot(
      label: '$number',
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF6E4318), width: 2),
        ),
        alignment: Alignment.center,
        child: Text('$number', style: AppTypography.numeral.copyWith(fontSize: 22)),
      ),
    );
  }
}
