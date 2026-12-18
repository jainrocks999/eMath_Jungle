import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_sound.dart';

/// Extra scene effect behind the result card. Catch Fireflies uses the warm
/// lantern version; every other job keeps the plain backdrop.
enum CelebrationBackdrop { none, lantern }

/// All celebration timings live here so they can be tuned in one place.
abstract final class CelebrationConfig {
  static const int totalMs = 7800;
  static const int dimMs = 350;
  static const int cardStartMs = 100;
  static const int cardEndMs = 700;
  static const int mascotStartMs = 350;
  static const int mascotEndMs = 1150;
  static const int waveStartMs = 1150;
  static const int heroStartMs = 500;
  static const int heroEndMs = 1800;
  static const int titleStartMs = 950;
  static const int titleStaggerMs = 45;
  static const int titleEachMs = 500;
  static const int subtitleStartMs = 1500;
  static const int subtitleEndMs = 2000;
  static const int seedStartMs = 1900;
  static const int seedStaggerMs = 360;
  static const int seedPopMs = 420;
  static const int buttonGapMs = 120;
  static const int idleMs = 2600;
  static const int maxSeeds = 4;
}

/// Start time of seed [index] on the celebration timeline, in milliseconds.
int celebrationSeedStartMs(int index) =>
    CelebrationConfig.seedStartMs +
    index.clamp(0, CelebrationConfig.maxSeeds - 1) *
        CelebrationConfig.seedStaggerMs;

/// The time that drives the "earned" line and the buttons after the last seed.
int celebrationLastSeedMs(int seedsEarned) => seedsEarned <= 0
    ? CelebrationConfig.seedStartMs
    : celebrationSeedStartMs(seedsEarned - 1);

/// Notes used for the seed pops (do, re, mi, fa). The bundled `pop.wav` is
/// pitched with playbackRate, so no new audio files are needed.
const List<double> celebrationNoteHz = [523.25, 587.33, 659.25, 783.99];
const List<double> celebrationNoteRates = [0.88, 1.0, 1.12, 1.25];

double celebrationNoteRate(int index) =>
    celebrationNoteRates[index.clamp(0, celebrationNoteRates.length - 1)];

/// The warm, gentle celebration shown after all rounds of a job are done.
///
/// The card content is supplied by the caller so rewards, labels and routing
/// stay exactly where they were. Buttons fade in but remain hit-testable from
/// the first frame: a child never waits for the animation to finish.
class CelebrationPanel extends StatefulWidget {
  const CelebrationPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.seedsEarned,
    required this.hero,
    required this.buttons,
    this.backdrop = CelebrationBackdrop.none,
    this.mascotLabel = 'Momo',
    this.primaryButtonIsFullWidth = true,
  });

  final String title;
  final String subtitle;
  final int seedsEarned;
  final Widget hero;
  final List<Widget> buttons;
  final CelebrationBackdrop backdrop;
  final String mascotLabel;

  /// The "Next job" button is full width; without it the two buttons share a
  /// row, exactly as the old result card did.
  final bool primaryButtonIsFullWidth;

  @override
  State<CelebrationPanel> createState() => _CelebrationPanelState();
}

class _LeafSeed {
  const _LeafSeed({
    required this.x,
    required this.delayMs,
    required this.durationMs,
    required this.sway,
    required this.size,
  });

  final double x;
  final int delayMs;
  final int durationMs;
  final double sway;
  final double size;
}

class _DotSeed {
  const _DotSeed(this.x, this.phase);

  final double x;
  final double phase;
}

