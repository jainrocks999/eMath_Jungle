import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../stage_bits.dart';
import '../job_session.dart';

/// Patterns: listen to the rhythm and finish it.
class DrumCircleScreen extends StatefulWidget {
  const DrumCircleScreen({super.key});

  @override
  State<DrumCircleScreen> createState() => _DrumCircleScreenState();
}

class _DrumCircleScreenState extends State<DrumCircleScreen> with JobSession {
  late DrumBeat _roundData;
  final List<int> _answers = [];
  bool _playing = false;
  int? _lit;

  static const _drumShapes = [Icons.circle, Icons.square_rounded, Icons.change_history_rounded];
  static const _drumColors = [Color(0xFF4A90D9), Color(0xFF5AAE5A), Color(0xFFE06B6B)];
  static const _sounds = [JungleSound.drumLow, JungleSound.drumMid, JungleSound.drumHigh];

  @override
  String get moduleId => RewardModuleIds.patterns;

  @override
  void setUpRound() {
    _roundData = DrumBeat.create(random, level, round);
    _answers.clear();
    _playing = false;
    _lit = null;
  }

  @override
  String mission(BuildContext context) => jobText('mission');

  @override
  void announce() {
    super.announce();
    _playPattern();
  }

  Future<void> _playPattern() async {
    if (_playing) return;
    setState(() => _playing = true);
    for (var i = 0; i < _roundData.heard; i++) {
      if (!mounted) return;
      final drum = _roundData.beats[i];
      setState(() => _lit = drum);
      _sounds[drum].play();
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() => _lit = null);
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    if (!mounted) return;
    setState(() {
      _playing = false;
      _lit = null;
    });
  }

  void _tapDrum(int drum) {
    if (!open || _playing) return;
    final needed = _roundData.beats.length - _roundData.heard;
    if (_answers.length >= needed) return;
    JungleSound.pop.play();
    _sounds[drum].play();
    setState(() {
      _answers.add(drum);
      _lit = drum;
      note = null;
    });
    Future<void>.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _lit = null);
    });

    if (_answers.length == needed) {
      _check();
    }
  }

  void _undo() {
    if (!open || _answers.isEmpty || _playing) return;
    JungleSound.pop.play();
    setState(() => _answers.removeLast());
  }

  void _check() {
    final needed = _roundData.beats.length - _roundData.heard;
    final start = _roundData.heard;
    bool ok = true;
    for (var i = 0; i < needed; i++) {
      if (_answers[i] != _roundData.beats[start + i]) {
        ok = false;
        break;
      }
    }
    if (ok) {
      solve(item: _roundData.kind, praise: jobText('praise'));
    } else {
      setState(() => _answers.clear());
      miss(jobText('try_again'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.canopy,
      stage: _buildStage,
      actions: [
        PlankButton(
          icon: Icons.replay_rounded,
          label: jobText('play'),
          onTap: open && !_playing ? _playPattern : null,
        ),
        PlankButton(
          icon: Icons.undo_rounded,
          label: jobText('undo'),
          onTap: open && _answers.isNotEmpty && !_playing ? _undo : null,
        ),
      ],
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final mid = size.width / 2;
    final beats = _roundData.beats;
    final heard = _roundData.heard;
    final total = beats.length;
    final slotW = math.min(54.0, (size.width - 24) / total);
    final startX = mid - (total - 1) * slotW / 2;

    return Stack(
      children: [
        // pattern row
        for (var i = 0; i < total; i++)
          StageItem(
            center: Offset(startX + i * slotW, size.height * 0.28),
            width: slotW - 6,
            height: 58,
            child: _BeatSlot(
              drum: i < heard ? beats[i] : (i - heard < _answers.length ? _answers[i - heard] : null),
              isMissing: i >= heard,
              isNext: i == heard + _answers.length && open,
              showShape: true,
            ),
          ),
        // drums
        for (var d = 0; d < 3; d++)
          StageItem(
            center: Offset(mid + (d - 1) * 130.0, size.height * 0.68),
            width: 110,
            height: 140,
            child: TapSpot(
              label: '${d + 1}',
              onTap: () => _tapDrum(d),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _lit == d ? _drumColors[d].withValues(alpha: 0.25) : AppColors.paper.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _lit == d ? _drumColors[d] : AppColors.plankDark,
                    width: _lit == d ? 3.5 : 2.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_drumShapes[d], color: _drumColors[d], size: 28),
                    const SizedBox(height: 4),
                    // use emoji as visual if art missing / to be safe
                    Text(
                      d == 0 ? '🪘' : (d == 1 ? '🥁' : '🛢️'),
                      style: const TextStyle(fontSize: 34),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(color: _drumColors[d], shape: BoxShape.circle),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BeatSlot extends StatelessWidget {
  const _BeatSlot({
    required this.drum,
    required this.isMissing,
    required this.isNext,
    required this.showShape,
  });
  final int? drum;
  final bool isMissing;
  final bool isNext;
  final bool showShape;

  static const _drumShapes = [Icons.circle, Icons.square_rounded, Icons.change_history_rounded];
  static const _drumColors = [Color(0xFF4A90D9), Color(0xFF5AAE5A), Color(0xFFE06B6B)];

  @override
  Widget build(BuildContext context) {
    final filled = drum != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: filled
            ? _drumColors[drum!].withValues(alpha: 0.18)
            : (isNext ? const Color(0xFFFFF3C4) : const Color(0x22FFFFFF)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isNext ? AppColors.accent : (filled ? _drumColors[drum!] : Colors.white54),
          width: isNext ? 2.5 : 1.5,
        ),
      ),
      child: Center(
        child: filled
            ? Icon(_drumShapes[drum!], color: _drumColors[drum!], size: 28)
            : Text('?', style: TextStyle(fontSize: 20, color: isMissing ? Colors.white70 : Colors.white38)),
      ),
    );
  }
}
