import 'dart:math' as math;

import 'package:emath_app/features/jobs/job_level.dart';
import 'package:emath_app/features/jobs/job_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JobLevel', () {
    test('maps ages to levels', () {
      expect(JobLevel.forAge(null), JobLevel.scout);
      expect(JobLevel.forAge(3), JobLevel.cub);
      expect(JobLevel.forAge(4), JobLevel.cub);
      expect(JobLevel.forAge(5), JobLevel.scout);
      expect(JobLevel.forAge(6), JobLevel.scout);
      expect(JobLevel.forAge(7), JobLevel.ranger);
      expect(JobLevel.forAge(10), JobLevel.ranger);
    });
  });

  group('lanternTargets', () {
    test('returns requested count within cub range', () {
      final r = math.Random(1);
      final targets = lanternTargets(r, JobLevel.cub, 5);
      expect(targets.length, 5);
      expect(targets.toSet().length, 5);
      expect(targets.every((n) => n >= 1 && n <= 6), isTrue);
    });
  });

  group('FruitOrder', () {
    test('creates an order with offered fruits including wanted kinds', () {
      final order = FruitOrder.create(math.Random(2), JobLevel.scout, 1);
      expect(order.wanted.isNotEmpty, isTrue);
      expect(order.offered.length, 3);
      expect(order.offered.toSet().length, 3);
      for (final fruit in order.wanted.keys) {
        expect(order.offered.contains(fruit), isTrue);
      }
    });

    test('detects mistakes', () {
      const order = FruitOrder(wanted: {'banana': 2}, offered: ['banana', 'mango']);
      expect(order.firstMistake({'banana': 2, 'mango': 0}), isNull);
      expect(order.firstMistake({'banana': 1, 'mango': 0}), 'banana');
      expect(order.firstMistake({'banana': 2, 'mango': 1}), 'mango');
    });
  });

  group('PadRow', () {
    test('contains target and has 3 pads', () {
      final row = PadRow.create(math.Random(3), JobLevel.scout);
      expect(row.pads.length, 3);
      expect(row.pads.contains(row.target), isTrue);
      expect(row.pads.toSet().length, 3);
    });
  });

  group('nestNumbers/dotRows', () {
    test('nestNumbers returns sorted unique numbers', () {
      final nums = nestNumbers(math.Random(4), JobLevel.ranger);
      expect(nums.length, 4);
      final sorted = [...nums]..sort();
      expect(nums, sorted);
    });

    test('dotRows sums to n', () {
      for (var n = 1; n <= 12; n++) {
        final rows = dotRows(n);
        expect(rows.fold<int>(0, (a, b) => a + b), n);
      }
    });
  });

  group('SafariRound', () {
    test('answer matches hidden animals', () {
      final round = SafariRound.create(math.Random(5), JobLevel.ranger, 3);
      final expected = round.hidden.where((a) => round.lookFor.contains(a)).length;
      expect(round.answer, expected);
      expect(round.hidden.length, SafariRound.spots);
    });
  });

  group('BridgeRound', () {
    test('has logs that can fill the gap', () {
      final round = BridgeRound.create(math.Random(6), JobLevel.scout, 2);
      expect(round.logs.contains(round.gap - round.logs.first) || round.logs.fold<int>(0, (a,b)=>a+b) >= round.gap, isTrue);
      // there exists a pair that sums to gap
      var found = false;
      for (var i = 0; i < round.logs.length; i++) {
        for (var j = 0; j < round.logs.length; j++) {
          if (i == j) continue;
          if (round.logs[i] + round.logs[j] == round.gap) found = true;
        }
      }
      expect(found, isTrue);
    });
  });

  group('ClimbRound', () {
    test('stop is start minus steps', () {
      final round = ClimbRound.create(math.Random(7), JobLevel.cub);
      expect(round.stop, round.start - round.steps);
      expect(round.steps, greaterThan(0));
    });
  });

  group('PlantingRound', () {
    test('total is rows * columns and fits grid', () {
      final round = PlantingRound.create(math.Random(8), JobLevel.ranger);
      expect(round.total, round.rows * round.columns);
      expect(round.rows <= round.gridRows, isTrue);
      expect(round.columns <= round.gridColumns, isTrue);
    });
  });

  group('PicnicRound', () {
    test('total is friends * each', () {
      final round = PicnicRound.create(math.Random(9), JobLevel.scout);
      expect(round.total, round.friends * round.each);
      expect(round.friends, greaterThanOrEqualTo(2));
    });
  });

  group('ParadeRound', () {
    test('inOrder is sorted and numbers are a permutation', () {
      final round = ParadeRound.create(math.Random(10), JobLevel.ranger, 1);
      final asc = [...round.inOrder]..sort();
      final desc = asc.reversed.toList();
      expect(sameOrder(round.inOrder, asc) || sameOrder(round.inOrder, desc), isTrue);
      expect([...round.numbers]..sort(), asc);
      expect(sameOrder(round.numbers, round.inOrder), isFalse);
    });
  });

  group('DrumBeat', () {
    test('has heard prefix and missing tail', () {
      final beat = DrumBeat.create(math.Random(11), JobLevel.cub, 0);
      expect(beat.beats.length, greaterThan(beat.heard));
      expect(beat.kind.isNotEmpty, isTrue);
      // pattern repeats
      final unitLen = beat.kind.length;
      for (var i = 0; i < beat.beats.length; i++) {
        expect(beat.beats[i], beat.beats[i % unitLen]);
      }
    });
  });
}
