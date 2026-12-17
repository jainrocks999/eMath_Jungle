import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_typography.dart';
import '../../shared/jungle/jungle_art.dart';
import '../../shared/jungle/jungle_controls.dart';
import '../../shared/widgets/game_back_button.dart';
import '../jobs/job_catalog.dart';
import '../jobs/stage_bits.dart';

class TrailsScreen extends StatelessWidget {
  const TrailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trails = [
      (JobTrail.learning, context.tr('trails.learning'), JungleScene.garden),
      (JobTrail.countingCreek, context.tr('trails.counting_creek'), JungleScene.river),
      (JobTrail.numberPath, context.tr('trails.number_path'), JungleScene.garden),
      (JobTrail.thinkingHill, context.tr('trails.thinking_hill'), JungleScene.night),
    ];

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const JungleBackdrop(JungleScene.camp),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      GameBackButton(onTap: () => context.pop()),
                      const SizedBox(width: 12),
                      Expanded(child: Text(context.tr('trails.title'), style: AppTypography.h1)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final trail in trails) ...[
                        _TrailSection(
                          title: trail.$2,
                          jobs: jobsOn(trail.$1),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrailSection extends StatelessWidget {
  const _TrailSection({required this.title, required this.jobs});
  final String title;
  final List<JungleJob> jobs;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.h2),
          const SizedBox(height: 10),
          for (final job in jobs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TapSpot(
                label: context.tr('modules.${job.moduleId}.title'),
                onTap: () => context.push(job.route),
                child: Row(
                  children: [
                    JungleArt(job.animal == 'buddy' ? 'buddy' : job.animal, width: 52, height: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('modules.${job.moduleId}.title'), style: AppTypography.bodyStrong),
                          Text(context.tr('modules.${job.moduleId}.subtitle'), style: AppTypography.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFF5B3A1A)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
