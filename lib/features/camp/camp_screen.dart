import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_typography.dart';
import '../../core/router/app_routes.dart';
import '../../core/services/child_profile_service.dart';
import '../../core/services/daily_rescue_service.dart';
import '../../core/services/jungle_garden_service.dart';
import '../../core/services/reward_progress_service.dart';
import '../../shared/jungle/jungle_art.dart';
import '../../shared/jungle/jungle_sound.dart';
import '../../shared/widgets/parental_gate.dart';
import '../jobs/job_catalog.dart';

/// Home: today's rescue first, then the trails, then the camp corners.
class CampScreen extends StatefulWidget {
  const CampScreen({super.key});

  @override
  State<CampScreen> createState() => _CampScreenState();
}

class _CampScreenState extends State<CampScreen> {
  final RangerVoice _voice = RangerVoice();
  String _name = '';
  String _avatar = '';
  RewardProgressSnapshot _progress = RewardProgressSnapshot.empty;
  int _seedsLeft = 0;
  DailyRescue? _daily;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    unawaited(_voice.hush());
    super.dispose();
  }

  Future<void> _load() async {
    final profile = await ChildProfileService.instance.loadSnapshot();
    // The daily rescue may pay its bonus, so read seeds after it.
    final before = await RewardProgressService.instance.loadSnapshot();
    final daily = await DailyRescueService.instance.load(before);
    final progress = daily.bonusPaidNow
        ? await RewardProgressService.instance.loadSnapshot()
        : before;
    final planted = await JungleGardenService.instance.loadPlanted();
    if (!mounted) return;
    setState(() {
      _name = profile.activeProfile?.name ?? '';
      _avatar = profile.activeProfile?.avatarPath ?? '';
      _progress = progress;
      _seedsLeft =
          progress.seedsEarned - JungleGardenService.seedsSpent(planted);
      _daily = daily;
      _loading = false;
    });
  }

  /// Settings live inside the Parent Zone, so one gate guards both.
  Future<void> _openParentZone() async {
    final ok = await showParentalGate(context);
    if (!ok || !mounted) return;
    _go(AppRoutes.parentDashboard);
  }

  void _openDaily() {
    final daily = _daily;
    if (daily == null) return;
    _go(jobFor(daily.moduleId).route);
  }

  void _go(String route) {
    unawaited(_voice.hush());
    context.push(route).then((_) {
      if (mounted) _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final daily = _daily;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const JungleBackdrop(JungleScene.camp),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else
            CampHomeView(
              name: _name,
              avatar: _avatar,
              seeds: _seedsLeft,
              streakDays: _progress.streakDays,
              rescueJob: daily == null ? null : jobFor(daily.moduleId),
              rescueDone: daily?.done ?? false,
              onParents: _openParentZone,
              onSettings: () => _go(AppRoutes.settings),
              onRescue: _openDaily,
              onListen: (text) => unawaited(_voice.say(context, text)),
              onTrails: () => _go(AppRoutes.trails),
              onBuildCamp: () => _go(AppRoutes.buildCamp),
              onMyJungle: () => _go(AppRoutes.myJungle),
              onJournal: () => _go(AppRoutes.journal),
            ),
        ],
      ),
    );
  }
}

/// The home layout itself, with no loading or navigation of its own.
class CampHomeView extends StatelessWidget {
  const CampHomeView({
    super.key,
    required this.name,
    this.avatar = '',
    required this.seeds,
    required this.streakDays,
    required this.rescueJob,
    required this.rescueDone,
    required this.onParents,
    required this.onSettings,
    required this.onRescue,
    required this.onListen,
    required this.onTrails,
    required this.onBuildCamp,
    required this.onMyJungle,
    required this.onJournal,
  });

  final String name;

  /// The active child's avatar, an emoji.
  final String avatar;
  final int seeds;
  final int streakDays;
  final JungleJob? rescueJob;
  final bool rescueDone;
  final VoidCallback onParents;
  final VoidCallback onSettings;
  final VoidCallback onRescue;
  final ValueChanged<String> onListen;
  final VoidCallback onTrails;
  final VoidCallback onBuildCamp;
  final VoidCallback onMyJungle;
  final VoidCallback onJournal;

  static const double maxContentWidth = 560;
  static const double sideMargin = 16;
  static const double gap = 10;

