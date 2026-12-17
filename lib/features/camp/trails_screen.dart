import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_typography.dart';
import '../../core/services/jungle_garden_service.dart';
import '../../core/services/performance_service.dart';
import '../../core/services/reward_progress_service.dart';
import '../../shared/jungle/jungle_art.dart';
import '../jobs/job_catalog.dart';

/// Vertical scrolling jungle map opened from the "Let's Play" home card.
class TrailsScreen extends StatefulWidget {
  const TrailsScreen({super.key});

  @override
  State<TrailsScreen> createState() => _TrailsScreenState();
}

class _TrailsScreenState extends State<TrailsScreen> {
  RewardProgressSnapshot _progress = RewardProgressSnapshot.empty;
  int _seedsLeft = 0;
  String? _lastPlayedModuleId;
  String? _newlyCompletedModuleId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? returningFromModuleId}) async {
    final prevCounts = _progress.completionCounts;
    final progress = await RewardProgressService.instance.loadSnapshot();
    final planted = await JungleGardenService.instance.loadPlanted();
    final report = await PerformanceService.instance.loadReport();
    if (!mounted) return;

    const mapIds = {
      RewardModuleIds.countInOrder,
      RewardModuleIds.learnNumbers,
      RewardModuleIds.countObjects,
      RewardModuleIds.matchNumbers,
      RewardModuleIds.traceNumbers,
      RewardModuleIds.findNumber,
      RewardModuleIds.sequencing,
      RewardModuleIds.patterns,
      RewardModuleIds.miniQuiz,
    };

    String? lastPlayed;
    for (final round in report.rounds) {
      if (mapIds.contains(round.moduleId)) {
        lastPlayed = round.moduleId;
        break;
      }
    }

    String? newlyCompleted;
    if (returningFromModuleId != null &&
        (prevCounts[returningFromModuleId] ?? 0) == 0 &&
        progress.completionCountFor(returningFromModuleId) > 0) {
      newlyCompleted = returningFromModuleId;
    }

    setState(() {
      _progress = progress;
      _seedsLeft =
          progress.seedsEarned - JungleGardenService.seedsSpent(planted);
      _lastPlayedModuleId = lastPlayed ?? returningFromModuleId;
      _newlyCompletedModuleId = newlyCompleted;
      _loading = false;
    });
  }

  void _openJob(JungleJob job) {
    context.push(job.route).then((_) {
      if (mounted) _load(returningFromModuleId: job.moduleId);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: _MapTokens.headerBg,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: _MapTokens.deepNight,
      body: TrailsMapView(
        seedsLeft: _seedsLeft,
        completionCounts: _progress.completionCounts,
        lastPlayedModuleId: _lastPlayedModuleId,
        newlyCompletedModuleId: _newlyCompletedModuleId,
        onBack: () => context.pop(),
        onOpenJob: _openJob,
      ),
    );
  }
}

/// Design tokens and base-map constants from `doc/LETS_PLAY_MAP.md`.
abstract final class _MapTokens {
  static const double baseWidth = 384;
  static const double baseHeight = 1610;
  static const double maxMapWidth = 560;
  static const double headerContentHeight = 74;
  static const double headerLeavesHeight = 30;

  static const Color headerBg = Color(0xFF8FD9EE);
  static const Color cream = Color(0xFFFFF8E7);
  static const Color borderBrown = Color(0xFFB98B45);
  static const Color textDark = Color(0xFF33241A);
  static const Color checkGreen = Color(0xFF287D45);

  static const Color meadowBg = Color(0xFF93D36C);
  static const Color creekBg = Color(0xFF63C3DC);
  static const Color grassBg = Color(0xFFA9D65A);
  static const Color nightBg = Color(0xFF33477F);
  static const Color deepNight = Color(0xFF22315F);

  static const Color ringMeadow = Color(0xFF3F9A52);
  static const Color ringCreek = Color(0xFF1F7F9E);
  static const Color ringGrass = Color(0xFFB5640C);
  static const Color ringNight = Color(0xFF7A5FC0);
}

enum _MapHintKind { text, dots, pattern }

class _MapStopSpec {
  const _MapStopSpec({
    required this.order,
    required this.moduleId,
    required this.centre,
    required this.stopArt,
    required this.ringColor,
    required this.logoArt,
    required this.hintKind,
    this.hintText,
    this.showPencil = false,
  });

