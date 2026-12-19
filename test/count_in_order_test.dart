import 'package:easy_localization/easy_localization.dart';
import 'package:emath_app/features/jobs/count_in_order/count_in_order_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester tester) async {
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
          home: const CountInOrderScreen(),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 500));
}

void _tapLabelled(WidgetTester tester, String label) {
  final semantics = find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
  );
  tester.widget<Semantics>(semantics.last).properties.onTap!.call();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('number cards: intro, wrong try, right try, next number',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(tester);

    // Number 0 opens the job with the empty basket.
    expect(find.text('0'), findsWidgets);
    expect(find.text('nothing'), findsOneWidget);
    expect(find.text('Find the number'), findsOneWidget);

    // Going to the quiz shows the prompt and four answer cards.
    _tapLabelled(tester, 'Find the number');
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('How many?'), findsOneWidget);

    final labels = find
        .byWidgetPredicate((widget) => widget is Semantics)
        .evaluate()
        .map((element) => (element.widget as Semantics).properties.label)
        .where((label) => label != null && int.tryParse(label) != null)
        .cast<String>()
        .toSet();
    expect(labels.length, 4);

    // A wrong card shows a gentle hint and stays on the same question.
    final wrong = labels.firstWhere((label) => label != '0');
    _tapLabelled(tester, wrong);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Not $wrong'), findsWidgets);
    expect(find.text('How many?'), findsOneWidget);

    // The right card praises, then the next number opens its intro.
    await tester.pump(const Duration(milliseconds: 1100));
    _tapLabelled(tester, '0');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Yes! 0'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('How many?'), findsNothing);
    expect(find.text('Find the number'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
  });
}
