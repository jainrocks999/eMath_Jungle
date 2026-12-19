import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_ambient.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../job_session.dart';
import '../stage_bits.dart';

/// Night safari: find the hidden animals and count them.
class NightSafariScreen extends StatefulWidget {
  const NightSafariScreen({super.key});

  @override
  State<NightSafariScreen> createState() => _NightSafariScreenState();
}

class _NightSafariScreenState extends State<NightSafariScreen> with JobSession {
  late SafariRound _roundData;
  final Set<int> _lit = {};
  int _answer = 0;

  @override
  String get moduleId => RewardModuleIds.miniQuiz;

  @override
  void setUpRound() {
    _roundData = SafariRound.create(random, level, round);
    _lit.clear();
    _answer = 0;
  }

  @override
  String mission(BuildContext context) {
    final names = _roundData.lookFor
        .map((a) => context.tr('jobs.animals.$a'))
        .join(' + ');
    return jobText('mission', {'animal': names});
  }

  String get _item => _roundData.lookFor.length == 1 ? 'one_kind' : 'two_kinds';

  void _reveal(int index) {
    if (!open || _lit.contains(index)) return;
    setState(() => _lit.add(index));
    JungleSound.pop.play();
  }

  void _changeAnswer(int delta) {
    if (!open) return;
    final next = (_answer + delta).clamp(0, 20);
    if (next == _answer) return;
    JungleSound.pop.play();
    setState(() {
      _answer = next;
      note = null;
    });
    say('$next');
  }

  void _send() {
    if (!open) return;
    if (_answer == _roundData.answer) {
      // Lights come on when right.
      setState(() {
        for (var i = 0; i < _roundData.hidden.length; i++) {
          _lit.add(i);
        }
      });
      solve(item: _item, praise: jobText('praise'));
    } else {
      miss(_answer < _roundData.answer
          ? jobText('too_few')
          : jobText('too_many'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.night,
      hideAmbient: const {AmbientKind.firefly},
      stage: _buildStage,
      actions: [
        RoundButton(
          icon: Icons.remove_rounded,
          label: '-',
          onTap: open ? () => _changeAnswer(-1) : () {},
        ),
        Container(
          width: 72,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.plankDark, width: 2.5),
          ),
          child: Text('$_answer', style: AppTypography.numeral),
        ),
        RoundButton(
          icon: Icons.add_rounded,
          label: '+',
          onTap: open ? () => _changeAnswer(1) : () {},
        ),
        const SizedBox(width: 8),
        PlankButton(
          icon: Icons.check_rounded,
          label: jobText('send'),
          onTap: open ? _send : null,
        ),
      ],
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final mid = size.width / 2;
    final cols = 3;
    final rows = 3;
    final cellW = math.min(110.0, (size.width - 120) / cols);
    final cellH = math.min(100.0, (size.height - 140) / rows);
    final gridW = cols * cellW;
    final left = mid - gridW / 2 + cellW / 2;
    final top = 90.0;

    // Torch position follows drag; default near left side.
    return Stack(
      children: [
        // target animals hint
        StageItem(
          center: Offset(mid, 32),
          width: math.min(360, size.width - 20),
          height: 56,
          child: PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🔦 ', style: TextStyle(fontSize: 24)),
                for (final a in _roundData.lookFor) ...[
                  JungleArt(a, width: 40, height: 40),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    mission(context),
                    style: AppTypography.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        for (var r = 0; r < rows; r++)
          for (var c = 0; c < cols; c++)
            () {
              final i = r * cols + c;
              final animal = _roundData.hidden[i];
              final isLit = _lit.contains(i) || finished;
              return StageItem(
                center: Offset(left + c * cellW, top + r * cellH + cellH / 2),
                width: cellW - 8,
                height: cellH - 8,
                child: DragTarget<String>(
                  onWillAcceptWithDetails: (_) => !isLit,
                  onAcceptWithDetails: (_) => _reveal(i),
                  builder: (context, candidates, _) {
                    final glowing = candidates.isNotEmpty;
                    return TapSpot(
                      label: isLit ? (animal ?? '') : jobText('spot'),
                      onTap: () {
                        // also allow tap if "torch mode" - but easier to just reveal on tap too
                        // The instruction says drag torch; we support both.
                        _reveal(i);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isLit
                              ? const Color(0xFF264D3A)
                              : (glowing
                                  ? const Color(0xFF3A6A50)
                                  : const Color(0xFF132B22)),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isLit
                                ? const Color(0xFFF6D66A)
                                : const Color(0xFF2E5A45),
                            width: isLit ? 2.5 : 1.5,
                          ),
                          boxShadow: isLit
                              ? [
                                  const BoxShadow(
                                      color: Color(0x66F6D66A), blurRadius: 12)
                                ]
                              : null,
                        ),
                        child: Center(
                          child: isLit
                              ? (animal == null
                                  ? const Text('🌿',
                                      style: TextStyle(fontSize: 28))
                                  : JungleArt(animal, width: 52, height: 52))
                              : const Text('?',
                                  style: TextStyle(
                                      fontSize: 28, color: Color(0x88FFFFFF))),
                        ),
                      ),
                    );
                  },
                ),
              );
            }(),
        // Draggable torch
        if (!finished)
          StageItem(
            center: Offset(mid, size.height - 40),
            width: 90,
            height: 70,
            child: Draggable<String>(
              data: 'torch',
              feedback: const Material(
                color: Colors.transparent,
                child: Text('🔦', style: TextStyle(fontSize: 56)),
              ),
              childWhenDragging: Opacity(
                opacity: 0.4,
                child: _torchLabel(context),
              ),
              child: _torchLabel(context),
            ),
          ),
      ],
    );
  }

  Widget _torchLabel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3C4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.plankDark, width: 2),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🔦', style: TextStyle(fontSize: 30)),
          SizedBox(width: 4),
          Icon(Icons.open_with_rounded, size: 18, color: Color(0xFF5B3A1A)),
        ],
      ),
    );
  }
}
