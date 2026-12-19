import 'package:easy_localization/easy_localization.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../ads/ad_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_routes.dart';
import '../../core/services/parent_controls_service.dart';
import '../../core/services/reward_progress_service.dart';
import '../../shared/jungle/jungle_art.dart';
import '../../shared/jungle/jungle_ambient.dart';
import '../../shared/jungle/jungle_controls.dart';
import '../../shared/jungle/jungle_motion.dart';
import '../../shared/jungle/jungle_stage.dart';
import '../../shared/widgets/bottom_banner_layout.dart';
import 'celebration/celebration_panel.dart';
import 'job_catalog.dart';
import 'job_session.dart';

/// The look shared by all jobs: backdrop, progress leaves, Laal's speech
/// bubble, the stage, and the buttons underneath.
class JobFrame extends StatelessWidget {
  const JobFrame({
    super.key,
    required this.session,
    required this.scene,
    required this.stage,
    this.actions = const [],
    this.ambient = true,
    this.hideAmbient = const {},
    this.showSpeechRow = true,
  });

  final JobSession session;
  final JungleScene scene;
  final Widget Function(BuildContext context, Size size) stage;
  final List<Widget> actions;
  final bool ambient;
  final Set<AmbientKind> hideAmbient;
  final bool showSpeechRow;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          JungleBackdrop(
            scene,
            ambient: ambient,
            hideAmbient: hideAmbient,
          ),
          ScreenBannerHost(
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  JobTopRow(session: session),
                  if (showSpeechRow) _SpeechRow(session: session),
                  Expanded(
                    child: Wobble(
                      count: session.wobbles,
                      child: JungleStage(
                        builder: (context, size) => AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          layoutBuilder: (current, previous) => Stack(
                            fit: StackFit.expand,
                            children: [
                              for (final child in previous) child,
                              if (current != null) current,
                            ],
                          ),
                          transitionBuilder: (child, animation) {
                            final isIncoming =
                                child.key == ValueKey(session.round);
                            if (JungleMotion.still(context)) {
                              return child;
                            }
                            final offset = isIncoming
                                ? Tween<Offset>(
                                    begin: const Offset(0.12, 0),
                                    end: Offset.zero,
                                  ).animate(animation)
                                : Tween<Offset>(
                                    begin: Offset.zero,
                                    end: const Offset(-0.12, 0),
                                  ).animate(animation);
                            return SlideTransition(
                              position: offset,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            );
                          },
                          child: KeyedSubtree(
                            key: ValueKey(session.round),
                            child: stage(context, size),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < actions.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            Flexible(
                              child: PopIn(
                                delay: Duration(milliseconds: i * 60),
                                child: actions[i],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (session.finished) JobDonePanel(session: session),
        ],
      ),
    );
  }
}

class JobTopRow extends StatefulWidget {
  const JobTopRow({super.key, required this.session});

  final JobSession session;

  @override
  State<JobTopRow> createState() => _JobTopRowState();
}

class _JobTopRowState extends State<JobTopRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _speaker = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 750));
  bool _speaking = false;

  @override
  void dispose() {
    _speaker.dispose();
    super.dispose();
  }

