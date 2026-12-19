import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/services/performance_service.dart';
import '../../core/services/reward_progress_service.dart';
import '../../shared/jungle/jungle_sound.dart';
import 'job_level.dart';

/// Identifies the kind of text in the shared speech bubble.
enum JobNoteKind { mission, hint, praise }

/// Runs the rounds of a job: says the mission, counts tries for the parent
/// report, praises, and moves on.
///
/// A screen only describes its own round ([setUpRound], [mission]) and calls
/// [miss] or [solve].
mixin JobSession<T extends StatefulWidget> on State<T> {
  final math.Random random = math.Random();
  final RangerVoice voice = RangerVoice();
  final List<Timer> _timers = [];
  late final RoundAttemptTracker tracker = RoundAttemptTracker(moduleId);

  /// One of [RewardModuleIds].
  String get moduleId;
  int get rounds => 5;
  JobLevel get level => JobLevel.current;

  int round = 0;

  /// True while an answer is being celebrated; taps are ignored.
  bool busy = false;
  bool finished = false;

  /// Goes up with every wrong try, to shake the stage.
  int wobbles = 0;

  /// Short line shown instead of the mission, e.g. a hint or praise.
  String? note;
  JobNoteKind noteKind = JobNoteKind.mission;

  bool get open => !busy && !finished;

  /// Creates the content for [round].
  void setUpRound();

  /// What the child is asked to do, as shown on screen.
  String mission(BuildContext context);

  /// The mission as spoken. Differs only when the screen must not give the
  /// answer away.
  String spokenMission(BuildContext context) => mission(context);

  /// A text of this job, from `jobs.<moduleId>.<key>`.
  String jobText(String key, [Map<String, String> args = const {}]) =>
      context.tr('jobs.$moduleId.$key', namedArgs: args);

  @override
  void initState() {
    super.initState();
    setUpRound();
    tracker.start();
    after(const Duration(milliseconds: 500), announce);
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    unawaited(voice.hush());
    super.dispose();
  }

  /// Runs [action] later, unless the screen has gone by then.
  void after(Duration delay, VoidCallback action) {
    _timers.removeWhere((timer) => !timer.isActive);
    _timers.add(Timer(delay, () {
      if (mounted) action();
    }));
  }

  void say(String text) => unawaited(voice.say(context, text));

  void announce() => say(spokenMission(context));

  /// A wrong try: shake, soft sound, and a [hint] that says what to look at.
  void miss(String hint) {
    tracker.miss();
    HapticFeedback.lightImpact();
    JungleSound.tryAgain.play();
    setState(() {
      wobbles++;
      note = hint;
      noteKind = JobNoteKind.hint;
    });
    say(hint);
  }

  /// Praises with [praise], then goes to the next round or finishes the job.
  ///
  /// [item] is what the parent report calls this round, e.g. `3 + 4`. Leave it
  /// null when the screen already reported its items one by one.
  void solve({
    required String praise,
    String? item,
    Duration hold = const Duration(milliseconds: 2200),
  }) {
    if (!open) return;
    if (item != null) tracker.finish(item);
    HapticFeedback.mediumImpact();
    JungleSound.right.play();
    setState(() {
      busy = true;
      note = praise;
      noteKind = JobNoteKind.praise;
    });
    after(const Duration(milliseconds: 350), () => say(praise));
    after(hold, _advance);
  }

  void _advance() {
    if (round + 1 >= rounds) {
      unawaited(
        RewardProgressService.instance.recordModuleCompletion(moduleId),
      );
      JungleSound.fanfare.play();
      setState(() {
        busy = false;
        finished = true;
      });
      return;
    }
    setState(() {
      round++;
      busy = false;
      note = null;
      noteKind = JobNoteKind.mission;
      setUpRound();
    });
    tracker.start();
    announce();
  }

  void playAgain() {
    setState(() {
      round = 0;
      busy = false;
      finished = false;
      note = null;
      noteKind = JobNoteKind.mission;
      wobbles = 0;
      setUpRound();
    });
    tracker.start();
    announce();
  }
}
