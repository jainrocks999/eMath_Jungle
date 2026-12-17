import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:emath_app/core/services/reward_progress_service.dart';
import 'package:emath_app/features/camp/trails_screen.dart';
import 'package:emath_app/features/jobs/job_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Screen {
  const _Screen(this.name, this.size, this.top, this.bottom);
  final String name;
  final Size size;
  final double top;
  final double bottom;
}

const _smallPhone = _Screen('320x568', Size(320, 568), 20, 0);
const _largePhone = _Screen('430x932', Size(430, 932), 59, 34);
const _tablet = _Screen('820x1180', Size(820, 1180), 24, 20);

const _expectedOrder = [
  RewardModuleIds.countInOrder,
  RewardModuleIds.learnNumbers,
  RewardModuleIds.countObjects,
  RewardModuleIds.matchNumbers,
  RewardModuleIds.traceNumbers,
  RewardModuleIds.findNumber,
  RewardModuleIds.sequencing,
  RewardModuleIds.patterns,
  RewardModuleIds.miniQuiz,
];

const _newSvgAssets = [
  'assets/jungle/art/map_background.svg',
  'assets/jungle/art/map_header_leaves.svg',
  'assets/jungle/art/map_sign.svg',
  'assets/jungle/art/stop_meadow.svg',
  'assets/jungle/art/stop_creek.svg',
  'assets/jungle/art/stop_grass.svg',
  'assets/jungle/art/stop_night.svg',
  'assets/jungle/art/stop_current_ring.svg',
  'assets/jungle/art/map_play_marker.svg',
  'assets/jungle/art/seed_empty.svg',
  'assets/jungle/art/hint_dots.svg',
  'assets/jungle/art/hint_pattern.svg',
  'assets/jungle/art/icon_number_cards.svg',
  'assets/jungle/art/icon_pencil.svg',
];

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

Future<void> _pumpMap(
  WidgetTester tester, {
  required String lang,
  _Screen screen = _largePhone,
  double textScale = 1.0,
  int seedsLeft = 12,
  Map<String, int> completionCounts = const {},
  String? lastPlayedModuleId,
  ValueChanged<JungleJob>? onOpenJob,
  bool disableAnimations = false,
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
            home: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: disableAnimations,
              ),
              child: Scaffold(
                backgroundColor: const Color(0xFF22315F),
                body: TrailsMapView(
                  seedsLeft: seedsLeft,
                  completionCounts: completionCounts,
                  lastPlayedModuleId: lastPlayedModuleId,
                  onBack: () {},
                  onOpenJob: onOpenJob ?? (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
    }
  });
  await tester.pump();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await _loadFonts();
  });

  test('all section 3 SVG files exist on disk', () {
    for (final path in _newSvgAssets) {
      expect(File(path).existsSync(), isTrue, reason: 'Missing $path');
    }
  });

  test('recommendedMapModuleId picks first uncompleted, then last played', () {
    expect(recommendedMapModuleId(const {}), RewardModuleIds.countInOrder);
    expect(
      recommendedMapModuleId(const {
        RewardModuleIds.countInOrder: 1,
        RewardModuleIds.learnNumbers: 2,
      }),
      RewardModuleIds.countObjects,
    );
    final allDone = {for (final id in _expectedOrder) id: 1};
    expect(
      recommendedMapModuleId(
        allDone,
        lastPlayedModuleId: RewardModuleIds.traceNumbers,
      ),
      RewardModuleIds.traceNumbers,
    );
    expect(recommendedMapModuleId(allDone), RewardModuleIds.miniQuiz);
  });

  for (final lang in ['en', 'hi']) {
    group('trails map ($lang)', () {
      for (final screen in [_smallPhone, _largePhone, _tablet]) {
        for (final scale in [1.0, 1.3]) {
          testWidgets(
            'renders cleanly on ${screen.name} at ${(scale * 100).round()}% text',
            (tester) async {
              await _pumpMap(
                tester,
                lang: lang,
                screen: screen,
                textScale: scale,
                seedsLeft: 18,
                completionCounts: const {
                  RewardModuleIds.countInOrder: 1,
                  RewardModuleIds.learnNumbers: 2,
                },
              );
              expect(tester.takeException(), isNull);
              expect(find.text('home_trails'.tr()), findsOneWidget);
              expect(find.text('18'), findsOneWidget);
              expect(find.text('trails.play'.tr()), findsOneWidget);
              for (final id in _expectedOrder) {
                expect(find.text('modules.$id.title'.tr()), findsOneWidget);
              }
              expect(find.byIcon(Icons.star), findsNothing);
              expect(find.byIcon(Icons.star_border), findsNothing);
            },
          );
        }
      }

      testWidgets('tapping each of 9 stops opens its job route', (
        tester,
      ) async {
        final opened = <String>[];
        await _pumpMap(
          tester,
          lang: lang,
          screen: _largePhone,
          onOpenJob: (job) => opened.add(job.moduleId),
        );

        final scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        for (final id in _expectedOrder) {
          final target = find.text('modules.$id.title'.tr());
          // Scroll so the stop sits comfortably below the fixed header+leaves.
          final targetBox = tester.getRect(target);
          final viewTop = scrollable.position.pixels;
          final desired = (viewTop + targetBox.top - 300)
              .clamp(0.0, scrollable.position.maxScrollExtent);
          scrollable.position.jumpTo(desired);
          await tester.pump();
          await tester.tap(target);
          await tester.pump();
        }
        expect(opened, _expectedOrder);
      });

      testWidgets('scrolls to show last stop above bottom safe area', (
        tester,
      ) async {
        final allExceptLast = {
          for (final id in _expectedOrder.take(8)) id: 1,
        };
        await _pumpMap(
          tester,
          lang: lang,
          screen: _largePhone,
          completionCounts: allExceptLast,
        );
        final lastStopTitle = find.text('modules.mini_quiz.title'.tr());
        expect(lastStopTitle, findsOneWidget);
        final rect = tester.getRect(lastStopTitle);
        expect(
          rect.bottom,
          lessThanOrEqualTo(_largePhone.size.height - _largePhone.bottom),
        );
        expect(rect.top, greaterThan(_largePhone.top));
      });
    });
  }
}