  final int order;
  final String moduleId;
  final Offset centre;
  final String stopArt;
  final Color ringColor;
  final String logoArt;
  final _MapHintKind hintKind;
  final String? hintText;
  final bool showPencil;
}

class _ZoneSignSpec {
  const _ZoneSignSpec({
    required this.topLeft,
    required this.titleKey,
  });

  final Offset topLeft;
  final String titleKey;
}

const List<_ZoneSignSpec> _zoneSigns = [
  _ZoneSignSpec(topLeft: Offset(14, 112), titleKey: 'trails.learning'),
  _ZoneSignSpec(topLeft: Offset(214, 318), titleKey: 'trails.counting_creek'),
  _ZoneSignSpec(topLeft: Offset(14, 778), titleKey: 'trails.number_path'),
  _ZoneSignSpec(topLeft: Offset(214, 1246), titleKey: 'trails.thinking_hill'),
];

const List<_MapStopSpec> _mapStops = [
  _MapStopSpec(
    order: 1,
    moduleId: RewardModuleIds.countInOrder,
    centre: Offset(250, 196),
    stopArt: 'stop_meadow',
    ringColor: _MapTokens.ringMeadow,
    logoArt: 'icon_number_cards',
    hintKind: _MapHintKind.text,
    hintText: '0-30',
  ),
  _MapStopSpec(
    order: 2,
    moduleId: RewardModuleIds.learnNumbers,
    centre: Offset(96, 410),
    stopArt: 'stop_creek',
    ringColor: _MapTokens.ringCreek,
    logoArt: 'firefly',
    hintKind: _MapHintKind.text,
    hintText: '1-20',
  ),
  _MapStopSpec(
    order: 3,
    moduleId: RewardModuleIds.countObjects,
    centre: Offset(276, 530),
    stopArt: 'stop_creek',
    ringColor: _MapTokens.ringCreek,
    logoArt: 'toucan',
    hintKind: _MapHintKind.dots,
  ),
  _MapStopSpec(
    order: 4,
    moduleId: RewardModuleIds.matchNumbers,
    centre: Offset(110, 655),
    stopArt: 'stop_creek',
    ringColor: _MapTokens.ringCreek,
    logoArt: 'bird',
    hintKind: _MapHintKind.text,
    hintText: '3 = 3',
  ),
  _MapStopSpec(
    order: 5,
    moduleId: RewardModuleIds.traceNumbers,
    centre: Offset(280, 880),
    stopArt: 'stop_grass',
    ringColor: _MapTokens.ringGrass,
    logoArt: 'buddy',
    hintKind: _MapHintKind.text,
    hintText: '2',
    showPencil: true,
  ),
  _MapStopSpec(
    order: 6,
    moduleId: RewardModuleIds.findNumber,
    centre: Offset(100, 1000),
    stopArt: 'stop_grass',
    ringColor: _MapTokens.ringGrass,
    logoArt: 'frog',
    hintKind: _MapHintKind.text,
    hintText: '5 ?',
  ),
  _MapStopSpec(
    order: 7,
    moduleId: RewardModuleIds.sequencing,
    centre: Offset(276, 1120),
    stopArt: 'stop_grass',
    ringColor: _MapTokens.ringGrass,
    logoArt: 'ant',
    hintKind: _MapHintKind.text,
    hintText: '1 2 3',
  ),
  _MapStopSpec(
    order: 8,
    moduleId: RewardModuleIds.patterns,
    centre: Offset(104, 1350),
    stopArt: 'stop_night',
    ringColor: _MapTokens.ringNight,
    logoArt: 'gorilla',
    hintKind: _MapHintKind.pattern,
  ),
  _MapStopSpec(
    order: 9,
    moduleId: RewardModuleIds.miniQuiz,
    centre: Offset(270, 1470),
    stopArt: 'stop_night',
    ringColor: _MapTokens.ringNight,
    logoArt: 'owl',
    hintKind: _MapHintKind.text,
    hintText: '?',
  ),
];