  @override
  Widget build(BuildContext context) {
    final job = rescueJob;
    return SafeArea(
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(sideMargin, 2, sideMargin, 2),
              child: Column(
                spacing: 3,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(
                    name: name,
                    avatar: avatar,
                    seeds: seeds,
                    onParents: onParents,
                    onSettings: onSettings,
                  ),
                  const SizedBox(height: 4),
                  _Wordmark(name: name, done: rescueDone),
                  const SizedBox(height: 15),
                  if (job != null) ...[
                    _RescueCard(
                      job: job,
                      done: rescueDone,
                      onPrimary: onRescue,
                      onListen: onListen,
                    ),
                    const SizedBox(height: gap),
                  ],
                  _StreakStrip(streak: streakDays),
                  const SizedBox(height: gap),
                  _TrailsCard(highlight: rescueDone, onTap: onTrails),
                  const SizedBox(height: gap),
                  _BottomCards(
                    onBuildCamp: onBuildCamp,
                    onMyJungle: onMyJungle,
                    onJournal: onJournal,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tokens
// ---------------------------------------------------------------------------

class _T {
  static const cream = Color(0xFFFFF8E7);
  static const cardBorder = Color(0xFFB98B45);
  static const textMain = Color(0xFF33241A);
  static const textSoft = Color(0xFF6B4E2A);
  static const green = Color(0xFF287D45);
  static const greenDark = Color(0xFF17512C);
  static const red = Color(0xFFD23B2C);
  static const nightSky = Color(0xFF1F3358);
  static const trailsBg = Color(0xFFFBDD93);
  static const trailPath = Color(0xFFE6B85C);
  static const campBg = Color(0xFFFFE9B8);
  static const jungleBg = Color(0xFFDDF2CB);
  static const journalBg = Color(0xFFD5ECF7);
  static const speakerBg = Color(0xFFFFD98A);
  static const leafOn = Color(0xFF3F9A52);
  static const leafOff = Color(0xFFE2D4B4);

  static const double cardBorderWidth = 2;
  static const double cardRadius = 26;
  static const double pillBorderWidth = 2;

  static BoxDecoration card(Color fill, {Color border = cardBorder}) =>
      BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(cardRadius),
        border: Border.all(color: border, width: cardBorderWidth),
      );

  static BoxDecoration pill(Color fill) => BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cardBorder, width: pillBorderWidth),
      );
}

/// Moves its child down about 3 px while pressed (not when reduce motion is on).
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.child,
    required this.onTap,
    required this.label,
  });

  final Widget child;
  final VoidCallback onTap;
  final String label;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapCancel: () => _set(false),
        onTapUp: (_) => _set(false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: still ? Duration.zero : const Duration(milliseconds: 70),
          transform: Matrix4.translationValues(0, _down && !still ? 3 : 0, 0),
          child: widget.child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar
// ---------------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.name,
    required this.avatar,
    required this.seeds,
    required this.onParents,
    required this.onSettings,
  });
  final String name;
  final String avatar;
  final int seeds;
  final VoidCallback onParents;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Profile and seeds share the left side; the name gives way first.
        Expanded(
          child: Row(
            children: [
              Flexible(child: _ProfileChip(name: name, avatar: avatar)),
              const SizedBox(width: 8),
              Semantics(
                label: '${context.tr('camp.seeds_left')}: $seeds',
                excludeSemantics: true,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: _T.pill(_T.cream),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const JungleArt('seed', width: 26, height: 26),
                      const SizedBox(width: 6),
                      Text(
                        '$seeds',
                        style: AppTypography.bodyStrong.copyWith(
                          color: _T.textMain,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _Pressable(
          onTap: onParents,
          label: context.tr('home_parents'),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: _T.pill(_T.cream.withValues(alpha: 0.85)),
            child: const Icon(Icons.supervisor_account,
                size: 30, color: _T.textSoft),
          ),
        ),
        const SizedBox(width: 8),
        _Pressable(
          onTap: onSettings,
          label: context.tr('camp.settings'),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: _T.pill(_T.cream.withValues(alpha: 0.85)),
            child: const Icon(Icons.settings, size: 30, color: _T.textSoft),
          ),
        ),
      ],
    );
  }
}

/// The active child's avatar and name. Shown only, not a button.
class _ProfileChip extends StatelessWidget {
  const _ProfileChip({required this.name, required this.avatar});
  final String name;
  final String avatar;

