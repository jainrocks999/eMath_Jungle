import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:emath_app/features/jobs/firefly_lantern/firefly_lantern_widgets.dart';
import 'package:emath_app/features/jobs/firefly_lantern/widgets/lantern_close_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  final baloo = FontLoader('Baloo2');
  for (final weight in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
    baloo.addFont(rootBundle.load('assets/fonts/Baloo2-$weight.ttf'));
  }
  await baloo.load();
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    final icons = File(
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
      await loader.load();
    }
  }
}

Future<void> _pumpLocalized(
  WidgetTester tester, {
  required Widget child,
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
  addTearDown(tester.view.reset);

  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('hi')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        useOnlyLangCode: true,
        saveLocale: false,
        child: Builder(
          builder: (context) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: ThemeData(fontFamily: 'Baloo2'),
            home: Scaffold(body: child),
          ),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await tester.pump();
    }
  });
  await tester.pump();
}

class _Harness extends StatefulWidget {
  const _Harness();
  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  int caught = 0;
  static const int maxInside = 20;

  void _catch() {
    if (caught >= maxInside) return;
    setState(() => caught++);
  }

  void _letGo() {
    if (caught == 0) return;
    setState(() => caught--);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 390,
      height: 700,
      child: Stack(
        children: [
          Positioned(
            left: 20,
            top: 300,
            child: LanternDropZone(
              count: caught,
              maxCount: maxInside,
              canAccept: caught < maxInside,
              onAccept: (_) => _catch(),
              onLetGo: _letGo,
              letGoLabel: 'Let one go',
              shakeCount: 0,
              width: 180,
              height: 220,
            ),
          ),
          Positioned(
            left: 260,
            top: 340,
            child: CountCard(count: caught, width: 100),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: FireflySky(
              skySize: const Size(390, 260),
              enabled: true,
              canCatch: caught < maxInside,
              onCatch: _catch,
              catchLabel: 'Catch a firefly',
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _tapFirefly(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Catch a firefly').first,
      warnIfMissed: false);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _dragFireflyTo(WidgetTester tester, Offset target) async {
  final start =
      tester.getCenter(find.bySemanticsLabel('Catch a firefly').first);
  final gesture = await tester.startGesture(start);
  await tester.pump(const Duration(milliseconds: 100));
  await gesture.moveTo(target);
  await tester.pump(const Duration(milliseconds: 100));
  await gesture.up();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await _loadFonts();
  });

  group('lanternSlotOrder', () {
    test('fills bottom row left to right, then up', () {
      expect(lanternSlotOrder(0, 0), 0);
      expect(lanternSlotOrder(0, 4), 4);
      expect(lanternSlotOrder(1, 0), 5);
      expect(lanternSlotOrder(3, 4), 19);
    });
  });

  group('Firefly drag/drop widgets', () {
    testWidgets('tap a firefly increments count by 1', (tester) async {
      await _pumpLocalized(tester, child: const _Harness());
      expect(find.text('0'), findsOneWidget);
      await _tapFirefly(tester);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('drag firefly into lantern increments count by 1',
        (tester) async {
      await _pumpLocalized(tester, child: const _Harness());
      expect(find.text('0'), findsOneWidget);
      final lanternCenter =
          tester.getCenter(find.bySemanticsLabel('Let one go'));
      await _dragFireflyTo(tester, lanternCenter);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('fireflies have forgiving 72x72 hit targets', (tester) async {
      await _pumpLocalized(tester, child: const _Harness());
      final bigTargets = find.descendant(
        of: find.byType(Draggable<int>),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.width == 72 && widget.height == 72,
        ),
      );
      expect(find.byType(Draggable<int>), findsNWidgets(6));
      expect(bigTargets, findsNWidgets(6));
    });

    testWidgets('only one firefly can be dragged at a time', (tester) async {
      await _pumpLocalized(tester, child: const _Harness());
      List<Draggable<int>> draggables() => tester
          .widgetList<Draggable<int>>(
            find.byType(Draggable<int>),
          )
          .toList();
      expect(draggables().every((d) => d.maxSimultaneousDrags == 1), isTrue);

      final start =
          tester.getCenter(find.bySemanticsLabel('Catch a firefly').first);
      final gesture = await tester.startGesture(start);
      await gesture.moveTo(start + const Offset(40, 40));
      await tester.pump(const Duration(milliseconds: 100));
      final active = draggables();
      expect(active.where((d) => d.maxSimultaneousDrags == 1).length, 1);
      expect(active.where((d) => d.maxSimultaneousDrags == 0).length, 5);
      await gesture.up();
      await tester.pump();
    });

    testWidgets('near-miss drop into lantern padding still counts',
        (tester) async {
      await _pumpLocalized(tester, child: const _Harness());
      expect(find.text('0'), findsOneWidget);
      final lanternCenter =
          tester.getCenter(find.bySemanticsLabel('Let one go'));
      // 9 px past the visual edge, still inside the 18 px forgiving margin.
      await _dragFireflyTo(
        tester,
        lanternCenter + const Offset(180 / 2 + 9, 0),
      );
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('drag firefly outside lantern does not change count',
        (tester) async {
      await _pumpLocalized(tester, child: const _Harness());
      expect(find.text('0'), findsOneWidget);
      final start =
          tester.getCenter(find.bySemanticsLabel('Catch a firefly').first);
      await _dragFireflyTo(tester, Offset(start.dx, start.dy - 160));
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('tap lantern at 0 does nothing, after catches goes down',
        (tester) async {
      await _pumpLocalized(tester, child: const _Harness());
      expect(find.text('0'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Let one go'),
          warnIfMissed: false);
      await tester.pump();
      expect(find.text('0'), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        await _tapFirefly(tester);
      }
      expect(find.text('3'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Let one go'),
          warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('at 20 fireflies a further drop is rejected', (tester) async {
      await _pumpLocalized(tester, child: const _Harness());
      for (var i = 0; i < 20; i++) {
        await _tapFirefly(tester);
      }
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('20'), findsOneWidget);

      // no draggable fireflies when full
      expect(find.byType(Draggable<int>), findsNothing);

      // count stays 20
      expect(find.text('20'), findsOneWidget);
    });
  });

  group('LanternCloseButton', () {
    Widget button({
      required VoidCallback onTap,
      bool locked = false,
      int round = 0,
      int wrongCount = 0,
      int count = 1,
    }) {
      return LanternCloseButton(
        label: 'Close lantern',
        onTap: onTap,
        locked: locked,
        round: round,
        wrongCount: wrongCount,
        count: count,
      );
    }

    testWidgets('tap calls close once and shows closed state', (tester) async {
      var taps = 0;
      await _pumpLocalized(
        tester,
        child: Center(child: button(onTap: () => taps++)),
      );
      await tester.tap(find.byType(LanternCloseButton), warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(taps, 1);
      expect(find.byKey(const ValueKey(true)), findsOneWidget);
    });

    testWidgets('ignores taps while locked', (tester) async {
      var taps = 0;
      await _pumpLocalized(
        tester,
        child: Center(child: button(onTap: () => taps++, locked: true)),
      );
      await tester.tap(find.byType(LanternCloseButton), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('wrong count reopens after delay', (tester) async {
      await _pumpLocalized(
        tester,
        child: Center(
          child: button(onTap: () {}, wrongCount: 0, count: 3),
        ),
      );
      // Closed right after tap.
      await tester.tap(find.byType(LanternCloseButton), warnIfMissed: false);
      await tester.pump();
      expect(find.byKey(const ValueKey(true)), findsOneWidget);

      // Simulating wrong count update from parent.
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('hi')],
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          startLocale: const Locale('en'),
          useOnlyLangCode: true,
          saveLocale: false,
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: Scaffold(
                body: Center(
                    child: button(onTap: () {}, wrongCount: 1, count: 3)),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.byKey(const ValueKey(false)), findsOneWidget);
    });
  });
}
