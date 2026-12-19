import 'package:easy_localization/easy_localization.dart';
import 'package:emath_app/features/jobs/job_frame.dart';
import 'package:emath_app/features/jobs/job_session.dart';
import 'package:emath_app/core/services/reward_progress_service.dart';
import 'package:emath_app/shared/jungle/jungle_art.dart';
import 'package:emath_app/shared/jungle/jungle_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FrameHarness extends StatefulWidget {
  const _FrameHarness();

  @override
  State<_FrameHarness> createState() => _FrameHarnessState();
}

class _FrameHarnessState extends State<_FrameHarness> with JobSession {
  @override
  String get moduleId => RewardModuleIds.learnNumbers;

  @override
  int get rounds => 3;

  @override
  void setUpRound() {}

  @override
  String mission(BuildContext context) => 'Do the first job';

  void wrong() => miss('Look at the row');

  void right() => solve(praise: 'Nice work');

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.garden,
      stage: (context, size) => const Center(child: Text('stage')),
      actions: [
        PlankButton(label: 'Wrong', onTap: wrong),
        PlankButton(label: 'Right', onTap: right),
      ],
    );
  }
}

Future<void> _pump(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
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
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          home: const _FrameHarness(),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('miss shows hint and solve fills the solved leaf',
      (tester) async {
    await _pump(tester);

    final harness = tester.state<_FrameHarnessState>(
      find.byType(_FrameHarness),
    );
    harness.wrong();
    await tester.pump();
    expect(find.text('Look at the row'), findsOneWidget);

    harness.right();
    await tester.pump();
    expect(find.text('Nice work'), findsOneWidget);
    expect(harness.busy, isTrue);
    await tester.pump(const Duration(milliseconds: 2300));
  });
}
