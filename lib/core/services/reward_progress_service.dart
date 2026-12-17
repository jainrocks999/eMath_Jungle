import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// What the child has earned so far. Every finished job pays out seeds, which
/// are spent on plants and animals in My Jungle.
class RewardProgressSnapshot {
  const RewardProgressSnapshot({
    required this.seedsEarned,
    required this.completionCounts,
    required this.todayCompletions,
    required this.streakDays,
  });

  static const empty = RewardProgressSnapshot(
    seedsEarned: 0,
    completionCounts: {},
    todayCompletions: 0,
    streakDays: 0,
  );

  /// All seeds ever earned, including those already planted.
  final int seedsEarned;
  final Map<String, int> completionCounts;
  final int todayCompletions;
  final int streakDays;

  int completionCountFor(String moduleId) => completionCounts[moduleId] ?? 0;
}

/// Ids of the maths skills, as stored on the device and shown in reports.
abstract final class RewardModuleIds {
  static const addition = 'addition';
  static const subtraction = 'subtraction';
  static const multiplication = 'multiplication';
  static const division = 'division';
  static const sequencing = 'sequencing';
  static const patterns = 'patterns';
  static const learnNumbers = 'learn_numbers';
  static const traceNumbers = 'trace_numbers';
  static const countObjects = 'count_objects';
  static const findNumber = 'find_correct_number';
  static const matchNumbers = 'match_numbers';
  static const miniQuiz = 'mini_quiz';
  static const countInOrder = 'count_in_order';
}

class RewardProgressService {
  RewardProgressService._();

  static final RewardProgressService instance = RewardProgressService._();

  /// Seeds for finishing any job once.
  static const int seedsPerJob = 4;

  // Key names are kept from earlier versions so progress survives an update.
  static const _seedsKey = 'reward_progress_total_stars';
  static const _completionCountsKey = 'reward_progress_completion_counts';
  static const _todayCompletionsKey = 'reward_progress_today_completions';
  static const _lastCompletionDateKey = 'reward_progress_last_completion_date';
  static const _streakDaysKey = 'reward_progress_streak_days';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<RewardProgressSnapshot> loadSnapshot() async {
    final prefs = await _prefs;
    final now = DateTime.now();
    final lastDay = prefs.getString(_lastCompletionDateKey);
    final playedToday = lastDay == dateKey(now);
    final playedYesterday = lastDay == dateKey(_dayBefore(now));

    return RewardProgressSnapshot(
      seedsEarned: prefs.getInt(_seedsKey) ?? 0,
      completionCounts: _decodeCounts(prefs.getString(_completionCountsKey)),
      todayCompletions:
          playedToday ? (prefs.getInt(_todayCompletionsKey) ?? 0) : 0,
      // A streak lives on until a whole day has been missed.
      streakDays: playedToday || playedYesterday
          ? (prefs.getInt(_streakDaysKey) ?? 0)
          : 0,
    );
  }

  /// Saves one finished job and pays out its seeds.
  Future<void> recordModuleCompletion(String moduleId) async {
    final before = await loadSnapshot();
    final prefs = await _prefs;
    final counts = Map<String, int>.of(before.completionCounts);
    counts[moduleId] = (counts[moduleId] ?? 0) + 1;

    await prefs.setString(_completionCountsKey, jsonEncode(counts));
    await prefs.setInt(_seedsKey, before.seedsEarned + seedsPerJob);
    await prefs.setInt(_todayCompletionsKey, before.todayCompletions + 1);
    if (before.todayCompletions == 0 || before.streakDays == 0) {
      await prefs.setInt(_streakDaysKey, before.streakDays + 1);
    }
    await prefs.setString(_lastCompletionDateKey, dateKey(DateTime.now()));
  }

  Future<void> awardBonusSeeds(int seeds) async {
    if (seeds <= 0) return;
    final prefs = await _prefs;
    await prefs.setInt(_seedsKey, (prefs.getInt(_seedsKey) ?? 0) + seeds);
  }

  static DateTime _dayBefore(DateTime day) =>
      DateTime(day.year, day.month, day.day - 1);

  static Map<String, int> _decodeCounts(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final entry in decoded.entries)
          if (entry.value is int) '${entry.key}': entry.value as int,
      };
    } on FormatException {
      return {};
    }
  }

  /// A calendar day as `2026-03-09`.
  static String dateKey(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}
