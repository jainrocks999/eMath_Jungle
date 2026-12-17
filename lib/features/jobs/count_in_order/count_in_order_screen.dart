import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_session.dart';
import '../stage_bits.dart';

/// Learning: count numbers in order from 0 to 30.
class CountInOrderScreen extends StatefulWidget {
  const CountInOrderScreen({super.key});

  @override
  State<CountInOrderScreen> createState() => _CountInOrderScreenState();
}

class _CountInOrderScreenState extends State<CountInOrderScreen>
    with JobSession {
  static const List<List<int>> _chunks = [
    [0, 1, 2, 3, 4, 5],
    [6, 7, 8, 9, 10, 11],
    [12, 13, 14, 15, 16, 17],
    [18, 19, 20, 21, 22, 23],
    [24, 25, 26, 27, 28, 29, 30],
  ];

  late List<int> _numbers; // shuffled display
  final Set<int> _done = {};
  int _next = 0;

  @override
  String get moduleId => RewardModuleIds.countInOrder;

  @override
  int get rounds => _chunks.length;

  List<int> get _chunk => _chunks[round];

  @override
  void setUpRound() {
    _numbers = [..._chunk]..shuffle(random);
    _done.clear();
    _next = _chunk.first;
  }

  @override
  String mission(BuildContext context) => jobText('mission', {
        'from': '${_chunk.first}',
        'to': '${_chunk.last}',
      });

  void _tap(int number) {
    if (!open || _done.contains(number)) return;
    if (number == _next) {
      JungleSound.pop.play();
      tracker.finish('$number');
      setState(() {
        _done.add(number);
        note = null;
      });
      say(AppLocalization.numberWord(context, number));
      final idx = _chunk.indexOf(number);
      if (idx == _chunk.length - 1) {
        // round complete
        Future<void>.delayed(const Duration(milliseconds: 300), () {
          if (!mounted || finished || busy) return;
          solve(praise: jobText('praise'), item: null);
        });
      } else {
        setState(() => _next = _chunk[idx + 1]);
      }
    } else {
      miss(jobText('next_is', {'number': '$_next'}));
    }
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.garden,
      stage: _buildStage,
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final mid = size.width / 2;
    final cols = _numbers.length <= 6 ? 3 : 4;
    final rows = (_numbers.length / cols).ceil();
    final cellW = mathMin(110.0, (size.width - 40) / cols);
    final cellH = mathMin(90.0, (size.height - 170) / rows);
    final gridW = cols * cellW;
    final left = mid - gridW / 2 + cellW / 2;
    final top = 150.0;

    return Stack(
      children: [
        StageItem(
          center: Offset(mid, 48),
          width: mathMin(360, size.width - 20),
          height: 72,
          child: PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(context.tr('jobs.count_in_order.title_line'), style: AppTypography.bodyStrong),
                const SizedBox(height: 2),
                Text(
                  '${_chunk.first} → ${_chunk.last}',
                  style: AppTypography.h2,
                ),
              ],
            ),
          ),
        ),
        StageItem(
          center: Offset(mid, 112),
          width: mathMin(340, size.width - 20),
          height: 40,
          child: Center(
            child: Text(
              jobText('tap_next', {'number': '$_next'}),
              style: AppTypography.bodyStrong.copyWith(color: AppColors.primary),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        for (var i = 0; i < _numbers.length; i++)
          StageItem(
            center: Offset(
              left + (i % cols) * cellW,
              top + (i ~/ cols) * cellH,
            ),
            width: cellW - 10,
            height: cellH - 10,
            child: _NumberTile(
              number: _numbers[i],
              done: _done.contains(_numbers[i]),
              isNext: _numbers[i] == _next && open,
              onTap: () => _tap(_numbers[i]),
            ),
          ),
        StageItem(
          center: Offset(size.width - 60, size.height - 50),
          width: 90,
          height: 90,
          child: const JungleArt('gaju'),
        ),
      ],
    );
  }

  double mathMin(double a, double b) => a < b ? a : b;
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.number,
    required this.done,
    required this.isNext,
    required this.onTap,
  });

  final int number;
  final bool done;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapSpot(
      label: '$number',
      onTap: done ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: done
              ? const Color(0xFFA8E07A)
              : (isNext ? const Color(0xFFFFF3C4) : AppColors.paper),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: done
                ? const Color(0xFF5A9A2A)
                : (isNext ? AppColors.accent : AppColors.plankDark),
            width: isNext ? 3 : 2,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Center(
          child: Text(
            '$number',
            style: AppTypography.numeral.copyWith(
              fontSize: 30,
              color: done ? const Color(0xFF2E5A12) : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
