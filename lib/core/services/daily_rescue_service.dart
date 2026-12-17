import 'package:shared_preferences/shared_preferences.dart';

import 'parent_controls_service.dart';
import 'reward_progress_service.dart';

/// Today's "someone needs help" job, shown at camp.
class DailyRescue {
  const DailyRescue({
    required this.moduleId,
    required this.done,
    required this.bonusPaidNow,
  });

  final String moduleId;
  final bool done;

  /// True only on the load that paid the bonus, so it is celebrated once.
  final bool bonusPaidNow;
}

/// Picks one job a day and pays a small bonus the first time it is finished.
class DailyRescueService {
  DailyRescueService._();

  static final DailyRescueService instance = DailyRescueService._();

  static const int bonusSeeds = 3;

  static const _dayKey = 'daily_rescue_day';
  static const _moduleKey = 'daily_rescue_module';
  static const _baselineKey = 'daily_rescue_baseline';
  static const _paidKey = 'daily_rescue_paid';

  Future<DailyRescue> load(RewardProgressSnapshot progress) async {
    final prefs = await SharedPreferences.getInstance();
    final today = RewardProgressService.dateKey(DateTime.now());

    var moduleId = prefs.getString(_moduleKey);
    final switchedOff = moduleId != null &&
        !ParentControlsService.instance.isModuleEnabled(moduleId);
    if (prefs.getString(_dayKey) != today || moduleId == null || switchedOff) {
      moduleId = pickFor(DateTime.now());
      await prefs.setString(_dayKey, today);
      await prefs.setString(_moduleKey, moduleId);
      await prefs.setInt(_baselineKey, progress.completionCountFor(moduleId));
      await prefs.setBool(_paidKey, false);
    }

    final baseline = prefs.getInt(_baselineKey) ?? 0;
    final done = progress.completionCountFor(moduleId) > baseline;
    final alreadyPaid = prefs.getBool(_paidKey) ?? false;
    if (done && !alreadyPaid) {
      await prefs.setBool(_paidKey, true);
      await RewardProgressService.instance.awardBonusSeeds(bonusSeeds);
    }
    return DailyRescue(
      moduleId: moduleId,
      done: done,
      bonusPaidNow: done && !alreadyPaid,
    );
  }

  /// Walks through the jobs that are switched on, one per day.
  static String pickFor(DateTime day) {
    final controls = ParentControlsService.instance;
    final all = ParentControlsService.moduleRoutes.keys.toList();
    final open = all.where(controls.isModuleEnabled).toList();
    final choices = open.isEmpty ? all : open;
    final dayNumber = DateTime.utc(day.year, day.month, day.day)
        .difference(DateTime.utc(2026))
        .inDays;
    return choices[dayNumber % choices.length];
  }
}
