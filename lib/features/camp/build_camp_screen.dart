import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_typography.dart';
import '../../shared/jungle/jungle_art.dart';
import '../../shared/jungle/jungle_controls.dart';
import '../../shared/jungle/jungle_stage.dart';
import '../../shared/widgets/game_back_button.dart';
import '../jobs/job_catalog.dart';
import '../jobs/stage_bits.dart';

class BuildCampScreen extends StatelessWidget {
  const BuildCampScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobs = jobsOn(JobTrail.buildCamp);
    // Map the 4 math jobs to scene spots.
    final spots = [
      (const Offset(0.25, 0.35), 'log_bridge', '🪵'),
      (const Offset(0.75, 0.35), 'sloth_tree', '🌳'),
      (const Offset(0.25, 0.72), 'seed_rows', '🌱'),
      (const Offset(0.75, 0.72), 'fair_picnic', '🍌'),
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
                      Expanded(child: Text(context.tr('build_camp.title'), style: AppTypography.h1)),
                    ],
                  ),
                ),
                Expanded(
                  child: JungleStage(
                    builder: (context, size) {
                      return Stack(
                        children: [
                          StageItem(
                            center: Offset(size.width / 2, 40),
                            width: size.width - 40,
                            height: 50,
                            child: Center(
                              child: PaperCard(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                child: Text(context.tr('build_camp.subtitle'), style: AppTypography.bodyStrong, textAlign: TextAlign.center),
                              ),
                            ),
                          ),
                          for (var i = 0; i < jobs.length && i < spots.length; i++)
                            StageItem(
                              center: Offset(size.width * spots[i].$1.dx, size.height * spots[i].$1.dy),
                              width: 150,
                              height: 170,
                              child: TapSpot(
                                label: context.tr('modules.${jobs[i].moduleId}.title'),
                                onTap: () => context.push(jobs[i].route),
                                child: PaperCard(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      JungleArt(jobs[i].animal, width: 64, height: 64),
                                      const SizedBox(height: 6),
                                      Text(
                                        context.tr('modules.${jobs[i].moduleId}.title'),
                                        style: AppTypography.bodyStrong.copyWith(fontSize: 15),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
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
