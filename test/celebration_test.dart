import 'package:easy_localization/easy_localization.dart';
import 'package:emath_app/core/utils/audio_service.dart';
import 'package:emath_app/features/jobs/celebration/celebration_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpPanel(
  WidgetTester tester, {
  required int seeds,
  required List<Widget> buttons,
  bool reduceMotion = false,
  Key? panelKey,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);

  final panel = CelebrationPanel(
    key: panelKey,
    title: 'Great job!',
    subtitle: 'The fireflies are safe in the lantern!',
    seedsEarned: seeds,
    hero: const Icon(Icons.bug_report, size: 104),
    buttons: buttons,
    backdrop: CelebrationBackdrop.lantern,
    mascotLabel: 'Cheer for me',
  );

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
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: reduceMotion
                      ? MediaQuery(
                          data: MediaQuery.of(context)
                              .copyWith(disableAnimations: true),
                          child: panel,
                        )
                      : panel,
                ),
              ),
            ),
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

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({
      'audio_settings_sfx_enabled': false,
    });
    await EasyLocalization.ensureInitialized();
  });

  group('celebration timing helpers', () {
    test('seed pops start in order, 360 ms apart', () {
      expect(celebrationSeedStartMs(0), 1900);
      expect(celebrationSeedStartMs(1), 2260);
      expect(celebrationSeedStartMs(2), 2620);
      expect(celebrationSeedStartMs(3), 2980);
    });

    test('last seed drives the earned label and button delays', () {
      expect(celebrationLastSeedMs(0), 1900);
      expect(celebrationLastSeedMs(1), 1900);
      expect(celebrationLastSeedMs(4), 2980);
      expect(celebrationNoteHz.length, 4);
      expect(celebrationNoteRate(0) < celebrationNoteRate(3), isTrue);
    });
  });

  group('CelebrationPanel', () {
    for (final seeds in [0, 1, 4]) {
      testWidgets('shows $seeds seed(s) once settled', (tester) async {
        await _pumpPanel(tester, seeds: seeds, buttons: const []);
        await tester.pump(const Duration(seconds: 9));

        expect(find.bySemanticsLabel('Great job!'), findsOneWidget);
        expect(
          find.text('You earned $seeds seeds!'),
          findsOneWidget,
        );
        for (var i = 0; i < seeds; i++) {
          expect(find.byKey(ValueKey('celebration-seed-$i')), findsOneWidget);
        }
        expect(
          find.byKey(ValueKey('celebration-seed-$seeds')),
          findsNothing,
        );
      });
    }

    testWidgets('empty seed placeholders fade into earned seeds',
        (tester) async {
      await _pumpPanel(tester, seeds: 2, buttons: const []);
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.byKey(const ValueKey('celebration-seed-empty-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('celebration-seed-empty-1')),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 9));
      expect(
        find.byKey(const ValueKey('celebration-seed-empty-0')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('celebration-seed-1')), findsOneWidget);
    });
    testWidgets('reduced motion shows final state with no particles',
        (tester) async {
      await _pumpPanel(
        tester,
        seeds: 4,
        buttons: const [],
        reduceMotion: true,
      );
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.bySemanticsLabel('Great job!'), findsOneWidget);
      expect(find.byKey(const ValueKey('celebration-seed-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('celebration-leaf-0')), findsNothing);
      expect(find.byKey(const ValueKey('celebration-dot-0')), findsNothing);
    });

    testWidgets('next button works very early', (tester) async {
      var taps = 0;
      await _pumpPanel(
        tester,
        seeds: 4,
        buttons: [
          SizedBox(
            key: const ValueKey('next-button'),
            height: 56,
            child: TextButton(
              onPressed: () => taps++,
              child: const Text('Next job'),
            ),
          ),
        ],
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('next-button')),
          warnIfMissed: false);
      expect(taps, 1);
    });

    testWidgets('mascot can be tapped repeatedly without error',
        (tester) async {
      await _pumpPanel(tester, seeds: 2, buttons: const []);
      await tester.pump(const Duration(seconds: 3));
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const ValueKey('celebration-mascot')));
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(find.byKey(const ValueKey('celebration-mascot')), findsOneWidget);
    });

    testWidgets('replay after Play again re-runs a clean celebration',
        (tester) async {
      await _pumpPanel(
        tester,
        seeds: 4,
        buttons: const [],
        panelKey: const ValueKey('first-finish'),
      );
      await tester.pump(const Duration(seconds: 9));
      expect(find.byKey(const ValueKey('celebration-seed-3')), findsOneWidget);

      await _pumpPanel(
        tester,
        seeds: 1,
        buttons: const [],
        panelKey: const ValueKey('second-finish'),
      );
      await tester.pump(const Duration(seconds: 9));
      expect(find.byKey(const ValueKey('celebration-seed-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('celebration-seed-1')), findsNothing);
      expect(find.text('You earned 1 seeds!'), findsOneWidget);
    });
  });

  group('celebration sound settings', () {
    test('sfx off skips audioplayers platform calls', () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channels = [
        MethodChannel('xyz.luan/audioplayers.global'),
        MethodChannel('xyz.luan/audioplayers'),
      ];
      var calls = 0;
      for (final channel in channels) {
        messenger.setMockMethodCallHandler(channel, (_) async {
          calls++;
          return null;
        });
      }
      AudioService().setSfxEnabled(false);
      try {
        await AudioService().playSfx('jungle/pop.wav');
        expect(calls, 0);
      } finally {
        AudioService().setSfxEnabled(true);
        for (final channel in channels) {
          messenger.setMockMethodCallHandler(channel, null);
        }
      }
    });
  });
}