  @override
  Widget build(BuildContext context) {
    final shownName = name.trim();
    final shownAvatar = avatar.trim().isEmpty ? '🙂' : avatar.trim();
    return LayoutBuilder(builder: (context, constraints) {
      // On a narrow bar only the avatar is shown.
      final showName = constraints.maxWidth >= 100;
      return Semantics(
        label: shownName,
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: EdgeInsets.fromLTRB(4, 4, showName ? 12 : 4, 4),
          decoration: _T.pill(_T.cream),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 36,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: _T.speakerBg,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: MediaQuery.withNoTextScaling(
                      child: Text(
                        shownAvatar,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                ),
              ),
              if (shownName.isNotEmpty && showName) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    shownName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyStrong.copyWith(
                      color: _T.textMain,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Wordmark
// ---------------------------------------------------------------------------

/// The character is the "e" of eMath; the words stay English in every language.
class _Wordmark extends StatefulWidget {
  const _Wordmark({required this.name, required this.done});
  final String name;
  final bool done;

  @override
  State<_Wordmark> createState() => _WordmarkState();
}

class _WordmarkState extends State<_Wordmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  @override
  void didUpdateWidget(covariant _Wordmark oldWidget) {
    super.didUpdateWidget(oldWidget);
    // One short hop when the rescue is finished, never a loop.
    if (!oldWidget.done &&
        widget.done &&
        !MediaQuery.disableAnimationsOf(context)) {
      _bounce.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.name.trim();
    final greeting = name.isEmpty
        ? context.tr('camp.greeting')
        : context.tr('home_greeting', namedArgs: {'name': name});

    return LayoutBuilder(builder: (context, constraints) {
      // About 150 (144) on a normal phone, smaller on very narrow ones.
      final size = (constraints.maxWidth * 0.42).clamp(110.0, 144.0);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: AnimatedBuilder(
              animation: _bounce,
              builder: (context, child) {
                final t = _bounce.value;
                final hop = -14 * 4 * t * (1 - t);
                return Transform.translate(
                    offset: Offset(0, hop), child: child);
              },
              // Both poses share the same 240 x 240 frame, so nothing shifts.
              child: JungleArt(
                'buddy',
                width: size,
                height: size,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: 'eMath Jungle',
                  header: true,
                  excludeSemantics: true,
                  child: Transform.translate(
                    // Pull the letters in so the character reads as the "e".
                    offset: const Offset(-12, 0),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _OutlinedWord('Math', size: 58, color: _T.red),
                          _OutlinedWord(
                            'Jungle',
                            size: 42,
                            color: _T.greenDark,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _SpeechBubble(text: greeting),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _OutlinedWord extends StatelessWidget {
  const _OutlinedWord(this.text, {required this.size, required this.color});
  final String text;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    TextStyle style() => TextStyle(
          fontFamily: AppTypography.fontFamily,
          fontSize: size,
          fontWeight: FontWeight.w800,
          height: 0.95,
        );
    // A logo: it keeps its size when the system text size changes.
    return MediaQuery.withNoTextScaling(
      child: Stack(
        children: [
          Text(
            text,
            style: style().copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 7 // half of it shows outside: about 3.5
                ..strokeJoin = StrokeJoin.round
                ..color = _T.cream,
            ),
          ),
          Text(text, style: style().copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Cream bubble whose tail points left, at the character.
class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Transform.translate(
            offset: const Offset(-15, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _T.cream,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.zero,
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border.all(color: _T.cardBorder, width: 2),
              ),
              child: Text(
                text,
                style: AppTypography.bodyStrong.copyWith(
                  color: _T.textMain,
                  fontSize: 17,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Rescue card
// ---------------------------------------------------------------------------

class _RescueCard extends StatelessWidget {
  const _RescueCard({
    required this.job,
    required this.done,
    required this.onPrimary,
    required this.onListen,
  });
  final JungleJob job;
  final bool done;
  final VoidCallback onPrimary;
  final ValueChanged<String> onListen;

  /// The buddy's name is not final, so its jobs use a nameless title.
  bool get _isBuddy => job.animal == 'buddy';

  String _title(BuildContext context) {
    if (_isBuddy) {
      return context
          .tr(done ? 'rescue_title_done_buddy' : 'rescue_title_buddy');
    }
    final animal = context.tr('jobs.animals.${job.animal}');
    return context.tr(
      done ? 'rescue_title_done' : 'rescue_title',
      namedArgs: {'animal': animal},
    );
  }

  String _subtitle(BuildContext context) {
    if (done) return context.tr('rescue_sub_done');
    // Some buddy activity titles carry its name, so use the plain subtitle.
    if (_isBuddy) return context.tr('modules.${job.moduleId}.subtitle');
    final ownKey = 'rescue_sub_${job.animal}';
    if (ownKey.tr() != ownKey) return context.tr(ownKey);
    return context.tr('modules.${job.moduleId}.title');
  }

  @override
  Widget build(BuildContext context) {
    final title = _title(context);
    final subtitle = _subtitle(context);
    final cta = context.tr(done ? 'rescue_cta_done' : 'rescue_cta');

    return Container(
      decoration: _T.card(_T.cream),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 340 / 112,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const _NightScene(),
                _SceneAnimals(animal: job.animal),
                if (done)
                  Positioned(
                    top: 8,
                    left: 8,
                    right: 60,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: _DoneBadge(text: context.tr('rescue_badge_done')),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 15, 12, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              color: _T.textMain,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              color: _T.textSoft,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _Pressable(
                      label: context.tr('rescue_listen'),
                      onTap: () => onListen('$title. $subtitle'),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _T.speakerBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: _T.cardBorder, width: 2),
                        ),
                        child: const Icon(
                          Icons.volume_up_rounded,
                          color: _T.textMain,
                          size: 26,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _RescueButton(text: cta, done: done, onTap: onPrimary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RescueButton extends StatelessWidget {
  const _RescueButton({
    required this.text,
    required this.done,
    required this.onTap,
  });
  final String text;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = done ? _T.greenDark : Colors.white;
    return Padding(
      // Room for the pending button's 8 px bottom edge.
      padding: EdgeInsets.only(bottom: done ? 0 : 8),
      child: _Pressable(
        label: text,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: done ? _T.cream : _T.green,
            borderRadius: BorderRadius.circular(22),
            border: done ? Border.all(color: _T.green, width: 2) : null,
            boxShadow: done
                ? null
                : const [BoxShadow(color: _T.greenDark, offset: Offset(0, 8))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.play_arrow_rounded, color: ink, size: 32),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    color: ink,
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

class _DoneBadge extends StatelessWidget {
  const _DoneBadge({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      decoration: BoxDecoration(
        color: _T.green,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _T.cream, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: AppTypography.caption.copyWith(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NightScene extends StatelessWidget {
  const _NightScene();

  static const _svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 112">
  <rect width="340" height="112" fill="#1F3358"/>
  <circle cx="312" cy="22" r="12" fill="#FFF2B8"/>
  <ellipse cx="30" cy="112" rx="58" ry="24" fill="#16482F"/>
  <ellipse cx="140" cy="116" rx="74" ry="22" fill="#16482F"/>
  <ellipse cx="262" cy="114" rx="96" ry="26" fill="#16482F"/>
</svg>''';

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _T.nightSky,
      child: SvgPicture.string(
        _svg,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Five copies of today's animal. Always five: decoration, not the answer.
class _SceneAnimals extends StatelessWidget {
  const _SceneAnimals({required this.animal});
  final String animal;

  static const _centres = [
    Offset(42, 52),
    Offset(106, 36),
    Offset(168, 60),
    Offset(230, 36),
    Offset(288, 66),
  ];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(builder: (context, c) {
        final scale = c.maxWidth / 340;
        final size = 58 * scale;
        return Stack(
          children: [
            for (final p in _centres)
              Positioned(
                left: p.dx * scale - size / 2,
                top: p.dy * scale - size / 2,
                width: size,
                height: size,
                child: JungleArt(animal, width: size, height: size),
              ),
          ],
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Streak strip
// ---------------------------------------------------------------------------

/// Leaves lit this week: 0 for no streak, else 1-7, starting over after 7.
int streakLeavesFor(int streak) => streak <= 0 ? 0 : ((streak - 1) % 7) + 1;

class _StreakStrip extends StatelessWidget {
  const _StreakStrip({required this.streak});
  final int streak;

  @override
  Widget build(BuildContext context) {
    final text = streak <= 0
        ? context.tr('streak_zero')
        : context.tr('streak_text', namedArgs: {'n': '$streak'});
    final lit = streakLeavesFor(streak);

    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: _T.pill(_T.cream),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  color: _T.textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ),
            const SizedBox(width: 8),
            for (var i = 0; i < 7; i++)
              Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 3),
                child: CustomPaint(
                  size: const Size(18, 20),
                  painter: _LeafPainter(on: i < lit),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LeafPainter extends CustomPainter {
  const _LeafPainter({required this.on});
  final bool on;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 22, size.height / 24);
    final leaf = Path()
      ..moveTo(11, 1)
      ..cubicTo(20, 4, 21, 15, 11, 23)
      ..cubicTo(1, 15, 2, 4, 11, 1)
      ..close();
    canvas.drawPath(leaf, Paint()..color = on ? _T.leafOn : _T.leafOff);
    canvas.drawLine(
      const Offset(11, 5),
      const Offset(11, 20),
      Paint()
        ..color = on
            ? _T.greenDark.withValues(alpha: 0.5)
            : _T.cardBorder.withValues(alpha: 0.35)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LeafPainter oldDelegate) =>
      oldDelegate.on != on;
}

// ---------------------------------------------------------------------------
// Trails card
// ---------------------------------------------------------------------------

/// Which numbered stones the trail shows. The app stores no trail progress
/// yet, so this is the fallback the home spec asks for: 1 to 4, 1 current.
class TrailStones {
  const TrailStones({required this.first, required this.currentIndex});
  static const fallback = TrailStones(first: 1, currentIndex: 0);

  final int first;
  final int currentIndex;
}

class _TrailsCard extends StatelessWidget {
  const _TrailsCard({required this.highlight, required this.onTap});

  /// Green border once today's rescue is done, to suggest the next step.
  final bool highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = context.tr('home_trails');
    return _Pressable(
      label: label,
      onTap: onTap,
      child: Container(
        decoration: _T.card(
          _T.trailsBg,
          border: highlight ? _T.green : _T.cardBorder,
        ),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: 340 / 92,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(
                painter: _TrailPainter(stones: TrailStones.fallback),
              ),
              Positioned(
                left: 20,
                top: 12,
                right: 0,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: FractionallySizedBox(
                    widthFactor: 0.4,
                    alignment: Alignment.topLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: _T.textMain,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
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

class _TrailPainter extends CustomPainter {
  const _TrailPainter({required this.stones});
  final TrailStones stones;

  static const _centres = [
    Offset(150, 60),
    Offset(198, 34),
    Offset(246, 58),
    Offset(294, 32),
  ];

  static const _smoothSegments = [
    (Offset(185, 34), Offset(198, 34)),
    (Offset(232, 58), Offset(246, 58)),
    (Offset(280, 32), Offset(294, 32)),
    (Offset(328, 40), Offset(350, 46)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 340, size.height / 92);

    // M104 74 C126 76 136 66 150 60 S185 34 198 34 S232 58 246 58
    // S280 32 294 32 S328 40 350 46
    final path = Path()
      ..moveTo(104, 74)
      ..cubicTo(126, 76, 136, 66, 150, 60);
    var current = const Offset(150, 60);
    var lastCtrl = const Offset(136, 66);
    for (final (ctrl2, end) in _smoothSegments) {
      // An SVG "S" mirrors the previous control point for its first one.
      final ctrl1 = current * 2 - lastCtrl;
      path.cubicTo(ctrl1.dx, ctrl1.dy, ctrl2.dx, ctrl2.dy, end.dx, end.dy);
      lastCtrl = ctrl2;
      current = end;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _T.trailPath
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < _centres.length; i++) {
      final number = stones.first + i;
      final c = _centres[i];
      final isCurrent = i == stones.currentIndex;
      final isDone = i < stones.currentIndex;
      if (isCurrent) {
        canvas.drawCircle(c, 22, Paint()..color = _T.cream);
      }
      final r = isCurrent ? 18.0 : 17.0;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = isCurrent
              ? _T.red
              : isDone
                  ? _T.green
                  : _T.cream,
      );
      if (!isCurrent && !isDone) {
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = _T.cardBorder
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      final tp = TextPainter(
        text: TextSpan(
          text: '$number',
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            height: 1,
            color: isCurrent || isDone ? Colors.white : _T.textSoft,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2 - 1));
    }
  }

  @override
  bool shouldRepaint(covariant _TrailPainter oldDelegate) =>
      oldDelegate.stones.first != stones.first ||
      oldDelegate.stones.currentIndex != stones.currentIndex;
}

// ---------------------------------------------------------------------------
// Three small cards
// ---------------------------------------------------------------------------

class _BottomCards extends StatelessWidget {
  const _BottomCards({
    required this.onBuildCamp,
    required this.onMyJungle,
    required this.onJournal,
  });
  final VoidCallback onBuildCamp;
  final VoidCallback onMyJungle;
  final VoidCallback onJournal;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _SmallCard(
              label: context.tr('home_camp'),
              art: 'tent',
              fill: _T.campBg,
              onTap: onBuildCamp,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SmallCard(
              label: context.tr('home_jungle'),
              art: 'big_tree',
              fill: _T.jungleBg,
              onTap: onMyJungle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SmallCard(
              label: context.tr('home_journal'),
              art: 'journal',
              fill: _T.journalBg,
              onTap: onJournal,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.label,
    required this.art,
    required this.fill,
    required this.onTap,
  });
  final String label;
  final String art;
  final Color fill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      label: label,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 106),
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
        decoration: _T.card(fill),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            JungleArt(art, width: 52, height: 52),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              softWrap: true,
              style: const TextStyle(
                fontFamily: AppTypography.fontFamily,
                color: _T.textMain,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
