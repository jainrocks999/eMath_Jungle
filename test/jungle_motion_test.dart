import 'package:emath_app/shared/jungle/jungle_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Squishy calls onTap once per tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Squishy(
          onTap: () => taps++,
          child: const SizedBox(width: 64, height: 64),
        ),
      ),
    );

    await tester.tap(find.byType(Squishy));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('HopOnTap accepts five quick taps without throwing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: HopOnTap(
            child: Container(
              width: 64,
              height: 64,
              color: Colors.transparent,
            ),
          ),
        ),
      ),
    );

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byType(HopOnTap));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
  });

  testWidgets('SparkleBurst completes once and removes its paint', (
    tester,
  ) async {
    var completed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SparkleBurst(onComplete: () => completed++),
      ),
    );

    await tester.pump(const Duration(milliseconds: 800));

    expect(completed, 1);
    expect(
      find.descendant(
        of: find.byType(SparkleBurst),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });

  testWidgets('CountUp shows the final value after settling', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CountUp(value: 3),
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: CountUp(value: 7),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('reduced motion PopIn shows child at once', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const PopIn(child: Text('ready')),
        ),
      ),
    );

    expect(find.text('ready'), findsOneWidget);
  });
}
