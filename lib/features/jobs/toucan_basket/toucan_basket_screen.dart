import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/audio_settings_service.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../core/utils/audio_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_motion.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../job_session.dart';

class ToucanBasketScreen extends StatefulWidget {
  const ToucanBasketScreen({super.key});

  @override
  State<ToucanBasketScreen> createState() => _ToucanBasketScreenState();
}

class _ToucanBasketScreenState extends State<ToucanBasketScreen>
    with JobSession, TickerProviderStateMixin {
  static const cream = Color(0xFFFFF6E3);
  static const wood = Color(0xFFB5773A);
  static const woodBorder = Color(0xFFC08A48);
  static const ink = Color(0xFF4A2E14);

  late FruitOrder order;
  final basket = <String>[];
  final trayKeys = {for (final fruit in fruits) fruit: GlobalKey()};
  final basketKey = GlobalKey();
  final trayStart = <String, Offset>{};
  final trayMoved = <String, bool>{};

  bool muted = false;
  bool basketHot = false;
  bool dropVisible = false;
  bool handVisible = true;
  int basketBounce = 0;
  int serveWiggle = 0;
  int toucanWiggle = 0;
  int bubbleSerial = 0;
  String? bubbleFruit;
  bool bubbleWrong = false;
  int bubbleDifference = 0;
  int? draggingIndex;

  OverlayEntry? ghostEntry;
  OverlayEntry? flightEntry;
  Timer? flightCleanupTimer;
  ValueNotifier<_GhostData?>? ghostNotifier;

  @override
  String get moduleId => RewardModuleIds.countObjects;

  @override
  String mission(BuildContext context) => 'Pack the fruit Toucan ordered.';

  @override
  String spokenMission(BuildContext context) => taskSentence;

  @override
  void setUpRound() {
    order = FruitOrder.create(random, level, round);
    basket.clear();
    handVisible = true;
    bubbleFruit = null;
  }

  @override
  void initState() {
    super.initState();
    AudioSettingsService.instance.loadSnapshot().then((snapshot) {
      if (!mounted) return;
      setState(() => muted = !snapshot.sfxEnabled);
      AudioService().setSfxEnabled(!muted);
    });
  }

  @override
  void dispose() {
    ghostEntry?.remove();
    final flight = flightEntry;
    if (flight != null) {
      flightEntry = null;
      flight.remove();
      flight.dispose();
    }
    flightCleanupTimer?.cancel();
    ghostNotifier?.dispose();
    super.dispose();
  }

  int count(String fruit) =>
      basket.where((candidate) => candidate == fruit).length;
  int get orderTotal =>
      order.wanted.values.fold(0, (total, amount) => total + amount);
  bool get isCorrect =>
      basket.length == orderTotal &&
      order.wanted.entries.every((entry) => count(entry.key) == entry.value);
  bool get isFull => basket.length >= 14;

  String fruitName(String fruit) => context.tr('jobs.fruits.$fruit');

  String fruitPlural(String fruit, int amount) {
    final name = fruitName(fruit);
    if (amount == 1) return name;
    if (fruit == 'papaya') return 'papayas';
    return '${name}s';
  }

  String get taskSentence =>
      'Pack ${order.wanted.entries.map((entry) => '${entry.value} ${fruitPlural(entry.key, entry.value)}').join(' and ')} in the basket';

  void speak(String text) {
    if (!muted) say(text);
  }

  void play(JungleSound sound) {
    if (!muted) sound.play();
  }

  void toggleMute() {
    setState(() => muted = !muted);
    unawaited(AudioSettingsService.instance.setSfxEnabled(!muted));
    AudioService().setSfxEnabled(!muted);
    if (muted) unawaited(voice.hush());
  }

  Rect? rectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Rect get dropZone {
    final rect = rectOf(basketKey) ?? Rect.zero;
    return Rect.fromLTRB(
      rect.left - 20,
      rect.top - 40,
      rect.right + 20,
      rect.bottom + 10,
    );
  }

  Offset trayCenter(String fruit) =>
      rectOf(trayKeys[fruit]!)?.center ?? Offset.zero;
  Offset get basketCenter => rectOf(basketKey)?.center ?? Offset.zero;

  void hideHand() {
    if (handVisible && mounted) setState(() => handVisible = false);
  }

  void bounceBasket() {
    if (mounted) setState(() => basketBounce++);
  }

  void showFull() {
    bounceBasket();
    play(JungleSound.tryAgain);
    speak('The basket is full!');
  }

  void showGhost(String fruit, Offset position) {
    ghostNotifier ??= ValueNotifier(_GhostData(fruit, position));
    ghostNotifier!.value = _GhostData(fruit, position);
    if (ghostEntry != null) return;
    ghostEntry = OverlayEntry(
      builder: (_) => ValueListenableBuilder<_GhostData?>(
        valueListenable: ghostNotifier!,
        builder: (_, ghost, __) {
          if (ghost == null) return const SizedBox.shrink();
          return Positioned(
            left: ghost.position.dx - 29,
            top: ghost.position.dy - 29,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: -10 * math.pi / 180,
                child: JungleArt(ghost.fruit, width: 58, height: 58),
              ),
            ),
          );
        },
      ),
    );
    Overlay.of(context).insert(ghostEntry!);
  }

  void moveGhost(Offset position) {
    final ghost = ghostNotifier?.value;
    if (ghost != null) {
      ghostNotifier!.value = _GhostData(ghost.fruit, position);
    }
  }

  void hideGhost() {
    ghostNotifier?.value = null;
    ghostEntry?.remove();
    ghostEntry = null;
  }

  void flyFruit(
    String fruit,
    Offset from,
    Offset to,
    VoidCallback done,
  ) {
    flightCleanupTimer?.cancel();
    flightCleanupTimer = null;
    final previousFlight = flightEntry;
    if (previousFlight != null) {
      flightEntry = null;
      previousFlight.remove();
      previousFlight.dispose();
    }
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _FlyingFruit(
        fruit: fruit,
        from: from,
        to: to,
        still: JungleMotion.still(context),
        onComplete: () => finishFlight(entry, done),
      ),
    );
    flightEntry = entry;
    Overlay.of(context).insert(entry);
    flightCleanupTimer = Timer(
      const Duration(milliseconds: 600),
      () => finishFlight(entry, done),
    );
  }

  void finishFlight(OverlayEntry entry, VoidCallback done) {
    if (!identical(flightEntry, entry)) return;
    flightEntry = null;
    flightCleanupTimer?.cancel();
    flightCleanupTimer = null;
    entry.remove();
    entry.dispose();
    done();
  }

  void addFruit(String fruit, {Offset? from, bool immediate = false}) {
    if (!open) return;
    if (isFull) {
      showFull();
      return;
    }
    hideHand();
    setState(() => bubbleFruit = null);
    if (immediate) {
      setState(() {
        basket.add(fruit);
        basketBounce++;
      });
      play(JungleSound.pop);
      speak('${count(fruit)}');
      if (isCorrect) {
        after(
            const Duration(milliseconds: 700), () => speak('Now press Serve!'));
      }
      return;
    }
    flyFruit(fruit, from ?? trayCenter(fruit), basketCenter, () {
      setState(() {
        basket.add(fruit);
        basketBounce++;
      });
      play(JungleSound.pop);
      speak('${count(fruit)}');
      if (isCorrect) {
        after(
            const Duration(milliseconds: 700), () => speak('Now press Serve!'));
      }
    });
  }

  void takeFruit(int index, {Offset? releasePoint}) {
    if (!open || index < 0 || index >= basket.length) return;
    final fruit = basket[index];
    setState(() {
      basket.removeAt(index);
      draggingIndex = null;
      basketHot = false;
      basketBounce++;
      bubbleFruit = null;
    });
    play(JungleSound.pop);
    speak('${count(fruit)}');
    flyFruit(fruit, releasePoint ?? basketCenter, trayCenter(fruit), () {});
  }

  void takeLast() {
    if (!open) return;
    if (basket.isEmpty) {
      setState(() => serveWiggle++);
      play(JungleSound.tryAgain);
      speak('The basket is empty!');
      return;
    }
    takeFruit(basket.length - 1);
  }

  void serve() {
    if (!open) return;
    if (basket.isEmpty) {
      setState(() {
        serveWiggle++;
        handVisible = true;
      });
      play(JungleSound.tryAgain);
      speak('First, put fruits in the basket!');
      return;
    }
    for (final fruit in order.offered) {
      if (!order.wanted.containsKey(fruit) && count(fruit) > 0) {
        setState(() {
          serveWiggle++;
          toucanWiggle++;
          bubbleSerial++;
          bubbleFruit = fruit;
          bubbleWrong = true;
        });
        play(JungleSound.tryAgain);
        speak(
            'No ${fruitPlural(fruit, count(fruit))}, please! Tap them to take them out.');
        after(const Duration(milliseconds: 2400), () {
          if (mounted) setState(() => bubbleFruit = null);
        });
        return;
      }
    }
    for (final entry in order.wanted.entries) {
      final have = count(entry.key);
      if (have != entry.value) {
        final difference = (entry.value - have).abs();
        setState(() {
          serveWiggle++;
          toucanWiggle++;
          bubbleSerial++;
          bubbleFruit = entry.key;
          bubbleWrong = false;
          bubbleDifference = difference;
        });
        play(JungleSound.tryAgain);
        if (have < entry.value) {
          speak(
              'Oops! Add $difference more ${fruitPlural(entry.key, difference)}.');
        } else {
          speak(
              'Too many! Take $difference ${fruitPlural(entry.key, difference)} out.');
        }
        after(const Duration(milliseconds: 2400), () {
          if (mounted) setState(() => bubbleFruit = null);
        });
        return;
      }
    }
    if (isCorrect) completeLevel();
  }

  void completeLevel() {
    solve(
      praise: jobText('praise'),
      item: basket.join(','),
    );
  }

  // Widget topBar() {
  //   final done = round + (busy ? 1 : 0);
  //   return SizedBox(
  //     height: 52,
  //     child: Row(
  //       children: [
  //         GestureDetector(
  //           onTap: () {
  //             if (context.canPop()) {
  //               context.pop();
  //             } else {
  //               context.go(AppRoutes.home);
  //             }
  //           },
  //           child: const _RoundButton(icon: Icons.arrow_back_rounded),
  //         ),
  //         Expanded(
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               for (var i = 0; i < rounds; i++)
  //                 Padding(
  //                   padding: const EdgeInsets.symmetric(horizontal: 4),
  //                   child: i == round
  //                       ? Container(
  //                           width: 34,
  //                           height: 34,
  //                           alignment: Alignment.center,
  //                           decoration: BoxDecoration(
  //                             color: cream,
  //                             shape: BoxShape.circle,
  //                             border: Border.all(
  //                               color: const Color(0xFF3E8E3A),
  //                               width: 2,
  //                             ),
  //                           ),
  //                           child: const Icon(
  //                             Icons.eco_rounded,
  //                             color: Color(0xFF5DB84F),
  //                             size: 30,
  //                           ),
  //                         )
  //                       : Icon(
  //                           Icons.eco_rounded,
  //                           color: i < done
  //                               ? const Color(0xFF3E8E3A)
  //                               : const Color(0xFFB5DDB1),
  //                           size: i < done ? 26 : 24,
  //                         ),
  //                 ),
  //             ],
  //           ),
  //         ),
  //         Semantics(
  //           button: true,
  //           label: muted ? 'Turn sound on' : 'Mute',
  //           child: GestureDetector(
  //             onTap: toggleMute,
  //             child: _RoundButton(
  //               icon:
  //                   muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget instructionBar() {
    final entries = order.wanted.entries.toList();
    return Container(
      height: 66,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: woodBorder, width: 3),
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Listen to the task',
            child: GestureDetector(
              onTap: () => speak(taskSentence),
              child: Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFF4CB944),
                  shape: BoxShape.circle,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFF2F8A2B), width: 4),
                  ),
                ),
                child: const Icon(
                  Icons.volume_up_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const Text(
                    'Pack',
                    style: TextStyle(
                      fontFamily: 'Baloo2',
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  for (var i = 0; i < entries.length; i++) ...[
                    const SizedBox(width: 4),
                    Text(
                      '${entries[i].value}',
                      style: const TextStyle(
                        fontFamily: 'Baloo2',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    JungleArt(entries[i].key, width: 30, height: 30),
                    if (i < entries.length - 1)
                      const Text(
                        '+',
                        style: TextStyle(
                          fontFamily: 'Baloo2',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4CB944),
                        ),
                      ),
                  ],
                  const Text(
                    ' in ',
                    style: TextStyle(
                      fontFamily: 'Baloo2',
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  const Icon(
                    Icons.shopping_basket_rounded,
                    size: 26,
                    color: wood,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget customerRow(bool still) {
    return SizedBox(
      height: 116,
      child: Row(
        children: [
          _Wiggle(
            trigger: toucanWiggle,
            still: still,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const SizedBox(
                  width: 98,
                  height: 116,
                  child: JungleArt('toucan', width: 98, height: 116),
                ),
                if (bubbleFruit != null)
                  Positioned(
                    left: 58,
                    top: -6,
                    child: _HintBubble(
                      fruit: bubbleFruit!,
                      wrong: bubbleWrong,
                      difference: bubbleDifference,
                      up: count(bubbleFruit!) <
                          (order.wanted[bubbleFruit!] ?? 0),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 96,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: cream,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: woodBorder, width: 3),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final entry in order.wanted.entries)
                        _OrderChip(
                          fruit: entry.key,
                          need: entry.value,
                          have: count(entry.key),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  left: -9,
                  top: 44,
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: cream,
                        border: Border(
                          left: BorderSide(color: woodBorder, width: 3),
                          bottom: BorderSide(color: woodBorder, width: 3),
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
    );
  }

  Widget fruitTrays() {
    final offered = order.offered;
    return SizedBox(
      height: 84,
      child: Row(
        children: [
          for (var i = 0; i < offered.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: fruitTray(offered[i])),
          ],
        ],
      ),
    );
  }

  Widget fruitTray(String fruit) {
    final isHint = handVisible && order.wanted.keys.first == fruit;
    return GestureDetector(
      key: trayKeys[fruit],
      behavior: HitTestBehavior.opaque,
      onTap: () => addFruit(fruit),
      onPanStart: (details) {
        trayStart[fruit] = details.globalPosition;
        trayMoved[fruit] = false;
      },
      onPanUpdate: (details) {
        final start = trayStart[fruit];
        if (start == null) return;
        if ((details.globalPosition - start).distance <= 8 &&
            trayMoved[fruit] != true) {
          return;
        }
        if (isFull) {
          showFull();
          trayMoved[fruit] = true;
          return;
        }
        if (trayMoved[fruit] != true) {
          trayMoved[fruit] = true;
          hideHand();
          showGhost(fruit, details.globalPosition);
          play(JungleSound.pop);
        } else {
          moveGhost(details.globalPosition);
        }
        setState(() {
          dropVisible = true;
          basketHot = dropZone.contains(details.globalPosition);
        });
      },
      onPanEnd: (details) {
        if (trayMoved[fruit] != true) return;
        final position = details.globalPosition;
        hideGhost();
        setState(() {
          dropVisible = false;
          basketHot = false;
        });
        if (dropZone.contains(position)) {
          addFruit(fruit, from: position, immediate: true);
        } else {
          flyFruit(fruit, position, trayCenter(fruit), () {});
        }
        trayMoved[fruit] = false;
      },
      child: Semantics(
        button: true,
        label: 'Add one ${fruitName(fruit)}',
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 48,
              child: const FittedBox(
                fit: BoxFit.fill,
                child: JungleArt('leaf', width: 160, height: 120),
              ),
            ),
            Positioned(
              left: 14,
              bottom: 14,
              child: JungleArt(fruit, width: 38, height: 38),
            ),
            Positioned(
              left: 48,
              bottom: 16,
              child: JungleArt(fruit, width: 38, height: 38),
            ),
            Positioned(
              left: 31,
              bottom: 34,
              child: JungleArt(fruit, width: 38, height: 38),
            ),
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cream,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF3E8E3A),
                    width: 2,
                  ),
                ),
                child: const Icon(Icons.add_rounded, size: 17, color: ink),
              ),
            ),
            if (isHint)
              Positioned(
                left: 38,
                bottom: -38,
                child: _HandHint(),
              ),
          ],
        ),
      ),
    );
  }

  Widget basketArea() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: 190,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: 12,
              bottom: 0,
              child: Semantics(
                button: true,
                label: 'Basket. Tap to take a fruit out',
                child: GestureDetector(
                  key: basketKey,
                  onTap: takeLast,
                  child: _Basket(
                    basket: basket,
                    bounceKey: basketBounce,
                    dropVisible: dropVisible,
                    draggingIndex: draggingIndex,
                    onFruitTap: (index) => takeFruit(index),
                    onFruitPanStart: (index, position) {
                      setState(() => draggingIndex = index);
                      showGhost(basket[index], position);
                    },
                    onFruitPanUpdate: (_, position) {
                      moveGhost(position);
                      setState(() => basketHot = dropZone.contains(position));
                    },
                    onFruitPanEnd: (index, position) {
                      hideGhost();
                      if (dropZone.contains(position)) {
                        setState(() {
                          draggingIndex = null;
                          basketHot = false;
                        });
                        bounceBasket();
                      } else {
                        takeFruit(index, releasePoint: position);
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget serveButton(bool still) {
    final ready = isCorrect;
    final fill =
        ready ? 0.0 : math.min(1.0, basket.length / math.max(1, orderTotal));
    final button = _Wiggle(
      trigger: serveWiggle,
      still: still,
      child: Semantics(
        button: true,
        label: 'Serve the basket to the toucan',
        child: GestureDetector(
          onTap: serve,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            height: 78,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: ready ? const Color(0xFF43A83A) : cream,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color:
                    ready ? const Color(0xFF2B7A25) : const Color(0xFFB5773A),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      ready ? const Color(0xFF2B7A25) : const Color(0xFFB5773A),
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (!ready)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      width: MediaQuery.sizeOf(context).width * fill,
                      decoration: const BoxDecoration(
                        color: Color(0xFFCDEBC0),
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(23),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 10, 8),
                  child: Row(
                    children: [
                      Text(
                        'Serve',
                        style: TextStyle(
                          fontFamily: 'Baloo2',
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: ready ? Colors.white : ink,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ready ? Colors.white : wood,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shopping_basket_rounded,
                          color: ready ? const Color(0xFF4CB944) : Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: wood,
                        size: 24,
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 48,
                        height: 48,
                        clipBehavior: Clip.antiAlias,
                        decoration: const BoxDecoration(
                          color: Color(0xFF2B3A5C),
                          shape: BoxShape.circle,
                        ),
                        child: const JungleArt(
                          'toucan',
                          width: 48,
                          height: 48,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return ready && !still ? _ServePulse(child: button) : button;
  }

  @override
  Widget build(BuildContext context) {
    final still = JungleMotion.still(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        JobFrame(
          session: this,
          scene: JungleScene.canopy,
          ambient: false,
          showSpeechRow: false,
          stage: (context, size) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                instructionBar(),
                const SizedBox(height: 10),
                customerRow(still),
                const SizedBox(height: 6),
                fruitTrays(),
                Expanded(child: basketArea()),
              ],
            ),
          ),
          actions: [serveButton(still)],
        ),
      ],
    );
  }
}

class _GhostData {
  const _GhostData(this.fruit, this.position);
  final String fruit;
  final Offset position;
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF6E3),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFC08A48), width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFFC08A48),
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 26,
          color: const Color(0xFF4A2E14),
        ),
      );
}

class _OrderChip extends StatelessWidget {
  const _OrderChip({
    required this.fruit,
    required this.need,
    required this.have,
  });
  final String fruit;
  final int need;
  final int have;

  @override
  Widget build(BuildContext context) {
    final color = fruit == 'banana'
        ? const Color(0xFFF9C93C)
        : fruit == 'mango'
            ? const Color(0xFFF7943B)
            : const Color(0xFFEF7E5E);
    final shade = fruit == 'banana'
        ? const Color(0xFFD99A1E)
        : fruit == 'mango'
            ? const Color(0xFFD46A20)
            : const Color(0xFFC85A3C);
    final dots = math.max(need, have);
    return SizedBox(
      width: 96,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$need',
                    style: const TextStyle(
                      fontFamily: 'Baloo2',
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4A2E14),
                      height: 1,
                    ),
                  ),
                  JungleArt(fruit, width: 42, height: 42),
                ],
              ),
              const SizedBox(height: 3),
              Wrap(
                spacing: 3,
                runSpacing: 3,
                children: [
                  for (var i = 0; i < dots; i++)
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < have
                            ? (i < need ? color : const Color(0xFFE24B4A))
                            : Colors.white,
                        border: Border.all(
                          color: i < have && i < need
                              ? shade
                              : const Color(0xFFD9BF95),
                          width: 2,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (have == need)
            const Positioned(
              right: 0,
              top: 0,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: Color(0xFF4CB944),
                child: Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HintBubble extends StatelessWidget {
  const _HintBubble({
    required this.fruit,
    required this.wrong,
    required this.difference,
    required this.up,
  });
  final String fruit;
  final bool wrong;
  final int difference;
  final bool up;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 200),
        tween: Tween(begin: 0, end: 1),
        builder: (_, scale, child) => Transform.scale(
          scale: scale,
          alignment: Alignment.bottomLeft,
          child: child,
        ),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFC08A48), width: 3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              JungleArt(fruit, width: 30, height: 30),
              const SizedBox(width: 4),
              Icon(
                wrong
                    ? Icons.close_rounded
                    : up
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                color:
                    wrong ? const Color(0xFFE24B4A) : const Color(0xFF3E8E3A),
                size: 22,
              ),
              if (!wrong)
                Text(
                  '$difference',
                  style: const TextStyle(
                    fontFamily: 'Baloo2',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4A2E14),
                  ),
                ),
            ],
          ),
        ),
      );
}

class _HandHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (JungleMotion.still(context)) {
      return const Icon(
        Icons.front_hand_rounded,
        color: Color(0xFF4A2E14),
        size: 40,
      );
    }
    return const _HandBob();
  }
}

