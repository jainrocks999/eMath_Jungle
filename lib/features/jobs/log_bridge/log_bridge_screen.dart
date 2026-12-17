import 'dart:math' as math;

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

/// Addition: build a log bridge that fits the gap exactly.
class LogBridgeScreen extends StatefulWidget {
  const LogBridgeScreen({super.key});

  @override
  State<LogBridgeScreen> createState() => _LogBridgeScreenState();
}

class _LogBridgeScreenState extends State<LogBridgeScreen> with JobSession {
  late BridgeRound _roundData;
  final List<int> _placed = []; // log lengths placed in order
  bool _splash = false;
  bool _crossed = false;

  @override
  String get moduleId => RewardModuleIds.addition;

  @override
  void setUpRound() {
    _roundData = BridgeRound.create(random, level, round);
    _placed.clear();
    _splash = false;
    _crossed = false;
  }

  int get _total => _placed.fold(0, (a, b) => a + b);

  @override
  String mission(BuildContext context) =>
      jobText('mission', {'gap': '${_roundData.gap}'});

  void _placeLog(int length) {
    if (!open || _splash) return;
    final newTotal = _total + length;
    if (newTotal > _roundData.gap) {
      JungleSound.plop.play();
      setState(() {
        _splash = true;
        note = jobText('too_long');
      });
      say(jobText('too_long'));
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() => _splash = false);
      });
      return;
    }
    JungleSound.pop.play();
    setState(() {
      _placed.add(length);
      note = null;
    });
    if (newTotal == _roundData.gap) {
      _cross();
    } else {
      say('$_total');
    }
  }

  void _removeLog(int index) {
    if (!open) return;
    JungleSound.pop.play();
    setState(() {
      _placed.removeAt(index);
      note = null;
    });
  }

  void _cross() {
    final item = _placed.join(' + ');
    setState(() => _crossed = true);
    solve(item: item, praise: jobText('praise'));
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
    final mid = size.width / 2;
    final bankY = size.height * 0.55;
    final gapWidth = math.min(260.0, size.width * 0.45);
    final leftBankRight = mid - gapWidth / 2;
    final rightBankLeft = mid + gapWidth / 2;

    // laid logs visual
    final placedWidgets = <Widget>[];
    double x = leftBankRight;
    for (var i = 0; i < _placed.length; i++) {
      final len = _placed[i];
      final w = (len / _roundData.gap) * gapWidth;
      placedWidgets.add(
        Positioned(
          left: x,
          top: bankY - 20,
          width: w,
          height: 40,
          child: TapSpot(
            label: '${_placed[i]}',
            onTap: () => _removeLog(i),
            child: _LogPiece(length: len, width: w, highlight: true),
          ),
        ),
      );
      x += w;
    }

    final tigerX = _crossed ? rightBankLeft + 40 : leftBankRight - 50;

    return Stack(
      children: [
        // river/gap
        Positioned(
          left: leftBankRight,
          top: bankY - 10,
          width: gapWidth,
          height: 120,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF5CB8E6).withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '${_roundData.gap}',
                style: AppTypography.hero.copyWith(
                  fontSize: 44,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
          ),
        ),
        // left bank
        Positioned(
          left: 0,
          top: bankY - 30,
          width: leftBankRight,
          height: 140,
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF7A5A2E),
              borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
            ),
          ),
        ),
        // right bank
        Positioned(
          left: rightBankLeft,
          top: bankY - 30,
          width: size.width - rightBankLeft,
          height: 140,
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF7A5A2E),
              borderRadius: BorderRadius.horizontal(left: Radius.circular(12)),
            ),
          ),
        ),
        // placed logs
        ...placedWidgets,
        // gap label
        StageItem(
          center: Offset(mid, bankY - 54),
          width: 160,
          height: 48,
          child: PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Center(
              child: Text(
                '$_total / ${_roundData.gap}',
                style: AppTypography.h3,
              ),
            ),
          ),
        ),
        // tiger
        StageItem(
          center: Offset(tigerX, bankY - 60),
          width: 90,
          height: 90,
          child: JungleArt(_crossed ? 'tiger' : 'tiger', label: jobText('tiger')),
        ),
        // logs on bank to pick
        for (var i = 0; i < _roundData.logs.length; i++)
          StageItem(
            center: Offset(
              40.0 + (i % 4) * 78.0,
              size.height - 70 - (i ~/ 4) * 60.0,
            ),
            width: 72,
            height: 48,
            child: TapSpot(
              label: '${_roundData.logs[i]}',
              onTap: open ? () => _placeLog(_roundData.logs[i]) : null,
              child: _LogPiece(length: _roundData.logs[i], width: 72, highlight: false),
            ),
          ),
        if (_splash)
          StageItem(
            center: Offset(mid, bankY + 30),
            width: 120,
            height: 50,
            child: const Center(
              child: Text('💦', style: TextStyle(fontSize: 40)),
            ),
          ),
      ],
    );
  }
}

class _LogPiece extends StatelessWidget {
  const _LogPiece({required this.length, required this.width, required this.highlight});
  final int length;
  final double width;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 40,
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFD8A86A) : const Color(0xFFC8924C),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF6E4318), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 3, offset: Offset(0, 2))],
      ),
      alignment: Alignment.center,
      child: Text(
        '$length',
        style: AppTypography.h3.copyWith(color: const Color(0xFF4A2A0A)),
      ),
    );
  }
}
