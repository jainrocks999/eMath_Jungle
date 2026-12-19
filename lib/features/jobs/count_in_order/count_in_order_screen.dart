import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_motion.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_session.dart';

/// Learning: meet each number 0 to 30 with real-life things to count, then
/// find the number that matches the quantity.
class CountInOrderScreen extends StatefulWidget {
  const CountInOrderScreen({super.key});

  @override
  State<CountInOrderScreen> createState() => _CountInOrderScreenState();
}

class _CountInOrderScreenState extends State<CountInOrderScreen>
    with JobSession {
  static const List<List<int>> _chunks = [
    [0, 1, 2, 3, 4, 5],
    [6, 7, 8, 9, 10, 11],
    [12, 13, 14, 15, 16, 17],
    [18, 19, 20, 21, 22, 23],
    [24, 25, 26, 27, 28, 29, 30],
  ];

  /// Everyday things children know, shown as quantity groups.
  static const List<String> _itemEmojis = [
    '🍎',
    '🍌',
    '🐟',
    '⭐',
    '🍪',
    '🎈',
    '🌸',
    '🐞',
    '🥚',
    '🐥',
    '🍇',
    '🚗',
    '🧸',
    '🍓',
    '🦋',
    '🐝',
    '🌼',
    '🥭',
    '🍊',
    '🐸',
    '🐜',
    '🌱',
    '🐦',
    '🍄',
    '🪶',
    '🐌',
    '🐢',
    '🥕',
    '🌽',
    '🍉',
    '🐚',
  ];

  List<int> _chunk = _chunks.first;
  int _index = 0;
  List<int> _choices = const [];
  String _itemEmoji = _itemEmojis.first;

  bool _inIntro = true;
  bool _solved = false;
  int _revealed = 0;
  int _numberToken = 0;
  int _wrongChoice = -1;
  int _wrongTick = 0;

  @override
  String get moduleId => RewardModuleIds.countInOrder;

  @override
  int get rounds => _chunks.length;

  int get _target => _chunk[_index];

  @override
  void setUpRound() {
    _chunk = _chunks[round];
    _index = 0;
    _prepareNumber();
  }

  void _prepareNumber() {
    _numberToken++;
    _inIntro = true;
    _solved = false;
    _revealed = 0;
    _wrongChoice = -1;
    _itemEmoji = _itemEmojis[(_target * 3 + round) % _itemEmojis.length];
    _makeChoices();
    _scheduleRevealPops();
  }

  void _scheduleRevealPops() {
    if (_target <= 0) return;
    final token = _numberToken;
    // Soft, gently rising pops as the objects pop in, one at a time.
    // Kept sparse so it stays calm even for the big quantities.
    final pops = _target < 8 ? _target : 8;
    for (var i = 0; i < pops; i++) {
      final delay = Duration(milliseconds: 140 + i * 150);
      final rate = 1.0 + (i / (pops > 1 ? pops - 1 : 1)) * 0.3;
      after(delay, () {
        if (!mounted || token != _numberToken || !_inIntro) return;
        JungleSound.pop.play(volume: 0.3, rate: rate);
      });
    }
  }

  double _popRate(int count) =>
      1.0 + ((count - 1) / (_target > 1 ? _target - 1 : 1)) * 0.3;

  void _countItem(int index) {
    if (!open || _target == 0) return;
    final count = index + 1;
    // The tap says the count number, with a pop that rises with the count.
    JungleSound.pop.play(rate: _popRate(count));
    if (count <= _revealed) {
      // Already counted: repeat this number.
      say(_word(count));
      return;
    }
    // Tap any uncounted item to count the next one in order.
    final next = _revealed + 1;
    setState(() => _revealed = next);
    say(_word(next));
  }

  void _makeChoices() {
    final options = <int>{_target};
    final pool = <int>[
      for (var n = _target - 3; n <= _target + 3; n++)
        if (n >= 0 && n <= 30 && n != _target) n,
    ]..shuffle(random);
    for (final n in pool) {
      if (options.length >= 4) break;
      options.add(n);
    }
    var n = 0;
    while (options.length < 4) {
      if (n != _target) options.add(n);
      n++;
    }
    _choices = options.toList()..shuffle(random);
  }

  String _word(int number) => AppLocalization.numberWord(context, number);

  String _introSpeech() {
    final word = _word(_target);
    final roundStart = (_index == 0 && round == 0)
        ? jobText('round_start_first', {
            'round': '${round + 1}',
            'from': '${_chunk.first}',
            'to': '${_chunk.last}',
          })
        : '';
    final intro = _target == 0
        ? jobText('intro_zero')
        : jobText('intro', {
            'number': '$_target',
            'word': word,
            'count': [for (var i = 1; i <= _target; i++) _word(i)].join(', '),
          });
    return roundStart.isEmpty ? intro : '$roundStart $intro';
  }

  @override
  String mission(BuildContext context) => jobText('mission', {
        'round': '${round + 1}',
        'from': '${_chunk.first}',
        'to': '${_chunk.last}',
      });

  @override
  String spokenMission(BuildContext context) => jobText('quiz_spoken', {
        'round': '${round + 1}',
        'from': '${_chunk.first}',
        'to': '${_chunk.last}',
      });

  @override
  void announce() {
    if (_inIntro) {
      say(_introSpeech());
    } else {
      super.announce();
    }
  }

  void _hear() {
    if (!open) return;
    say(_inIntro ? _introSpeech() : jobText('quiz_spoken'));
  }

  void _beginQuiz() {
    if (!open || !_inIntro) return;
    setState(() {
      _inIntro = false;
      _revealed = _target;
      _solved = false;
      note = null;
    });
    announce();
  }

  void _pick(int number) {
    if (!open || _solved || _inIntro) return;
    if (number == _target) {
      JungleSound.right.play();
      tracker.finish('$_target');
      final word = _word(_target);
      final praise = jobText('praise', {'number': '$_target', 'word': word});
      setState(() {
        _solved = true;
        _wrongChoice = -1;
        note = praise;
        noteKind = JobNoteKind.praise;
      });
      say(praise);
      after(const Duration(milliseconds: 1300), () {
        if (!mounted || finished || busy) return;
        _nextNumber();
      });
    } else {
      setState(() {
        _wrongChoice = number;
        _wrongTick++;
      });
      miss(jobText('try_again', {'number': '$number'}));
      final token = _numberToken;
      final tick = _wrongTick;
      after(const Duration(milliseconds: 1000), () {
        if (!mounted || token != _numberToken || tick != _wrongTick) return;
        setState(() => _wrongChoice = -1);
      });
    }
  }

  void _nextNumber() {
    if (_index + 1 >= _chunk.length) {
      final isLast = round + 1 >= rounds;
      final praise = isLast
          ? jobText('all_done')
          : jobText('round_done', {
              'round': '${round + 1}',
              'next': '${round + 2}',
              'from': '${_chunks[round + 1].first}',
              'to': '${_chunks[round + 1].last}',
            });
      solve(praise: praise, item: null);
      return;
    }
    setState(() {
      _index++;
      note = null;
      _prepareNumber();
    });
    tracker.start();
    announce();
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.garden,
      stage: _buildStage,
      actions: [
        if (_inIntro)
          PlankButton(
            icon: Icons.arrow_forward_rounded,
            label: jobText('find_number'),
            onTap: open ? _beginQuiz : null,
          ),
      ],
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final mid = size.width / 2;
    final showNumber = _inIntro || _solved;
    const headerH = 96.0;
    const qTop = 156.0;
    final qBottom = size.height - 118.0;

    return Stack(
      children: [
        StageItem(
          center: Offset(mid, 24),
          width: mathMin(260, size.width - 30),
          height: 34,
          child: Center(
            child: PaperCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                jobText('round_label', {
                  'round': '${round + 1}',
                  'total': '$rounds',
                  'from': '${_chunk.first}',
                  'to': '${_chunk.last}',
                }),
                style:
                    AppTypography.bodyStrong.copyWith(color: AppColors.primary),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        StageItem(
          center: Offset(mid, 52 + headerH / 2),
          width: mathMin(300, size.width - 30),
          height: headerH,
          child: AnimatedSwitcher(
            duration: JungleMotion.pop,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              if (JungleMotion.still(context)) return child;
              return ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1.0).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: showNumber
                ? PaperCard(
                    key: ValueKey('number-$_numberToken-$_solved'),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TweenAnimationBuilder<double>(
                          key: ValueKey('num-$_numberToken'),
                          tween: Tween(begin: 1.0, end: 0.0),
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutBack,
                          builder: (context, value, child) {
                            final angle = JungleMotion.still(context)
                                ? 0.0
                                : value * (math.pi / 2);
                            return Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(angle),
                              child: child,
                            );
                          },
                          child: Text(
                            '$_target',
                            style: AppTypography.hero.copyWith(
                              fontSize: 58,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            _word(_target),
                            style: AppTypography.h2,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        if (_solved) ...[
                          const SizedBox(width: 8),
                          PopIn(
                            key: ValueKey('ok-$_numberToken'),
                            child: const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF5A9A2A),
                              size: 32,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                : PaperCard(
                    key: const ValueKey('quiz-prompt'),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Center(
                      child: Text(
                        jobText('quiz_prompt'),
                        style: AppTypography.h2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
          ),
        ),
        StageItem(
          center: Offset(mid, (qTop + qBottom) / 2),
          width: size.width - 30,
          height: qBottom - qTop,
          child: _buildQuantity(),
        ),
        if (!_inIntro)
          for (var i = 0; i < _choices.length; i++)
            StageItem(
              center: Offset(
                mid +
                    (i - (_choices.length - 1) / 2) *
                        mathMin(88.0, (size.width - 16) / 4),
                size.height - 58,
              ),
              width: mathMin(88.0, (size.width - 16) / 4) - 10,
              height: mathMin(88.0, (size.width - 16) / 4) - 10,
              child: PopIn(
                delay: Duration(milliseconds: 70 * i),
                child: _ChoiceCard(
                  number: _choices[i],
                  onTap: () => _pick(_choices[i]),
                  state: _solved && _choices[i] == _target
                      ? _ChoiceState.right
                      : (_wrongChoice == _choices[i]
                          ? _ChoiceState.wrong
                          : _ChoiceState.idle),
                  wrongTick: _wrongTick,
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildQuantity() {
    if (_target == 0) {
      return Center(
        child: PopIn(
          key: ValueKey('zero-$_numberToken'),
          child: Container(
            width: 150,
            height: 110,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.plankDark.withValues(alpha: 0.45),
                width: 2.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🧺', style: TextStyle(fontSize: 42)),
                const SizedBox(height: 2),
                Text(jobText('zero_nothing'), style: AppTypography.bodyStrong),
              ],
            ),
          ),
        ),
      );
    }

    final cols = _target <= 3 ? _target : (_target <= 12 ? 4 : 6);
    final rows = (_target / cols).ceil();
    const qW = 330.0;
    const qH = 170.0;
    final cellW = mathMin(64.0, qW / cols);
    final cellH = mathMin(64.0, qH / rows);
    final iconSize = mathMin(cellW, cellH) * 0.78;
    final gridW = cols * cellW;
    final gridH = rows * cellH;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final left = (w - gridW) / 2;
        final top = (h - gridH) / 2;
        return Stack(
          children: [
            for (var i = 0; i < _target; i++)
              Positioned(
                left: left + (i % cols) * cellW + (cellW - iconSize) / 2,
                top: top + (i ~/ cols) * cellH + (cellH - iconSize) / 2,
                width: iconSize,
                height: iconSize,
                child: PopIn(
                  key: ValueKey('q-$_numberToken-$i'),
                  delay: Duration(milliseconds: 80 * i),
                  child: Semantics(
                    button: true,
                    label: '${i + 1}',
                    excludeSemantics: true,
                    onTap: () => _countItem(i),
                    child: HopOnTap(
                      onTap: () => _countItem(i),
                      child: AnimatedOpacity(
                        opacity: i < _revealed ? 1 : 0.28,
                        duration: const Duration(milliseconds: 180),
                        child: AnimatedScale(
                          scale: i < _revealed ? 1 : 0.9,
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutBack,
                          child: Center(
                            child: Text(
                              _itemEmoji,
                              style: TextStyle(fontSize: iconSize * 0.82),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  double mathMin(double a, double b) => a < b ? a : b;
}

enum _ChoiceState { idle, right, wrong }

class _ChoiceCard extends StatefulWidget {
  const _ChoiceCard({
    required this.number,
    required this.onTap,
    required this.state,
    required this.wrongTick,
  });
  final int number;
  final VoidCallback onTap;
  final _ChoiceState state;
  final int wrongTick;

  @override
  State<_ChoiceCard> createState() => _ChoiceCardState();
}

class _ChoiceCardState extends State<_ChoiceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wobble = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(covariant _ChoiceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == _ChoiceState.wrong &&
        widget.wrongTick != oldWidget.wrongTick &&
        !JungleMotion.still(context)) {
      _wobble.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _wobble.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final right = widget.state == _ChoiceState.right;
    final wrong = widget.state == _ChoiceState.wrong;
    final still = JungleMotion.still(context);

    return AnimatedBuilder(
      animation: _wobble,
      builder: (context, child) {
        final t = _wobble.value;
        final shake =
            wrong && !still ? math.sin(t * math.pi * 6) * (1 - t) * 6 : 0.0;
        return Transform.translate(
          offset: Offset(shake, 0),
          child: child,
        );
      },
      child: AnimatedScale(
        scale: right && !still ? 1.12 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: wrong ? 0.55 : 1.0,
          duration: const Duration(milliseconds: 180),
          child: Semantics(
            button: true,
            label: '${widget.number}',
            excludeSemantics: true,
            onTap: widget.onTap,
            child: Squishy(
              onTap: widget.onTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    decoration: BoxDecoration(
                      color: right ? const Color(0xFFF3FBEA) : AppColors.paper,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: right
                            ? const Color(0xFF5A9A2A)
                            : AppColors.plankDark,
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: right
                              ? const Color(0x665A9A2A)
                              : const Color(0x14000000),
                          blurRadius: right ? 14 : 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: FittedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            '${widget.number}',
                            style: AppTypography.numeral.copyWith(fontSize: 34),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (right)
                    const Positioned(
                      right: -8,
                      top: -10,
                      child: SparkleBurst(size: 44, particleCount: 6),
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