  void _announce() {
    widget.session.announce();
    if (JungleMotion.still(context)) return;
    setState(() => _speaking = true);
    _speaker.forward(from: 0).then((_) {
      if (!mounted) return;
      Future<void>.delayed(const Duration(milliseconds: 750), () {
        if (mounted) setState(() => _speaking = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final done = session.finished
        ? session.rounds
        : session.round + (session.busy ? 1 : 0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          RoundButton(
            icon: Icons.arrow_back_rounded,
            label: context.tr('jobs.back'),
            onTap: () => leaveJob(context),
          ),
          Expanded(
            child: Semantics(
              label: context.tr(
                'jobs.progress',
                namedArgs: {'done': '$done', 'total': '${session.rounds}'},
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < session.rounds; i++)
                    TweenAnimationBuilder<double>(
                      key: ValueKey('leaf-$i-${i < done}'),
                      tween: Tween(
                        begin: i < done ? 0.6 : 0.32,
                        end: i < done ? 1 : 0.32,
                      ),
                      duration: JungleMotion.pop,
                      curve: JungleMotion.popCurve,
                      builder: (context, scale, child) => Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: i < done ? 1 : 0.32,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3),
                                child: JungleArt('leaf', width: 32, height: 26),
                              ),
                              if (i == done - 1 && i < session.rounds)
                                Positioned(
                                  left: 10,
                                  top: -8,
                                  child: SparkleBurst(
                                    size: 36,
                                    particleCount: 3,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _speaker,
            builder: (context, child) {
              final pulse = _speaking
                  ? 1 + 0.08 * (1 - (_speaker.value - 0.5).abs() * 2)
                  : 1.0;
              return Transform.scale(scale: pulse, child: child);
            },
            child: RoundButton(
              icon: Icons.volume_up_rounded,
              label: context.tr('jobs.hear_again'),
              onTap: _announce,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeechRow extends StatefulWidget {
  const _SpeechRow({required this.session});

  final JobSession session;

  @override
  State<_SpeechRow> createState() => _SpeechRowState();
}

class _SpeechRowState extends State<_SpeechRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tilt = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  int _lastWobbles = 0;

  @override
  void didUpdateWidget(covariant _SpeechRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.session.wobbles != _lastWobbles &&
        !JungleMotion.still(context)) {
      _lastWobbles = widget.session.wobbles;
      _tilt.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _tilt.dispose();
    super.dispose();
  }

  void _repeatMission() {
    widget.session.say(widget.session.spokenMission(context));
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final text = session.note ?? session.mission(context);
    final fill = session.noteKind == JobNoteKind.hint
        ? AppColors.clayLight
        : session.noteKind == JobNoteKind.praise
            ? AppColors.primaryLight
            : AppColors.paper;
    final textColor = session.noteKind == JobNoteKind.hint
        ? AppColors.textPrimary
        : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Row(
            children: [
              AnimatedBuilder(
                animation: _tilt,
                builder: (context, child) {
                  final t = _tilt.value;
                  final angle = JungleMotion.still(context)
                      ? 0.0
                      : -0.08 * math.sin(t * math.pi * 2);
                  return Transform.rotate(angle: angle, child: child);
                },
                child: Semantics(
                  button: true,
                  label: context.tr('jobs.hear_again'),
                  onTap: _repeatMission,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      HopOnTap(
                        onTap: _repeatMission,
                        child: Laal(size: 68, cheering: session.busy),
                      ),
                      if (session.busy)
                        const Positioned(
                          left: 20,
                          top: -12,
                          child: SparkleBurst(size: 48, particleCount: 6),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 58),
                  alignment: Alignment.centerLeft,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(22),
                      bottomLeft: Radius.circular(22),
                      bottomRight: Radius.circular(22),
                    ),
                    border: Border.all(color: AppColors.plankDark, width: 2.5),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    switchInCurve: Curves.easeOut,
                    transitionBuilder: (child, animation) {
                      if (JungleMotion.still(context)) return child;
                      return ScaleTransition(
                        scale: Tween<double>(begin: 0.9, end: 1).animate(
                          animation,
                        ),
                        child: FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      text,
                      key: ValueKey(text),
                      style: AppTypography.bodyStrong.copyWith(
                        fontSize: 17,
                        height: 1.2,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Leaves a job for the screen it was opened from, or for camp.
void leaveJob(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.home);
  }
}

/// The job after [moduleId], skipping the ones a grown-up has switched off.
JungleJob? nextJobAfter(String moduleId) {
  final start = jungleJobs.indexWhere((job) => job.moduleId == moduleId);
  for (var step = 1; step < jungleJobs.length; step++) {
    final job = jungleJobs[(start + step) % jungleJobs.length];
    if (ParentControlsService.instance.isModuleEnabled(job.moduleId)) {
      return job;
    }
  }
  return null;
}

/// Shown when all rounds are done: thanks from the animal, and the seeds.
class JobDonePanel extends StatelessWidget {
  const JobDonePanel({super.key, required this.session});

  final JobSession session;

  @override
  Widget build(BuildContext context) {
    final job = jobFor(session.moduleId);
    final next = nextJobAfter(session.moduleId);
    final heroName = session.moduleId == RewardModuleIds.learnNumbers
        ? 'firefly'
        : (job.animal == 'buddy' ? 'ranger_hat' : job.animal);

    final buttons = <Widget>[
      if (next != null)
        PlankButton(
          big: true,
          icon: Icons.arrow_forward_rounded,
          label: context.tr('jobs.next_job'),
          onTap: () => _moveOn(
            context,
            () => context.pushReplacement(next.route),
          ),
        ),
      PlankButton(
        label: context.tr('jobs.again'),
        color: AppColors.plank,
        edge: AppColors.plankDark,
        ink: AppColors.textPrimary,
        onTap: session.playAgain,
      ),
      PlankButton(
        label: context.tr('jobs.plant_seeds'),
        color: AppColors.plank,
        edge: AppColors.plankDark,
        ink: AppColors.textPrimary,
        onTap: () => _moveOn(
          context,
          () => context.pushReplacement(AppRoutes.myJungle),
        ),
      ),
    ];

    return CelebrationPanel(
      title: context.tr('jobs.done_title'),
      subtitle: context.tr('jobs.${session.moduleId}.thanks'),
      seedsEarned: RewardProgressService.seedsPerJob,
      hero: JungleArt(heroName, width: 104, height: 104),
      buttons: buttons,
      primaryButtonIsFullWidth: next != null,
      mascotLabel: context.tr('jobs.celebrate_mascot'),
      backdrop: session.moduleId == RewardModuleIds.learnNumbers
          ? CelebrationBackdrop.lantern
          : CelebrationBackdrop.none,
    );
  }

  void _moveOn(BuildContext context, VoidCallback go) {
    AdService.instance.showInterstitialAfterActivity(() {
      if (context.mounted) go();
    });
  }
}
