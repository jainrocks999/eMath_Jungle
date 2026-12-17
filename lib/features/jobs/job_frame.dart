import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../ads/ad_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_routes.dart';
import '../../core/services/parent_controls_service.dart';
import '../../core/services/reward_progress_service.dart';
import '../../shared/jungle/jungle_art.dart';
import '../../shared/jungle/jungle_controls.dart';
import '../../shared/jungle/jungle_stage.dart';
import '../../shared/widgets/bottom_banner_layout.dart';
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
  });

  final JobSession session;
  final JungleScene scene;
  final Widget Function(BuildContext context, Size size) stage;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          JungleBackdrop(scene),
          ScreenBannerHost(
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _TopRow(session: session),
                  _SpeechRow(session: session),
                  Expanded(
                    child: Wobble(
                      count: session.wobbles,
                      child: JungleStage(builder: stage),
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
                            Flexible(child: actions[i]),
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

class _TopRow extends StatelessWidget {
  const _TopRow({required this.session});

  final JobSession session;

  @override
  Widget build(BuildContext context) {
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
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: i < done ? 1 : 0.32,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 3),
                        child: JungleArt('leaf', width: 32, height: 26),
                      ),
                    ),
                ],
              ),
            ),
          ),
          RoundButton(
            icon: Icons.volume_up_rounded,
            label: context.tr('jobs.hear_again'),
            onTap: session.announce,
          ),
        ],
      ),
    );
  }
}

class _SpeechRow extends StatelessWidget {
  const _SpeechRow({required this.session});

  final JobSession session;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Row(
            children: [
              Laal(size: 68, cheering: session.busy),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 58),
                  alignment: Alignment.centerLeft,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(22),
                      bottomLeft: Radius.circular(22),
                      bottomRight: Radius.circular(22),
                    ),
                    border: Border.all(color: AppColors.plankDark, width: 2.5),
                  ),
                  child: Text(
                    session.note ?? session.mission(context),
                    style: AppTypography.bodyStrong.copyWith(
                      fontSize: 17,
                      height: 1.2,
                      color: session.busy
                          ? AppColors.primary
                          : AppColors.textPrimary,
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
    return ColoredBox(
      color: const Color(0x99102A1C),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: PaperCard(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Laal(size: 108, cheering: true),
                        const SizedBox(width: 8),
                        JungleArt(
                          job.animal == 'buddy' ? 'ranger_hat' : job.animal,
                          width: 104,
                          height: 104,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('jobs.done_title'),
                      style: AppTypography.h1,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      context.tr('jobs.${session.moduleId}.thanks'),
                      style: AppTypography.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0;
                            i < RewardProgressService.seedsPerJob;
                            i++)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 3),
                            child: JungleArt('seed', width: 30, height: 30),
                          ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            context.tr(
                              'jobs.seeds_earned',
                              namedArgs: {
                                'count': '${RewardProgressService.seedsPerJob}',
                              },
                            ),
                            style: AppTypography.bodyStrong,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (next != null)
                      SizedBox(
                        width: double.infinity,
                        child: PlankButton(
                          big: true,
                          icon: Icons.arrow_forward_rounded,
                          label: context.tr('jobs.next_job'),
                          onTap: () => _moveOn(
                            context,
                            () => context.pushReplacement(next.route),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: PlankButton(
                            label: context.tr('jobs.again'),
                            color: AppColors.plank,
                            edge: AppColors.plankDark,
                            ink: AppColors.textPrimary,
                            onTap: session.playAgain,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PlankButton(
                            label: context.tr('jobs.plant_seeds'),
                            color: AppColors.plank,
                            edge: AppColors.plankDark,
                            ink: AppColors.textPrimary,
                            onTap: () => _moveOn(
                              context,
                              () => context.pushReplacement(AppRoutes.myJungle),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _moveOn(BuildContext context, VoidCallback go) {
    AdService.instance.showInterstitialAfterActivity(() {
      if (context.mounted) go();
    });
  }
}
