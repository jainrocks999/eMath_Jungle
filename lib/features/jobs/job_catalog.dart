import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/router/app_routes.dart';
import '../../core/services/reward_progress_service.dart';
import 'ant_parade/ant_parade_screen.dart';
import 'drum_circle/drum_circle_screen.dart';
import 'elephant_trail/elephant_trail_screen.dart';
import 'fair_picnic/fair_picnic_screen.dart';
import 'firefly_lantern/firefly_lantern_screen.dart';
import 'lily_pads/lily_pads_screen.dart';
import 'log_bridge/log_bridge_screen.dart';
import 'night_safari/night_safari_screen.dart';
import 'seed_rows/seed_rows_screen.dart';
import 'sloth_tree/sloth_tree_screen.dart';
import 'toucan_basket/toucan_basket_screen.dart';
import 'count_in_order/count_in_order_screen.dart';
import 'weaver_nests/weaver_nests_screen.dart';

/// Where a job is found on the map.
enum JobTrail { learning, countingCreek, numberPath, thinkingHill, buildCamp }

/// One hands-on maths job and the animal who needs help with it.
class JungleJob {
  const JungleJob({
    required this.moduleId,
    required this.route,
    required this.animal,
    required this.emoji,
    required this.color,
    required this.trail,
    required this.screen,
  });

  /// Skill id used for progress, reports and the `jobs.*` texts.
  final String moduleId;
  final String route;

  /// Drawing of the animal, also its page in the field journal.
  final String animal;

  /// Shown in the Parent Zone lists.
  final String emoji;
  final Color color;
  final JobTrail trail;
  final Widget Function() screen;
}

const List<JungleJob> jungleJobs = [
  JungleJob(
    moduleId: RewardModuleIds.countInOrder,
    route: AppRoutes.countInOrder,
    animal: 'buddy',
    emoji: '🔢',
    color: AppColors.info,
    trail: JobTrail.learning,
    screen: CountInOrderScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.learnNumbers,
    route: AppRoutes.lantern,
    animal: 'firefly',
    emoji: '🏮',
    color: AppColors.dusk,
    trail: JobTrail.countingCreek,
    screen: FireflyLanternScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.countObjects,
    route: AppRoutes.basket,
    animal: 'toucan',
    emoji: '🧺',
    color: AppColors.clay,
    trail: JobTrail.countingCreek,
    screen: ToucanBasketScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.matchNumbers,
    route: AppRoutes.nests,
    animal: 'bird',
    emoji: '🪺',
    color: AppColors.premiumGold,
    trail: JobTrail.countingCreek,
    screen: WeaverNestsScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.traceNumbers,
    route: AppRoutes.elephantTrail,
    animal: 'buddy',
    emoji: '🐘',
    color: AppColors.info,
    trail: JobTrail.numberPath,
    screen: ElephantTrailScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.findNumber,
    route: AppRoutes.lilyPads,
    animal: 'frog',
    emoji: '🐸',
    color: AppColors.leafBright,
    trail: JobTrail.numberPath,
    screen: LilyPadsScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.sequencing,
    route: AppRoutes.antParade,
    animal: 'ant',
    emoji: '🐜',
    color: AppColors.clay,
    trail: JobTrail.numberPath,
    screen: AntParadeScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.patterns,
    route: AppRoutes.drumCircle,
    animal: 'gorilla',
    emoji: '🥁',
    color: AppColors.dusk,
    trail: JobTrail.thinkingHill,
    screen: DrumCircleScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.miniQuiz,
    route: AppRoutes.nightSafari,
    animal: 'owl',
    emoji: '🔦',
    color: AppColors.night,
    trail: JobTrail.thinkingHill,
    screen: NightSafariScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.addition,
    route: AppRoutes.logBridge,
    animal: 'tiger',
    emoji: '🪵',
    color: AppColors.warning,
    trail: JobTrail.buildCamp,
    screen: LogBridgeScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.subtraction,
    route: AppRoutes.slothTree,
    animal: 'sloth',
    emoji: '🦥',
    color: AppColors.plankDark,
    trail: JobTrail.buildCamp,
    screen: SlothTreeScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.multiplication,
    route: AppRoutes.seedRows,
    animal: 'butterfly',
    emoji: '🌱',
    color: AppColors.leafBright,
    trail: JobTrail.buildCamp,
    screen: SeedRowsScreen.new,
  ),
  JungleJob(
    moduleId: RewardModuleIds.division,
    route: AppRoutes.fairPicnic,
    animal: 'monkey',
    emoji: '🍌',
    color: AppColors.accent,
    trail: JobTrail.buildCamp,
    screen: FairPicnicScreen.new,
  ),
];

JungleJob jobFor(String moduleId) =>
    jungleJobs.firstWhere((job) => job.moduleId == moduleId);

List<JungleJob> jobsOn(JobTrail trail) =>
    [for (final job in jungleJobs) if (job.trail == trail) job];