/// Determines which stop gets the Play marker and gold ring:
/// first uncompleted stop, or the last played stop if all 9 are completed.
String recommendedMapModuleId(
  Map<String, int> completionCounts, {
  String? lastPlayedModuleId,
}) {
  for (final stop in _mapStops) {
    if ((completionCounts[stop.moduleId] ?? 0) == 0) {
      return stop.moduleId;
    }
  }
  if (lastPlayedModuleId != null &&
      _mapStops.any((s) => s.moduleId == lastPlayedModuleId)) {
    return lastPlayedModuleId;
  }
  return _mapStops.last.moduleId;
}

/// Interactive jungle path map for the 9 main learning activities.
class TrailsMapView extends StatefulWidget {
  const TrailsMapView({
    super.key,
    required this.seedsLeft,
    required this.completionCounts,
    this.lastPlayedModuleId,
    this.newlyCompletedModuleId,
    required this.onBack,
    required this.onOpenJob,
  });

  final int seedsLeft;
  final Map<String, int> completionCounts;
  final String? lastPlayedModuleId;
  final String? newlyCompletedModuleId;
  final VoidCallback onBack;
  final ValueChanged<JungleJob> onOpenJob;

  @override
  State<TrailsMapView> createState() => _TrailsMapViewState();
}

class _TrailsMapViewState extends State<TrailsMapView> {
  final ScrollController _scrollController = ScrollController();
  bool _didInitialScroll = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitialScroll) {
      _didInitialScroll = true;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _scrollToRecommended());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToRecommended() {
    if (!mounted || !_scrollController.hasClients) return;
    final recId = recommendedMapModuleId(
      widget.completionCounts,
      lastPlayedModuleId: widget.lastPlayedModuleId,
    );
    final stop = _mapStops.firstWhere((s) => s.moduleId == recId);
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final scale =
        math.min(screenWidth, _MapTokens.maxMapWidth) / _MapTokens.baseWidth;
    final topSafe = media.padding.top;
    final headerTop = math.max(topSafe, _MapTokens.headerLeavesHeight * scale);
    final visibleHeight =
        media.size.height - headerTop - _MapTokens.headerContentHeight * scale;
    final targetCentreY = topSafe + stop.centre.dy * scale;
    final desiredOffset = targetCentreY -
        (headerTop +
            _MapTokens.headerContentHeight * scale +
            visibleHeight * 0.45);
    final maxScroll = _scrollController.position.maxScrollExtent;
    final clamped = desiredOffset.clamp(0.0, maxScroll);
    _scrollController.jumpTo(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final screenHeight = media.size.height;
    final topSafe = media.padding.top;
    final bottomSafe = media.padding.bottom;
    final scale =
        math.min(screenWidth, _MapTokens.maxMapWidth) / _MapTokens.baseWidth;

    final mapWidth = _MapTokens.baseWidth * scale;
    final mapHeight = _MapTokens.baseHeight * scale;
    final headerHeight = _MapTokens.headerContentHeight * scale;
    final leavesHeight = _MapTokens.headerLeavesHeight * scale;
    final headerTop = math.max(topSafe, leavesHeight);
    final scrollViewportHeight = screenHeight;
    final contentHeight =
        math.max(topSafe + mapHeight + bottomSafe, scrollViewportHeight);
    final horizontalInset = math.max(0.0, (screenWidth - mapWidth) / 2);

    final recModuleId = recommendedMapModuleId(
      widget.completionCounts,
      lastPlayedModuleId: widget.lastPlayedModuleId,
    );

    return Stack(
      children: [
        // Scrollable map filling behind the transparent top header and top leaves.
        Positioned.fill(
          child: ColoredBox(
            color: _MapTokens.deepNight,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              child: SizedBox(
                width: screenWidth,
                height: contentHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Tablet side-edge zone colour extension + top meadow + bottom #22315F fill.
                    Positioned.fill(
                      child: ExcludeSemantics(
                        child: CustomPaint(
                          painter: _ZoneExtensionPainter(
                            scale: scale,
                            topOffset: topSafe,
                            horizontalInset: horizontalInset,
                          ),
                        ),
                      ),
                    ),
                    // Base 384 x 1610 map background SVG centred on tablets.
                    Positioned(
                      left: horizontalInset,
                      top: topSafe,
                      width: mapWidth,
                      height: mapHeight,
                      child: ExcludeSemantics(
                        child: SvgPicture.asset(
                          JungleArt.pathOf('map_background'),
                          width: mapWidth,
                          height: mapHeight,
                          fit: BoxFit.fill,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    // Zone signs (order matches top-to-bottom progression).
                    for (final sign in _zoneSigns)
                      _ZoneSignWidget(
                        spec: sign,
                        scale: scale,
                        topOffset: topSafe,
                        horizontalInset: horizontalInset,
                      ),
                    // Activity stops 1 to 9 in reading order.
                    for (final stop in _mapStops)
                      _MapStopWidget(
                        spec: stop,
                        job: jobFor(stop.moduleId),
                        scale: scale,
                        topOffset: topSafe,
                        horizontalInset: horizontalInset,
                        completed:
                            (widget.completionCounts[stop.moduleId] ?? 0) > 0,
                        isRecommended: stop.moduleId == recModuleId,
                        justCompleted:
                            widget.newlyCompletedModuleId == stop.moduleId,
                        onTap: () => widget.onOpenJob(jobFor(stop.moduleId)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Transparent fixed header below the top leaves / safe area.
        Positioned(
          top: headerTop,
          left: 0,
          right: 0,
          child: _MapHeader(
            contentHeight: headerHeight,
            screenWidth: screenWidth,
            leavesHeight: leavesHeight,
            scale: scale,
            seedsLeft: widget.seedsLeft,
            onBack: widget.onBack,
          ),
        ),
      ],
    );
  }
}

/// Extends zone background colours from the centred map out to both screen edges
/// on tablets, and fills any space below the map with #22315F.
class _ZoneExtensionPainter extends CustomPainter {
  const _ZoneExtensionPainter({
    required this.scale,
    required this.topOffset,
    required this.horizontalInset,
  });

  final double scale;
  final double topOffset;
  final double horizontalInset;

  @override
  void paint(Canvas canvas, Size size) {
    // Fill entire area with deep night first so extra bottom scroll space is #22315F.
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = _MapTokens.deepNight,
    );

    // Fill the top safe-area strip above map_background with meadow green.
    if (topOffset > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, topOffset + 1),
        Paint()..color = _MapTokens.meadowBg,
      );
    }

    if (horizontalInset <= 0) return;

    // Left edge zone boundaries from map_background.svg (x=0):
    // 0..306 meadow, 306..764 creek, 764..1232 grass, 1232..1520 night, 1520+ deepNight
    _paintSideBands(
      canvas: canvas,
      left: 0,
      width: horizontalInset + 1,
      cuts: const [306, 764, 1232, 1520],
    );

    // Right edge zone boundaries from map_background.svg (x=384):
    // 0..306 meadow, 306..766 creek, 766..1234 grass, 1234..1500 night, 1500+ deepNight
    _paintSideBands(
      canvas: canvas,
      left: size.width - horizontalInset - 1,
      width: horizontalInset + 1,
      cuts: const [306, 766, 1234, 1500],
    );
  }

  void _paintSideBands({
    required Canvas canvas,
    required double left,
    required double width,
    required List<double> cuts,
  }) {
    final colors = [
      _MapTokens.meadowBg,
      _MapTokens.creekBg,
      _MapTokens.grassBg,
      _MapTokens.nightBg,
    ];
    var top = topOffset;
    for (var i = 0; i < colors.length; i++) {
      final bottom = topOffset + cuts[i] * scale;
      canvas.drawRect(
        Rect.fromLTWH(left, top, width, bottom - top),
        Paint()..color = colors[i],
      );
      top = bottom;
    }
  }

  @override
  bool shouldRepaint(covariant _ZoneExtensionPainter oldDelegate) =>
      oldDelegate.scale != scale ||
      oldDelegate.topOffset != topOffset ||
      oldDelegate.horizontalInset != horizontalInset;
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({
    required this.contentHeight,
    required this.screenWidth,
    required this.leavesHeight,
    required this.scale,
    required this.seedsLeft,
    required this.onBack,
  });

  final double contentHeight;
  final double screenWidth;
  final double leavesHeight;
  final double scale;
  final int seedsLeft;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final backSize = math.max(48.0, 48 * scale);
    final sidePadding = 14 * scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
         ExcludeSemantics(
          child: SvgPicture.asset(
            JungleArt.pathOf('map_header_leaves'),
            width: screenWidth,
            height: leavesHeight,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ),
        SizedBox(
          height: contentHeight,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: sidePadding),
            child: Row(
              children: [
                _HeaderBackButton(
                  size: backSize,
                  scale: scale,
                  onTap: onBack,
                ),
                SizedBox(width: 10 * scale),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        context.tr('home_trails'),
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 32 * scale,
                          fontWeight: FontWeight.w800,
                          color: _MapTokens.textDark,
                          height: 1.05,
                          shadows: const [
                            Shadow(
                                color: _MapTokens.cream,
                                offset: Offset(-1.5, -1.5)),
                            Shadow(
                                color: _MapTokens.cream,
                                offset: Offset(1.5, -1.5)),
                            Shadow(
                                color: _MapTokens.cream,
                                offset: Offset(-1.5, 1.5)),
                            Shadow(
                                color: _MapTokens.cream,
                                offset: Offset(1.5, 1.5)),
                            Shadow(color: _MapTokens.cream, blurRadius: 3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8 * scale),
                _HeaderSeedPill(seeds: seedsLeft, scale: scale),
              ],
            ),
          ),
        ),
        // Jungle leaves hanging just below the header row.
       
      ],
    );
  }
}

class _HeaderBackButton extends StatelessWidget {
  const _HeaderBackButton({
    required this.size,
    required this.scale,
    required this.onTap,
  });

  final double size;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _MapTokens.cream,
            shape: BoxShape.circle,
            border: Border.all(
              color: _MapTokens.borderBrown,
              width: math.max(2.0, 2.5 * scale),
            ),
          ),
          child: Icon(
            Icons.arrow_back_rounded,
            color: _MapTokens.textDark,
            size: size * 0.56,
          ),
        ),
      ),
    );
  }
}

