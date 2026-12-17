import 'dart:math' as math;

import 'job_level.dart';

/// The numbers behind each job. Plain Dart without any widgets, so every rule
/// can be tested on its own.

int between(math.Random random, int low, int high) =>
    low + random.nextInt(high - low + 1);

/// [count] different numbers from [low] to [high], smallest first.
List<int> climbingNumbers(math.Random random, int low, int high, int count) {
  final all = [for (var n = low; n <= high; n++) n]..shuffle(random);
  return all.take(count).toList()..sort();
}

bool sameOrder(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

// --- Firefly lantern -------------------------------------------------------

List<int> lanternTargets(math.Random random, JobLevel level, int rounds) =>
    level.pick(
      cub: climbingNumbers(random, 1, 6, rounds),
      scout: climbingNumbers(random, 3, 12, rounds),
      ranger: climbingNumbers(random, 8, 20, rounds),
    );

// --- Toucan's basket -------------------------------------------------------

const List<String> fruits = ['banana', 'mango', 'berry', 'papaya'];

class FruitOrder {
  const FruitOrder({required this.wanted, required this.offered});

  final Map<String, int> wanted;

  /// Everything on the branch, including fruit nobody asked for.
  final List<String> offered;

  /// The first fruit whose amount is wrong, or null when the order is right.
  String? firstMistake(Map<String, int> basket) {
    for (final fruit in offered) {
      if ((basket[fruit] ?? 0) != (wanted[fruit] ?? 0)) return fruit;
    }
    return null;
  }

  static FruitOrder create(math.Random random, JobLevel level, int round) {
    final kinds = level.pick(
      cub: 1,
      scout: round < 2 ? 1 : 2,
      ranger: round < 2 ? 2 : 3,
    );
    final most = level.pick(cub: 5, scout: kinds == 1 ? 8 : 5, ranger: 6);
    final bag = [...fruits]..shuffle(random);
    return FruitOrder(
      wanted: {
        for (final fruit in bag.take(kinds)) fruit: between(random, 2, most),
      },
      offered: bag.take(math.max(3, kinds)).toList()..sort(),
    );
  }
}

// --- Lily pads -------------------------------------------------------------

class PadRow {
  const PadRow({required this.target, required this.pads});

  final int target;
  final List<int> pads;

  static PadRow create(math.Random random, JobLevel level, {int? avoid}) {
    final low = level.pick(cub: 1, scout: 3, ranger: 10);
    final high = level.pick(cub: 9, scout: 20, ranger: 30);
    var target = between(random, low, high);
    while (target == avoid) {
      target = between(random, low, high);
    }

    // Numbers that are easy to mix up come first: 12 and 21, then neighbours.
    final lookalikes = <int>{
      if (target >= 10) (target % 10) * 10 + target ~/ 10,
      if (target >= 13 && target <= 19) (target % 10) * 10,
      target + 1,
      target - 1,
      target + 2,
      target - 2,
    }.where((n) => n != target && n >= low && n <= high).take(3).toList()
      ..shuffle(random);
    return PadRow(
      target: target,
      pads: [target, ...lookalikes.take(2)]..shuffle(random),
    );
  }
}

// --- Weaver nests ----------------------------------------------------------

List<int> nestNumbers(math.Random random, JobLevel level) => level.pick(
      cub: climbingNumbers(random, 1, 5, 3),
      scout: climbingNumbers(random, 2, 10, 3),
      ranger: climbingNumbers(random, 5, 12, 4),
    );

/// How [n] dots are arranged, row by row, so amounts can be seen in groups.
List<int> dotRows(int n) => switch (n) {
      1 => const [1],
      2 => const [2],
      3 => const [1, 2],
      4 => const [2, 2],
      5 => const [2, 1, 2],
      6 => const [3, 3],
      7 => const [3, 1, 3],
      8 => const [3, 2, 3],
      9 => const [3, 3, 3],
      10 => const [3, 4, 3],
      11 => const [4, 3, 4],
      _ => const [4, 4, 4],
    };

// --- Night safari ----------------------------------------------------------

const List<String> nightAnimals = [
  'owl',
  'frog',
  'monkey',
  'sloth',
  'tiger',
  'toucan',
];

class SafariRound {
  const SafariRound({required this.lookFor, required this.hidden});

  /// One kind of animal, or two for a "how many in all" question.
  final List<String> lookFor;

  /// Who hides on each spot; null for an empty spot.
  final List<String?> hidden;

  static const int spots = 9;

  int get answer => hidden.where(lookFor.contains).length;

  static SafariRound create(math.Random random, JobLevel level, int round) {
    final kinds = level == JobLevel.ranger && round >= 2 ? 2 : 1;
    final bag = [...nightAnimals]..shuffle(random);
    final lookFor = bag.take(kinds).toList();
    final decoys = bag.skip(kinds).toList();
    final most = kinds == 2 ? 3 : level.pick(cub: 3, scout: 5, ranger: 6);

    final hidden = <String?>[];
    for (final animal in lookFor) {
      final count = between(random, 1, most);
      for (var i = 0; i < count; i++) {
        hidden.add(animal);
      }
    }
    final decoyCount = math.min(
      level.pick(cub: 1, scout: 2, ranger: 3),
      spots - hidden.length,
    );
    hidden.addAll(decoys.take(decoyCount));
    while (hidden.length < spots) {
      hidden.add(null);
    }
    return SafariRound(lookFor: lookFor, hidden: hidden..shuffle(random));
  }
}

// --- Log bridge ------------------------------------------------------------

class BridgeRound {
  const BridgeRound({required this.gap, required this.logs});

  final int gap;

  /// Lengths of the logs on the bank. Two of them always fit the gap.
  final List<int> logs;

  static BridgeRound create(math.Random random, JobLevel level, int round) {
    final gap = level.pick(
      cub: between(random, 3, 5),
      scout: between(random, 5 + round ~/ 2, 8 + round ~/ 2),
      ranger: between(random, 9 + round, 14 + round),
    );
    final longest = math.min(9, gap - 1);
    final first = between(random, math.max(1, gap - 9), longest);
    final logs = [first, gap - first];
    final extras = level.pick(cub: 1, scout: 3, ranger: 3);
    while (logs.length < 2 + extras) {
      final extra = between(random, 1, longest);
      // No more than two logs of the same length.
      if (logs.where((log) => log == extra).length < 2) logs.add(extra);
    }
    return BridgeRound(gap: gap, logs: logs..shuffle(random));
  }
}

// --- Sloth tree ------------------------------------------------------------

class ClimbRound {
  const ClimbRound({
    required this.start,
    required this.steps,
    required this.lowest,
    required this.highest,
  });

  final int start;
  final int steps;
  final int lowest;
  final int highest;

  int get stop => start - steps;

  static ClimbRound create(math.Random random, JobLevel level) {
    final start = level.pick(
      cub: between(random, 3, 6),
      scout: between(random, 5, 10),
      ranger: between(random, 12, 20),
    );
    final steps = level.pick(
      cub: between(random, 1, 3),
      scout: between(random, 2, math.min(7, start)),
      ranger: between(random, 3, 9),
    );
    return ClimbRound(
      start: start,
      steps: steps,
      lowest: level.pick(cub: 0, scout: 0, ranger: start - 10),
      highest: level.pick(cub: 6, scout: 10, ranger: start),
    );
  }
}

// --- Seed rows -------------------------------------------------------------

class PlantingRound {
  const PlantingRound({
    required this.rows,
    required this.columns,
    required this.gridRows,
    required this.gridColumns,
  });

  final int rows;
  final int columns;
  final int gridRows;
  final int gridColumns;

  int get total => rows * columns;

  static PlantingRound create(math.Random random, JobLevel level) {
    final gridRows = level.pick(cub: 3, scout: 4, ranger: 6);
    final gridColumns = level.pick(cub: 4, scout: 5, ranger: 6);
    return PlantingRound(
      rows: between(random, 2, gridRows),
      columns: between(random, 2, gridColumns),
      gridRows: gridRows,
      gridColumns: gridColumns,
    );
  }
}

// --- Fair picnic -----------------------------------------------------------

class PicnicRound {
  const PicnicRound({required this.friends, required this.each});

  final int friends;
  final int each;

  int get total => friends * each;

  static PicnicRound create(math.Random random, JobLevel level) => PicnicRound(
        friends: level.pick(
          cub: 2,
          scout: between(random, 2, 3),
          ranger: between(random, 3, 4),
        ),
        each: level.pick(
          cub: between(random, 1, 3),
          scout: between(random, 2, 4),
          ranger: between(random, 3, 5),
        ),
      );
}

// --- Ant parade ------------------------------------------------------------

class ParadeRound {
  const ParadeRound({required this.numbers, required this.climbing});

  /// In the mixed-up order the ants arrive in.
  final List<int> numbers;

  /// True for small to big, false for big to small.
  final bool climbing;

  List<int> get inOrder {
    final sorted = [...numbers]..sort();
    return climbing ? sorted : sorted.reversed.toList();
  }

  static ParadeRound create(math.Random random, JobLevel level, int round) {
    final climbing = level == JobLevel.cub || round.isEven;
    final List<int> sorted;
    switch (level) {
      case JobLevel.cub:
        final first = between(random, 1, 6);
        sorted = [for (var i = 0; i < 4; i++) first + i];
      case JobLevel.scout:
        sorted = climbingNumbers(random, 1, 20, 5);
      case JobLevel.ranger:
        final step = const [2, 3, 5, 10][random.nextInt(4)];
        final first = step * between(random, 1, 4);
        sorted = [for (var i = 0; i < 5; i++) first + step * i];
    }
    final goal = climbing ? sorted : sorted.reversed.toList();
    final mixed = [...sorted];
    do {
      mixed.shuffle(random);
    } while (sameOrder(mixed, goal));
    return ParadeRound(numbers: mixed, climbing: climbing);
  }
}

// --- Drum circle -----------------------------------------------------------

class DrumBeat {
  const DrumBeat({
    required this.kind,
    required this.beats,
    required this.heard,
  });

  /// Shape of the pattern, e.g. `ABB`.
  final String kind;

  /// The whole rhythm as drum numbers (0, 1 or 2).
  final List<int> beats;

  /// How many beats are given. The child plays the rest.
  final int heard;

  static DrumBeat create(math.Random random, JobLevel level, int round) {
    final kinds = level.pick(
      cub: const ['AB', 'AB', 'AAB'],
      scout: const ['AB', 'AAB', 'ABB', 'ABC'],
      ranger: const ['ABB', 'ABC', 'AABB', 'ABCB'],
    );
    final kind = kinds[math.min(round, kinds.length - 1)];
    final drums = [0, 1, 2]..shuffle(random);
    final unit = [for (final letter in kind.codeUnits) drums[letter - 65]];
    final heard = math.max(unit.length * 2, 4);
    final missing = level == JobLevel.cub ? 2 : 3;
    return DrumBeat(
      kind: kind,
      heard: heard,
      beats: [for (var i = 0; i < heard + missing; i++) unit[i % unit.length]],
    );
  }
}