class _HandBob extends StatefulWidget {
  const _HandBob();

  @override
  State<_HandBob> createState() => _HandBobState();
}

class _HandBobState extends State<_HandBob>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, -10 * controller.value),
          child: Transform.rotate(
            angle: -12 * math.pi / 180,
            child: child,
          ),
        ),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            Icons.front_hand_rounded,
            color: Color(0xFF4A2E14),
            size: 40,
          ),
        ),
      );
}

class _FlyingFruit extends StatefulWidget {
  const _FlyingFruit({
    required this.fruit,
    required this.from,
    required this.to,
    required this.still,
    required this.onComplete,
  });
  final String fruit;
  final Offset from;
  final Offset to;
  final bool still;
  final VoidCallback onComplete;

  @override
  State<_FlyingFruit> createState() => _FlyingFruitState();
}

class _FlyingFruitState extends State<_FlyingFruit>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );

  @override
  void initState() {
    super.initState();
    if (widget.still) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onComplete());
    } else {
      controller.forward().whenComplete(widget.onComplete);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.still) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: controller,
      builder: (_, child) {
        final t = Curves.easeInOut.transform(controller.value);
        final mid = Offset(
          (widget.from.dx + widget.to.dx) / 2,
          math.min(widget.from.dy, widget.to.dy) - 70,
        );
        final u = 1 - t;
        final position = Offset(
          u * u * widget.from.dx + 2 * u * t * mid.dx + t * t * widget.to.dx,
          u * u * widget.from.dy + 2 * u * t * mid.dy + t * t * widget.to.dy,
        );
        final scale = t < 0.5 ? 1 + 0.35 * math.sin(t * 2 * math.pi) : 0.95;
        final rotation = ((1 - t) * -25 + t * 10) * math.pi / 180;
        return Positioned(
          left: position.dx - 22,
          top: position.dy - 22,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: rotation,
              child: Transform.scale(
                scale: scale,
                child: JungleArt(widget.fruit, width: 44, height: 44),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Basket extends StatelessWidget {
  const _Basket({
    required this.basket,
    required this.bounceKey,
    required this.dropVisible,
    required this.draggingIndex,
    required this.onFruitTap,
    required this.onFruitPanStart,
    required this.onFruitPanUpdate,
    required this.onFruitPanEnd,
  });
  final List<String> basket;
  final int bounceKey;
  final bool dropVisible;
  final int? draggingIndex;
  final ValueChanged<int> onFruitTap;
  final void Function(int, Offset) onFruitPanStart;
  final void Function(int, Offset) onFruitPanUpdate;
  final void Function(int, Offset) onFruitPanEnd;

  @override
  Widget build(BuildContext context) => _Bounce(
        trigger: bounceKey,
        child: SizedBox(
          width: 280,
          height: 190,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const JungleArt('basket', width: 280, height: 190),
              Positioned(
                left: 36,
                width: 208,
                bottom: 82,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  verticalDirection: VerticalDirection.up,
                  children: [
                    for (var i = basket.length - 1; i >= 0; i--)
                      if (i != draggingIndex)
                        GestureDetector(
                          onTap: () => onFruitTap(i),
                          onPanStart: (details) =>
                              onFruitPanStart(i, details.globalPosition),
                          onPanUpdate: (details) =>
                              onFruitPanUpdate(i, details.globalPosition),
                          onPanEnd: (details) =>
                              onFruitPanEnd(i, details.globalPosition),
                          child: JungleArt(
                            basket[i],
                            width: 48,
                            height: 48,
                          ),
                        ),
                  ],
                ),
              ),
              Positioned(
                left: 116,
                top: -58,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: dropVisible ? 1 : 0,
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4CB944),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_downward_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 40,
                bottom: 22,
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF6E3),
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(color: Color(0xFF8A5A2B), width: 3),
                    ),
                  ),
                  child: Text(
                    '${basket.length}',
                    style: const TextStyle(
                      fontFamily: 'Baloo2',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4A2E14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Bounce extends StatefulWidget {
  const _Bounce({required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  State<_Bounce> createState() => _BounceState();
}

class _BounceState extends State<_Bounce> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  int last = 0;

  @override
  void didUpdateWidget(covariant _Bounce oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != last) {
      last = widget.trigger;
      if (!JungleMotion.still(context)) controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (JungleMotion.still(context)) return widget.child;
    return AnimatedBuilder(
      animation: controller,
      builder: (_, child) {
        final t = controller.value;
        final sx = t < 0.25
            ? 1 + t * 0.28
            : t < 0.55
                ? 1.07 - (t - 0.25) * 0.33
                : 1 + (1 - t) * 0.04;
        return Transform.scale(
          scaleX: sx,
          scaleY: 2 - sx,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _ServePulse extends StatefulWidget {
  const _ServePulse({required this.child});
  final Widget child;

  @override
  State<_ServePulse> createState() => _ServePulseState();
}

class _ServePulseState extends State<_ServePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller,
        builder: (_, child) => Transform.scale(
          scale: 1 + 0.035 * controller.value,
          child: child,
        ),
        child: widget.child,
      );
}

class _Wiggle extends StatefulWidget {
  const _Wiggle({
    required this.trigger,
    required this.still,
    required this.child,
  });
  final int trigger;
  final bool still;
  final Widget child;

  @override
  State<_Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<_Wiggle> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  int last = 0;

  @override
  void didUpdateWidget(covariant _Wiggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != last) {
      last = widget.trigger;
      if (!widget.still) controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.still) return widget.child;
    return AnimatedBuilder(
      animation: controller,
      builder: (_, child) => Transform.translate(
        offset: Offset(
          math.sin(controller.value * math.pi * 5) * (1 - controller.value) * 8,
          0,
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}