class _HeaderSeedPill extends StatelessWidget {
  const _HeaderSeedPill({required this.seeds, required this.scale});

  final int seeds;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${context.tr('camp.seeds_left')}: $seeds',
      excludeSemantics: true,
      child: Container(
        constraints: BoxConstraints(minHeight: math.max(40.0, 44 * scale)),
        padding: EdgeInsets.symmetric(
          horizontal: 12 * scale,
          vertical: 4 * scale,
        ),
        decoration: BoxDecoration(
          color: _MapTokens.cream,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: _MapTokens.borderBrown,
            width: math.max(2.0, 2.5 * scale),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            JungleArt(
              'seed',
              width: 24 * scale,
              height: 24 * scale,
            ),
            SizedBox(width: 6 * scale),
            Text(
              '$seeds',
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 20 * scale,
                fontWeight: FontWeight.w800,
                color: _MapTokens.textDark,
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoneSignWidget extends StatelessWidget {
  const _ZoneSignWidget({
    required this.spec,
    required this.scale,
    required this.topOffset,
    required this.horizontalInset,
  });

  final _ZoneSignSpec spec;
  final double scale;
  final double topOffset;
  final double horizontalInset;

  @override
  Widget build(BuildContext context) {
    final title = context.tr(spec.titleKey);
    final signWidth = 156 * scale;
    final signHeight = 56 * scale;
    final plankHeight = 35 * scale;
    final maxTextWidth = signWidth - 16 * scale;
    final textScaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);

    // Pick 18 down to 15 so the section name fits on the wooden plank.
    double chosenSize = 18 * scale;
    for (final candidate in [18.0, 17.0, 16.0, 15.0]) {
      final painter = TextPainter(
        text: TextSpan(
          text: title,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: candidate * scale,
            fontWeight: FontWeight.w800,
            height: 1.05,
          ),
        ),
        maxLines: 1,
        textDirection: dir,
        textScaler: textScaler,
      )..layout();
      chosenSize = candidate * scale;
      if (painter.width <= maxTextWidth) break;
    }

    return Positioned(
      left: horizontalInset + spec.topLeft.dx * scale,
      top: topOffset + spec.topLeft.dy * scale,
      width: signWidth,
      height: signHeight,
      child: ExcludeSemantics(
        child: Stack(
          children: [
            SvgPicture.asset(
              JungleArt.pathOf('map_sign'),
              width: signWidth,
              height: signHeight,
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
            Positioned(
              left: 8 * scale,
              right: 8 * scale,
              top: 0,
              height: plankHeight,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: chosenSize,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.05,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapStopWidget extends StatefulWidget {
  const _MapStopWidget({
    required this.spec,
    required this.job,
    required this.scale,
    required this.topOffset,
    required this.horizontalInset,
    required this.completed,
    required this.isRecommended,
    required this.justCompleted,
    required this.onTap,
  });

  final _MapStopSpec spec;
  final JungleJob job;
  final double scale;
  final double topOffset;
  final double horizontalInset;
  final bool completed;
  final bool isRecommended;
  final bool justCompleted;
  final VoidCallback onTap;

  @override
  State<_MapStopWidget> createState() => _MapStopWidgetState();
}

class _MapStopWidgetState extends State<_MapStopWidget>
    with TickerProviderStateMixin {
  late final AnimationController _wiggle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  late final AnimationController _checkPop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    value: 1.0,
  );

  @override
  void initState() {
    super.initState();
    if (widget.justCompleted) {
      _checkPop.value = 0.0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !MediaQuery.disableAnimationsOf(context)) {
          _checkPop.forward(from: 0);
        } else if (mounted) {
          _checkPop.value = 1.0;
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant _MapStopWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.justCompleted && widget.justCompleted) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _checkPop.value = 1.0;
      } else {
        _checkPop.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _wiggle.dispose();
    _checkPop.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!MediaQuery.disableAnimationsOf(context)) {
      _wiggle.forward(from: 0);
    }
    widget.onTap();
  }

  String _semanticsLabel(BuildContext context) {
    final name = context.tr('modules.${widget.spec.moduleId}.title');
    final desc = context.tr('modules.${widget.spec.moduleId}.subtitle');
    final status = widget.completed
        ? context.tr('trails.completed')
        : context.tr('trails.not_completed');
    if (widget.isRecommended) {
      return '$name, $desc, $status, ${context.tr('trails.recommended')}';
    }
    return '$name, $desc, $status';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final cx = widget.spec.centre.dx;
    final cy = widget.spec.centre.dy;

    // Bounding box spans horizontally [cx - 70, cx + 70] (width 140)
    // and vertically starts at play marker top (cy - 102) when recommended,
    // or stop top (cy - 56) otherwise.
    final topOffset = widget.isRecommended ? -102.0 : -56.0;
    final boxLeft = widget.horizontalInset + (cx - 70) * s;
    final boxTop = widget.topOffset + (cy + topOffset) * s;

    // Local coordinates inside this box (origin at left = cx - 70, top = cy + topOffset):
    // centre in local units is (70, -topOffset).
    double lx(double dx) => (70 + dx) * s;
    double ty(double dy) => (dy - topOffset) * s;

    final title = context.tr('modules.${widget.spec.moduleId}.title');
    final playLabel = context.tr('trails.play');

    return Positioned(
      left: boxLeft,
      top: boxTop,
      width: 140 * s,
      child: Semantics(
        button: true,
        label: _semanticsLabel(context),
        excludeSemantics: true,
        onTap: _handleTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Upper fixed-coordinate visual stack up to the name pill top (dy = 70).
              SizedBox(
                width: 140 * s,
                height: (70 - topOffset) * s,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 1. Stop button base (120 x 116 at (-60, -56)).
                    Positioned(
                      left: lx(-60),
                      top: ty(-56),
                      width: 120 * s,
                      height: 116 * s,
                      child: SvgPicture.asset(
                        JungleArt.pathOf(widget.spec.stopArt),
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      ),
                    ),
                    // 2. Current recommendation gold ring.
                    if (widget.isRecommended)
                      Positioned(
                        left: lx(-60),
                        top: ty(-56),
                        width: 120 * s,
                        height: 116 * s,
                        child: SvgPicture.asset(
                          JungleArt.pathOf('stop_current_ring'),
                          fit: BoxFit.fill,
                          excludeFromSemantics: true,
                        ),
                      ),
                    // 3. Level logo (80 x 80 at (-40, -51)), wiggles on tap.
                    Positioned(
                      left: lx(-40),
                      top: ty(-51),
                      width: 80 * s,
                      height: 80 * s,
                      child: AnimatedBuilder(
                        animation: _wiggle,
                        builder: (context, child) {
                          final t = _wiggle.value;
                          final angle = t == 0 || t == 1
                              ? 0.0
                              : math.sin(t * math.pi * 4) * (1 - t) * 0.22;
                          return Transform.rotate(angle: angle, child: child);
                        },
                        child: SvgPicture.asset(
                          JungleArt.pathOf(widget.spec.logoArt),
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    // 4. Trace with Elo pencil (height 34, centred at (24, 6), rotated 20 deg).
                    if (widget.spec.showPencil)
                      Positioned(
                        left: lx(24 - 6.8),
                        top: ty(6 - 17),
                        width: 13.6 * s,
                        height: 34 * s,
                        child: Transform.rotate(
                          angle: 20 * math.pi / 180,
                          child: SvgPicture.asset(
                            JungleArt.pathOf('icon_pencil'),
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    // 5. Hint tag pill (54 x 30 centred at (40, -32)).
                    Positioned(
                      left: lx(40 - 27),
                      top: ty(-32 - 15),
                      width: 54 * s,
                      height: 30 * s,
                      child: _HintPill(
                        spec: widget.spec,
                        scale: s,
                      ),
                    ),
                    // 6. Seed tray (cream pill 86 x 32 centred at (0, 48)).
                    Positioned(
                      left: lx(-43),
                      top: ty(48 - 16),
                      width: 86 * s,
                      height: 32 * s,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _MapTokens.cream,
                          borderRadius: BorderRadius.circular(16 * s),
                          border: Border.all(
                            color: widget.spec.ringColor,
                            width: 4 * s,
                          ),
                        ),
                      ),
                    ),
                    // 7. Completion check or 3 empty seeds inside the seed tray.
                    if (widget.completed)
                      Positioned(
                        left: lx(-12),
                        top: ty(48 - 12),
                        width: 24 * s,
                        height: 24 * s,
                        child: ScaleTransition(
                          scale: CurvedAnimation(
                            parent: _checkPop,
                            curve: Curves.elasticOut,
                          ),
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: _MapTokens.checkGreen,
                            size: 24 * s,
                          ),
                        ),
                      )
                    else
                      for (final dx in const [-24.0, 0.0, 24.0])
                        Positioned(
                          left: lx(dx - 12),
                          top: ty(48 - 12),
                          width: 24 * s,
                          height: 24 * s,
                          child: SvgPicture.asset(
                            JungleArt.pathOf('seed_empty'),
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                        ),
                    // Play marker (88 x 58 at (-44, -102)) for the recommended stop.
                    if (widget.isRecommended)
                      Positioned(
                        left: lx(-44),
                        top: ty(-102),
                        width: 88 * s,
                        height: 58 * s,
                        child: Stack(
                          children: [
                            SvgPicture.asset(
                              JungleArt.pathOf('map_play_marker'),
                              width: 88 * s,
                              height: 58 * s,
                              fit: BoxFit.fill,
                              excludeFromSemantics: true,
                            ),
                            Positioned(
                              left: 8 * s,
                              right: 8 * s,
                              top: 7 * s,
                              height: 30 * s,
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    playLabel,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: 19 * s,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              // 8. Name pill: cream, 140 wide, at least 30 high, top at y = 70.
              Container(
                width: 140 * s,
                constraints: BoxConstraints(minHeight: 30 * s),
                padding: EdgeInsets.symmetric(
                  horizontal: 8 * s,
                  vertical: 4 * s,
                ),
                decoration: BoxDecoration(
                  color: _MapTokens.cream,
                  borderRadius: BorderRadius.circular(15 * s),
                  border: Border.all(
                    color: _MapTokens.borderBrown,
                    width: math.max(1.5, 2 * s),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  softWrap: true,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 17 * s,
                    fontWeight: FontWeight.w800,
                    color: _MapTokens.textDark,
                    height: 1.1,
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

class _HintPill extends StatelessWidget {
  const _HintPill({required this.spec, required this.scale});

  final _MapStopSpec spec;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: spec.ringColor,
        borderRadius: BorderRadius.circular(15 * scale),
        border: Border.all(
          color: _MapTokens.cream,
          width: 3 * scale,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 2 * scale),
      alignment: Alignment.center,
      child: switch (spec.hintKind) {
        _MapHintKind.dots => SvgPicture.asset(
            JungleArt.pathOf('hint_dots'),
            height: 11 * scale,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        _MapHintKind.pattern => SvgPicture.asset(
            JungleArt.pathOf('hint_pattern'),
            height: 11 * scale,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        _MapHintKind.text => FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              spec.hintText ?? '',
              maxLines: 1,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 17 * scale,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.0,
              ),
            ),
          ),
      },
    );
  }
}