class _CelebrationPanelState extends State<CelebrationPanel>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const int _leafCount = 16;
  static const int _dotCount = 7;

  late final AnimationController _timeline;
  late final AnimationController _idle;
  late final AnimationController _hop;
  late final RangerVoice _voice;
  late final Animation<double> _dim;
  late final Animation<double> _card;
  late final Animation<double> _mascot;
  late final Animation<double> _hero;
  late final Animation<double> _subtitle;
  late final Animation<double> _seedsLabel;
  late final Animation<double> _glow;
  late final List<Animation<double>> _seedPops;
  late final List<Animation<double>> _letters;
  late final List<Animation<double>> _leaves;
  late final List<_LeafSeed> _leafSeeds;
  late final List<_DotSeed> _dotSeeds;

  final List<Timer> _timers = [];
  bool _reduceMotion = false;
  bool _started = false;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _timeline = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: CelebrationConfig.totalMs),
    );
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: CelebrationConfig.idleMs),
    )..repeat();
    _hop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _voice = RangerVoice();

    _dim = _section(0, CelebrationConfig.dimMs);
    _card = _section(
      CelebrationConfig.cardStartMs,
      CelebrationConfig.cardEndMs,
      Curves.easeOutBack,
    );
    _mascot = _section(
      CelebrationConfig.mascotStartMs,
      CelebrationConfig.mascotEndMs,
      Curves.easeOutBack,
    );
    _hero = _section(
      CelebrationConfig.heroStartMs,
      CelebrationConfig.heroEndMs,
      Curves.easeOutCubic,
    );
    _subtitle = _section(
      CelebrationConfig.subtitleStartMs,
      CelebrationConfig.subtitleEndMs,
    );
    final lastSeed = celebrationLastSeedMs(widget.seedsEarned);
    _seedsLabel = _section(lastSeed + 120, lastSeed + 520);
    _glow = _section(0, 1200);

    _seedPops = [
      for (var i = 0; i < CelebrationConfig.maxSeeds; i++)
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween(begin: 0.0, end: 1.3),
            weight: 60,
          ),
          TweenSequenceItem(
            tween: Tween(begin: 1.3, end: 1.0),
            weight: 40,
          ),
        ]).animate(
          _section(
            celebrationSeedStartMs(i),
            celebrationSeedStartMs(i) + CelebrationConfig.seedPopMs,
            Curves.easeOut,
          ),
        ),
    ];

    final letters = _letterCount(widget.title);
    _letters = [
      for (var i = 0; i < letters; i++)
        _section(
          CelebrationConfig.titleStartMs + i * CelebrationConfig.titleStaggerMs,
          CelebrationConfig.titleStartMs +
              i * CelebrationConfig.titleStaggerMs +
              CelebrationConfig.titleEachMs,
          Curves.easeOutBack,
        ),
    ];

    final random = math.Random(2026);
    _leafSeeds = [
      for (var i = 0; i < _leafCount; i++)
        _LeafSeed(
          x: random.nextDouble(),
          delayMs: (i * 90) + random.nextInt(120),
          durationMs: 4000 + random.nextInt(2500),
          sway: 10 + random.nextDouble() * 18,
          size: 8 + random.nextDouble() * 8,
        ),
    ];
    _leaves = [
      for (final leaf in _leafSeeds)
        _section(leaf.delayMs, leaf.delayMs + leaf.durationMs, Curves.linear),
    ];
    _dotSeeds = [
      for (var i = 0; i < _dotCount; i++)
        _DotSeed(
          0.14 + (i % 3) * 0.27 + random.nextDouble() * 0.08,
          i / _dotCount,
        ),
    ];

    WidgetsBinding.instance.addObserver(this);
    _timeline.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce != _reduceMotion) {
      _reduceMotion = reduce;
      if (reduce) {
        _timeline
          ..stop()
          ..value = 1;
        _idle.stop();
        _hop.reset();
      }
    }
    if (!_started) {
      _started = true;
      _startSoundAndVoice();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _idle.stop();
      for (final timer in _timers) {
        timer.cancel();
      }
      _timers.clear();
      unawaited(_voice.hush());
    } else if (state == AppLifecycleState.resumed && !_reduceMotion) {
      if (_timeline.isCompleted) {
        _idle.repeat();
      } else if (!_timeline.isAnimating) {
        _timeline.forward();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
    unawaited(_voice.hush());
    _timeline.dispose();
    _idle.dispose();
    _hop.dispose();
    super.dispose();
  }

  Animation<double> _section(
    int startMs,
    int endMs, [
    Curve curve = Curves.easeOut,
  ]) {
    final total = CelebrationConfig.totalMs;
    return CurvedAnimation(
      parent: _timeline,
      curve: Interval(
        (startMs / total).clamp(0.0, 1.0),
        (endMs / total).clamp(0.0, 1.0),
        curve: curve,
      ),
    );
  }

  static int _letterCount(String title) {
    // Devanagari marks and long/wrapped titles animate as one unit so glyphs
    // never break apart and no text is clipped.
    if (title.length > 14) return 0;
    if (!RegExp(r'^[A-Za-z0-9 !]+$').hasMatch(title)) return 0;
    return title.length;
  }

  void _schedule(int delayMs, VoidCallback action) {
    _timers.add(Timer(Duration(milliseconds: delayMs), () {
      if (mounted) action();
    }));
  }

  void _startSoundAndVoice() {
    // One modal = one set of sounds, even if the parent rebuilds.
    if (_played) return;
    _played = true;
    if (_reduceMotion) {
      _schedule(300, () => JungleSound.right.play(volume: 0.3));
      return;
    }

    _schedule(600, () => JungleSound.right.play(volume: 0.32));
    final count = widget.seedsEarned.clamp(0, CelebrationConfig.maxSeeds);
    for (var i = 0; i < count; i++) {
      final index = i;
      _schedule(
        celebrationSeedStartMs(index),
        () => JungleSound.pop.play(
          volume: 0.26,
          rate: celebrationNoteRate(index),
        ),
      );
    }
    final lastSeed = celebrationLastSeedMs(widget.seedsEarned);
    _schedule(
        lastSeed + 180, () => JungleSound.plop.play(volume: 0.22, rate: 1.3));
    _schedule(1000, () => unawaited(_voice.say(context, widget.title)));
    _schedule(lastSeed + 500, () {
      if (!context.mounted) return;
      unawaited(_voice.say(
        context,
        context.tr('jobs.seeds_earned', namedArgs: {
          'count': '${widget.seedsEarned}',
        }),
      ));
    });
  }

  void _tapMascot() {
    if (_reduceMotion) return;
    // Restart, never stack: spamming the mascot stays safe.
    if (_hop.isAnimating) _hop.reset();
    _hop.forward(from: 0);
    if (!_played) {
      return;
    }
    JungleSound.pop.play(volume: 0.2, rate: 1.1);
  }

  @override
  Widget build(BuildContext context) {
    final dim = FadeTransition(
      opacity: _reduceMotion ? const AlwaysStoppedAnimation(1.0) : _dim,
      child: const ColoredBox(color: Color(0x8E102A1C)),
    );

    Widget content = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: _buildCard(),
          ),
        ),
      ),
    );
    if (_reduceMotion) {
      content = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 300),
        builder: (context, value, child) =>
            Opacity(opacity: value, child: child),
        child: content,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        dim,
        if (!_reduceMotion && widget.backdrop == CelebrationBackdrop.lantern)
          Positioned.fill(child: _buildScenery()),
        content,
      ],
    );
  }

  Widget _buildCard() {
    final card = PaperCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildMascot(),
              const SizedBox(width: 8),
              _buildHero(),
            ],
          ),
          const SizedBox(height: 10),
          _buildTitle(),
          _buildSubtitle(),
          const SizedBox(height: 10),
          _buildSeedRow(),
          const SizedBox(height: 16),
          ..._buildButtons(),
        ],
      ),
    );

    if (_reduceMotion) return card;
    return AnimatedBuilder(
      animation: _card,
      builder: (context, child) {
        final t = _card.value;
        return Transform.translate(
          offset: Offset(0, 30 * (1 - t)),
          child: Transform.scale(scale: t, child: child),
        );
      },
      child: card,
    );
  }

  Widget _buildMascot() {
    if (_reduceMotion) {
      return const SizedBox(
        width: 108,
        height: 108,
        child: JungleArt('buddy_cheer'),
      );
    }
    return AnimatedBuilder(
      animation: Listenable.merge([_timeline, _idle, _hop]),
      builder: (context, child) {
        final enter = _mascot.value;
        final idle = _idle.value;
        final waving = _timeline.value * CelebrationConfig.totalMs >=
            CelebrationConfig.waveStartMs;
        final wave = waving ? 0.045 * math.sin(idle * math.pi * 8) : 0.0;
        final hop = _hop.isAnimating ? math.sin(_hop.value * math.pi) : 0.0;
        return Transform.translate(
          offset: Offset(0, 70 * (1 - enter) - 16 * hop),
          child: Transform.rotate(
            angle: wave,
            child: Transform.scale(
              scaleX: 1 + 0.1 * hop,
              scaleY: 1 - 0.07 * hop,
              child: Opacity(opacity: enter.clamp(0.0, 1.0), child: child),
            ),
          ),
        );
      },
      child: Semantics(
        button: true,
        label: widget.mascotLabel,
        child: GestureDetector(
          key: const ValueKey('celebration-mascot'),
          behavior: HitTestBehavior.opaque,
          onTap: _tapMascot,
          child: const SizedBox(
            width: 108,
            height: 108,
            child: JungleArt('buddy_cheer'),
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    if (_reduceMotion) {
      return SizedBox(width: 104, height: 104, child: widget.hero);
    }
    return AnimatedBuilder(
      animation: Listenable.merge([_timeline, _idle]),
      builder: (context, child) {
        final t = _hero.value;
        final idle = _idle.value;
        final bob = _timeline.value * CelebrationConfig.totalMs >=
                CelebrationConfig.heroEndMs
            ? -8 * math.sin(idle * math.pi * 2)
            : 0.0;
        final glow = 0.22 + 0.14 * (0.5 + 0.5 * math.sin(idle * math.pi * 2));
        return Transform.translate(
          offset: Offset(
            -120 * (1 - t),
            46 * (1 - t) + 26 * math.sin(math.pi * t) + bob,
          ),
          child: Transform.scale(
            scale: 0.4 + 0.6 * t,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: glow * t,
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x55FFE066),
                    ),
                  ),
                ),
                child!,
              ],
            ),
          ),
        );
      },
      child: RepaintBoundary(
        child: SizedBox(width: 104, height: 104, child: widget.hero),
      ),
    );
  }

  Widget _buildTitle() {
    final perLetter = !_reduceMotion && _letters.isNotEmpty;
    final text = Text(
      widget.title,
      style: AppTypography.h1,
      textAlign: TextAlign.center,
    );
    if (!perLetter) {
      return Semantics(
        label: widget.title,
        child: ExcludeSemantics(child: FittedBox(child: text)),
      );
    }
    return Semantics(
      label: widget.title,
      child: ExcludeSemantics(
        child: FittedBox(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.title.length; i++)
                AnimatedBuilder(
                  animation: _timeline,
                  builder: (context, child) {
                    final t = _letters[i].value.clamp(0.0, 1.0);
                    return Opacity(
                      opacity: t,
                      child: Transform.scale(scale: t, child: child),
                    );
                  },
                  child: Text(widget.title[i], style: AppTypography.h1),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    final text = Text(
      widget.subtitle,
      style: AppTypography.body,
      textAlign: TextAlign.center,
    );
    if (_reduceMotion) return text;
    return AnimatedBuilder(
      animation: _subtitle,
      builder: (context, child) => Opacity(
        opacity: _subtitle.value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - _subtitle.value)),
          child: child,
        ),
      ),
      child: text,
    );
  }

  Widget _buildSeedRow() {
    final count = widget.seedsEarned.clamp(0, CelebrationConfig.maxSeeds);
    Widget label = Text(
      context.tr('jobs.seeds_earned', namedArgs: {'count': '$count'}),
      style: AppTypography.bodyStrong,
    );
    if (!_reduceMotion) {
      label = AnimatedBuilder(
        animation: _seedsLabel,
        builder: (context, child) => Opacity(
          opacity: _seedsLabel.value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - _seedsLabel.value)),
            child: child,
          ),
        ),
        child: label,
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) _buildSeed(i),
        const SizedBox(width: 8),
        Flexible(child: label),
      ],
    );
  }

  Widget _buildSeed(int index) {
    final art = const Padding(
      padding: EdgeInsets.symmetric(horizontal: 3),
      child: JungleArt('seed', width: 30, height: 30),
    );
    if (_reduceMotion) {
      return KeyedSubtree(key: ValueKey('celebration-seed-$index'), child: art);
    }
    return KeyedSubtree(
      key: ValueKey('celebration-seed-$index'),
      child: AnimatedBuilder(
        animation: _timeline,
        builder: (context, child) {
          final t = _seedPops[index].value;
          final ring = (1 - t).clamp(0.0, 1.0);
          return Transform.rotate(
            angle: 0.25 * (1 - t),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Empty seed outline waits in the slot, then fades away as
                // the earned seed pops in. Much clearer than a plain ring for
                // children who cannot read yet.
                if (ring > 0.01)
                  Opacity(
                    opacity: ring,
                    child: Transform.scale(
                      scale: 0.9 + ring * 0.1,
                      child: JungleArt(
                        'seed_empty',
                        key: ValueKey('celebration-seed-empty-$index'),
                        width: 30,
                        height: 30,
                      ),
                    ),
                  ),
                Transform.scale(scale: t, child: child),
              ],
            ),
          );
        },
        child: art,
      ),
    );
  }

  List<Widget> _buildButtons() {
    final lastSeed = celebrationLastSeedMs(widget.seedsEarned);
    final widgets = <Widget>[];
    for (var i = 0; i < widget.buttons.length; i++) {
      final start =
          lastSeed + 250 + (i == 0 ? 0 : CelebrationConfig.buttonGapMs);
      Widget button = widget.buttons[i];
      if (i == 0 && !_reduceMotion) {
        button = AnimatedBuilder(
          animation: _idle,
          builder: (context, child) => Transform.scale(
            scale:
                1 + 0.035 * (0.5 + 0.5 * math.sin(_idle.value * math.pi * 2)),
            child: child,
          ),
          child: button,
        );
      }
      // Opacity/Transform keep hit testing: buttons work from the first frame.
      if (!_reduceMotion) {
        final fade = _section(start, start + 350);
        button = AnimatedBuilder(
          animation: fade,
          builder: (context, child) => Opacity(
            opacity: fade.value,
            child: Transform.translate(
              offset: Offset(0, 10 * (1 - fade.value)),
              child: child,
            ),
          ),
          child: button,
        );
      }
      if (i == 0) {
        widgets.add(SizedBox(width: double.infinity, child: button));
      } else {
        widgets.add(button);
      }
    }
    if (widgets.length <= 1) return widgets;
    if (!widget.primaryButtonIsFullWidth) {
      return [
        Row(
          children: [
            for (var i = 0; i < widgets.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: widgets[i]),
            ],
          ],
        ),
      ];
    }
    return [
      widgets.first,
      const SizedBox(height: 8),
      Row(
        children: [
          for (var i = 1; i < widgets.length; i++) ...[
            if (i > 1) const SizedBox(width: 10),
            Expanded(child: widgets[i]),
          ],
        ],
      ),
    ];
  }

  Widget _buildScenery() {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedBuilder(
            animation: Listenable.merge([_timeline, _idle]),
            builder: (context, _) {
              final glow = _glow.value;
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (glow > 0)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: constraints.maxHeight * 0.45,
                      child: Opacity(
                        opacity: glow * 0.5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: const Alignment(0, 1),
                              radius: 0.9,
                              colors: [
                                const Color(0xFFFFE082),
                                const Color(0x00FFE082),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  for (var i = 0; i < _dotSeeds.length; i++)
                    _buildRisingDot(
                      index: i,
                      dot: _dotSeeds[i],
                      glow: glow,
                      width: constraints.maxWidth,
                    ),
                  for (var i = 0; i < _leafSeeds.length; i++)
                    _buildFallingLeaf(
                      index: i,
                      leaf: _leafSeeds[i],
                      progress: _leaves[i].value,
                      constraints: constraints,
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildRisingDot({
    required int index,
    required _DotSeed dot,
    required double glow,
    required double width,
  }) {
    final phase = (_idle.value + dot.phase) % 1.0;
    final fade = math.sin(math.pi * phase).clamp(0.0, 1.0);
    return Positioned(
      key: ValueKey('celebration-dot-$index'),
      left: width * dot.x,
      bottom: 0,
      child: Transform.translate(
        offset: Offset(0, -220 * phase),
        child: Opacity(
          opacity: glow * fade * 0.45,
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFFE082),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallingLeaf({
    required int index,
    required _LeafSeed leaf,
    required double progress,
    required BoxConstraints constraints,
  }) {
    final sway = math.sin(progress * math.pi * 2) * leaf.sway;
    return Positioned(
      key: ValueKey('celebration-leaf-$index'),
      left: constraints.maxWidth * leaf.x + sway,
      top: -20 + progress * (constraints.maxHeight + 40),
      child: Opacity(
        opacity: 0.55 * math.sin(math.pi * progress).clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: sway / 40,
          child: JungleArt('leaf', width: leaf.size, height: leaf.size * 0.7),
        ),
      ),
    );
  }
}
