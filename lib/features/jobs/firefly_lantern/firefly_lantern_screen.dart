import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_ambient.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../job_session.dart';
import 'firefly_lantern_widgets.dart';
import 'widgets/lantern_close_button.dart';

/// Learning numbers: catch exactly the right number of fireflies, hearing the
/// count grow, then close the lantern.
class FireflyLanternScreen extends StatefulWidget {
  const FireflyLanternScreen({super.key});

  @override
  State<FireflyLanternScreen> createState() => _FireflyLanternScreenState();
}

class _FireflyLanternScreenState extends State<FireflyLanternScreen>
    with JobSession {
  static const int _maxInside = 20;

  List<int> _targets = const [];
  int _caught = 0;
  int _lanternShakes = 0;
  int _wrongCount = 0;

  @override
  String get moduleId => RewardModuleIds.learnNumbers;

  int get _target => _targets[round];

  @override
  void setUpRound() {
    if (round == 0) _targets = lanternTargets(random, level, rounds);
    _caught = 0;
    _lanternShakes = 0;
    _wrongCount = 0;
  }

  @override
  String mission(BuildContext context) => jobText('mission', {
        'count': '$_target',
        'word': AppLocalization.numberWord(context, _target),
      });

  void _catchFirefly() {
    if (!open || _caught >= _maxInside) return;
    JungleSound.pop.play();
    setState(() {
      _caught++;
      note = null;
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
      final praise = jobText('praise', {
        'word': AppLocalization.numberWord(context, _target),
      });
      solve(item: '$_target', praise: praise);
      after(const Duration(milliseconds: 900), () {
        if (mounted) say(context.tr('jobs.learn_numbers.encourage'));
      });
    } else {
      setState(() {
        _lanternShakes++;
        _wrongCount++;
      });
      miss(jobText(_caught < _target ? 'too_few' : 'too_many'));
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
        LanternCloseButton(
          label: jobText('close'),
          onTap: _closeLantern,
          locked: !open,
          round: round,
          wrongCount: _wrongCount,
          count: _caught,
        ),
      ],
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final skyHeight = size.height * 0.36;
    final lanternHeight = (size.height * 0.60).clamp(180.0, 420.0);
    final lanternWidth = lanternHeight * 0.8;
    final lanternCenter = Offset(
      size.width * 0.38,
      size.height - lanternHeight / 2 - 4,
    );
    final countCardWidth = (size.width * 0.22).clamp(90.0, 140.0);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        StageItem(
          center: lanternCenter,
          width: lanternWidth + LanternDropZone.hitPadding * 2,
          height: lanternHeight + LanternDropZone.hitPadding * 2,
          child: LanternDropZone(
            count: _caught,
            maxCount: _maxInside,
            canAccept: open && _caught < _maxInside,
            onAccept: (_) => _catchFirefly(),
            onLetGo: _letOneGo,
            letGoLabel: jobText('let_go'),
            shakeCount: _lanternShakes,
            width: lanternWidth,
            height: lanternHeight,
          ),
        ),
        StageItem(
          center: Offset(size.width * 0.82, size.height * 0.68),
          width: countCardWidth,
          height: 130,
          child: CountCard(count: _caught, width: countCardWidth),
        ),
        if (_caught == 0 && !finished)
          StageItem(
            center: Offset(size.width * 0.62, size.height * 0.18),
            width: 170,
            height: 90,
            child: DragHint(text: jobText('drag_hint')),
          ),
        if (!finished)
          Positioned(
            left: 0,
            top: 0,
            child: FireflySky(
              skySize: Size(size.width, skyHeight),
              enabled: open,
              canCatch: _caught < _maxInside,
              onCatch: _catchFirefly,
              catchLabel: jobText('catch_one'),
            ),
          ),
      ],
    );
  }
}
