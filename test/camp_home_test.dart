import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:emath_app/features/camp/camp_screen.dart';
import 'package:emath_app/features/jobs/job_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phone and tablet sizes the home screen must fit, in logical pixels,
/// with their safe-area insets.
class _Screen {
  const _Screen(this.name, this.size, this.top, this.bottom);
  final String name;
  final Size size;
  final double top;
  final double bottom;
}

const _phone = _Screen('390x844', Size(390, 844), 47, 34);
const _small = _Screen('320x568', Size(320, 568), 20, 0);
const _tablet = _Screen('820x1180', Size(820, 1180), 24, 20);

final _firefly = jungleJobs.firstWhere((job) => job.animal == 'firefly');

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

Future<void> _pumpHome(
  WidgetTester tester, {
  required String lang,
  required bool done,
  _Screen screen = _phone,
  double textScale = 1.0,
  int streak = 3,
  JungleJob? job,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = screen.size;
  tester.view.padding = FakeViewPadding(top: screen.top, bottom: screen.bottom);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('hi')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: Locale(lang),
        useOnlyLangCode: true,
        saveLocale: false,
        child: Builder(
          builder: (context) => MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: ThemeData(fontFamily: 'Baloo2'),
            home: Scaffold(
              backgroundColor: const Color(0xFFB9E3A5),
              body: CampHomeView(
                name: 'Aarav',
                avatar: '🦁',
                seeds: 24,
                streakDays: streak,
                rescueJob: job ?? _firefly,
                rescueDone: done,
                onParents: () {},
                onSettings: () {},
                onRescue: () {},
                onListen: (_) {},
                onTrails: () {},
                onBuildCamp: () {},
                onMyJungle: () {},
                onJournal: () {},
              ),
            ),
          ),
        ),
      ),
    );
    // Translations and SVGs load through real async I/O.
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await tester.pump();
    }
  });
  await tester.pump();
}

double _maxScroll(WidgetTester tester) {
  final state = tester.state<ScrollableState>(find.byType(Scrollable).first);
  return state.position.maxScrollExtent;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await _loadFonts();
  });

  group('streak leaves', () {
    test('0, 1, 7, 8 and 14 days', () {
      expect(streakLeavesFor(0), 0);
      expect(streakLeavesFor(1), 1);
      expect(streakLeavesFor(7), 7);
      expect(streakLeavesFor(8), 1);
      expect(streakLeavesFor(14), 7);
    });
  });

  for (final lang in ['en', 'hi']) {
    group('home ($lang)', () {
      testWidgets('pending shows Help now, never Done for today', (
        tester,
      ) async {
        await _pumpHome(tester, lang: lang, done: false);
        expect(find.text('rescue_cta'.tr()), findsOneWidget);
        expect(find.text('rescue_badge_done'.tr()), findsNothing);
        expect(find.text('rescue_cta_done'.tr()), findsNothing);
        expect(find.text('24'), findsOneWidget, reason: 'seeds shown once');
      });

      testWidgets('done shows badge and Play again, never Help now', (
        tester,
      ) async {
        await _pumpHome(tester, lang: lang, done: true);
        expect(find.text('rescue_badge_done'.tr()), findsOneWidget);
        expect(find.text('rescue_cta_done'.tr()), findsOneWidget);
        expect(find.text('rescue_cta'.tr()), findsNothing);
        expect(find.text('rescue_sub_done'.tr()), findsOneWidget);
      });

      testWidgets('fits 390x844 without scrolling', (tester) async {
        for (final done in [false, true]) {
          await _pumpHome(tester, lang: lang, done: done);
          expect(tester.takeException(), isNull);
          expect(_maxScroll(tester), 0, reason: 'done: $done');
        }
      });

      for (final screen in [_phone, _small, _tablet]) {
        testWidgets('no overflow on ${screen.name} at 130% text', (
          tester,
        ) async {
          for (final done in [false, true]) {
            await _pumpHome(
              tester,
              lang: lang,
              done: done,
              screen: screen,
              textScale: 1.3,
            );
            expect(tester.takeException(), isNull);
          }
        });
      }

      testWidgets('tablet content is at most 560 wide', (tester) async {
        await _pumpHome(tester, lang: lang, done: false, screen: _tablet);
        final column = tester.getSize(
          find
              .descendant(
                of: find.byType(CampHomeView),
                matching: find.byType(ConstrainedBox),
              )
              .first,
        );
        expect(column.width, lessThanOrEqualTo(560));
      });

      testWidgets('rescue for the buddy never shows its name', (tester) async {
        final name = 'jobs.animals.buddy'.tr();
        for (final buddyJob in jungleJobs.where((j) => j.animal == 'buddy')) {
          for (final done in [false, true]) {
            await _pumpHome(tester, lang: lang, done: done, job: buddyJob);
            expect(find.textContaining(name), findsNothing);
          }
        }
      });
    });
  }
}
