import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../job_session.dart';
import '../stage_bits.dart';

/// Learning numbers: catch exactly the right number of fireflies, hearing the
/// count grow, then close the lantern.
class FireflyLanternScreen extends StatefulWidget {
  const FireflyLanternScreen({super.key});

  @override
  State<FireflyLanternScreen> createState() => _FireflyLanternScreenState();
}

class _FireflyLanternScreenState extends State<FireflyLanternScreen>
    with SingleTickerProviderStateMixin, JobSession {
  static const int _flying = 6;
  static const int _mostInside = 20;

  late final AnimationController _drift;
  List<int> _targets = const [];
  int _caught = 0;

  /// Home spot of each flying firefly, as fractions of the sky.
  final List<Offset> _homes = [];

  @override
  String get moduleId => RewardModuleIds.learnNumbers;

  int get _target => _targets[round];

  @override
  void initState() {
    _drift = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
    super.initState();
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  void setUpRound() {
    if (round == 0) _targets = lanternTargets(random, level, rounds);
    _caught = 0;
    _homes
      ..clear()
      ..addAll([for (var i = 0; i < _flying; i++) _newHome(i)]);
  }

  /// Each firefly keeps to its own column, so two never sit on one spot.
  Offset _newHome(int index) =>
      Offset((index + 0.5) / _flying, 0.2 + random.nextDouble() * 0.6);

  @override
  String mission(BuildContext context) => jobText('mission', {
        'count': '$_target',
        'word': AppLocalization.numberWord(context, _target),
      });

  void _catch(int index) {
    if (!open || _caught >= _mostInside) return;
    JungleSound.pop.play();
    setState(() {
      _caught++;
      note = null;
      _homes[index] = _newHome(index);
    });
    say(AppLocalization.numberWord(context, _caught));
  }

  void _letOneGo() {
    if (!open || _caught == 0) return;
    JungleSound.pop.play();
    setState(() => _caught--);
    say(AppLocalization.numberWord(context, _caught));
  }

  void _closeLantern() {
    if (!open) return;
    if (_caught == _target) {
      solve(
        item: '$_target',
        praise: jobText('praise', {
          'word': AppLocalization.numberWord(context, _target),
        }),
      );
    } else {
      miss(jobText(_caught < _target ? 'too_few' : 'too_many'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.night,
      stage: _buildStage,
      actions: [
        PlankButton(
          icon: Icons.lock_rounded,
          label: jobText('close'),
          onTap: open ? _closeLantern : null,
        ),
      ],
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final sky = size.height * 0.36;
    final lanternHeight = size.height * 0.60;
    final lanternWidth = lanternHeight * 0.8;
    final lanternCenter =
        Offset(size.width * 0.38, size.height - lanternHeight / 2 - 4);

    return Stack(
      children: [
        StageItem(
          center: lanternCenter,
          width: lanternWidth,
          height: lanternHeight,
          child: TapSpot(
            label: jobText('let_go'),
            onTap: _letOneGo,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const JungleArt('lantern'),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    lanternWidth * 0.26,
                    lanternHeight * 0.28,
                    lanternWidth * 0.26,
                    lanternHeight * 0.18,
                  ),
                  child: _InsideLantern(count: _caught),
                ),
              ],
            ),
          ),
        ),
        StageItem(
          center: Offset(size.width * 0.82, size.height * 0.68),
          width: 108,
          height: 118,
          child: PaperCard(
            padding: const EdgeInsets.all(6),
            child: FittedBox(
              child: Column(
                children: [
                  Text(
                    '$_caught',
                    style: AppTypography.hero.copyWith(fontSize: 64),
                  ),
                  Text(
                    AppLocalization.numberWord(context, _caught),
                    style: AppTypography.h3,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!finished)
          AnimatedBuilder(
            animation: _drift,
            builder: (context, _) => SizedBox.fromSize(
              size: size,
              child: Stack(
                children: [
                  for (var i = 0; i < _homes.length; i++)
                    _flyingFirefly(i, Size(size.width, sky)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _flyingFirefly(int index, Size sky) {
    final t = _drift.value * 2 * math.pi;
    final home = _homes[index];
    final dx = math.sin(t * 2 + index * 1.7) * 9;
    final dy = math.cos(t * 3 + index * 2.3) * 12;
    return StageItem(
      center: Offset(
        home.dx * sky.width + dx,
        28 + home.dy * (sky.height - 40) + dy,
      ),
      width: 58,
      height: 58,
      child: TapSpot(
        label: jobText('catch_one'),
        onTap: open ? () => _catch(index) : null,
        child: const JungleArt('firefly'),
      ),
    );
  }
}

/// Caught fireflies in rows of five, so the amount can be seen at a glance.
class _InsideLantern extends StatelessWidget {
  const _InsideLantern({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      verticalDirection: VerticalDirection.up,
      children: [
        for (var row = 0; row < 4; row++)
          Expanded(
            child: Row(
              children: [
                for (var column = 0; column < 5; column++)
                  Expanded(
                    child: AnimatedScale(
                      scale: row * 5 + column < count ? 1 : 0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutBack,
                      child: const JungleArt('firefly'),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
