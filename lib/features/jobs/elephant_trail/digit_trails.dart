import 'dart:ui';

/// The path Gaju walks for each digit, on a board 100 wide and 140 high, in
/// the order the strokes are written.
class DigitTrails {
  DigitTrails._();

  static const Size board = Size(100, 140);

  static const Map<int, List<String>> _strokes = {
    0: [
      'M50 8 C18 8 10 40 10 70 C10 100 18 132 50 132 C82 132 90 100 90 70 '
          'C90 40 82 8 50 8',
    ],
    1: ['M26 36 L54 10 L54 132'],
    2: [
      'M14 40 C14 14 38 6 54 9 C82 14 90 44 70 70 C56 88 30 108 12 130 '
          'L90 130',
    ],
    3: [
      'M16 28 C26 6 76 0 80 34 C82 58 58 66 42 66 C66 66 90 76 87 102 '
          'C82 138 24 140 12 110',
    ],
    4: ['M62 10 L12 92 L92 92', 'M68 50 L68 132'],
    5: [
      'M32 12 L24 64 C44 48 86 52 87 90 C88 130 34 142 12 114',
      'M32 12 L84 12',
    ],
    6: [
      'M74 10 C38 22 12 60 12 94 C12 120 32 132 50 132 C72 132 88 118 88 96 '
          'C88 74 70 62 52 62 C34 62 20 74 14 90',
    ],
    7: ['M12 12 L88 12 L42 132'],
    8: [
      'M76 34 C72 2 24 2 24 36 C24 66 84 68 84 102 C84 141 16 141 16 102 '
          'C16 68 72 66 77 38',
    ],
    9: [
      'M84 40 C82 18 66 8 48 8 C28 8 14 22 14 42 C14 62 30 74 48 74 '
          'C66 74 82 62 84 40 L78 132',
    ],
  };

  static List<PathMetric> metricsFor(int digit) => [
        for (final stroke in _strokes[digit]!)
          parse(stroke).computeMetrics().first,
      ];

  /// Reads the small part of SVG path syntax used above: M, L and C.
  static Path parse(String source) {
    final path = Path();
    final tokens = source
        .replaceAllMapped(RegExp('[MLC]'), (match) => ' ${match[0]} ')
        .trim()
        .split(RegExp(r'\s+'));
    var i = 0;
    double next() => double.parse(tokens[i++]);
    while (i < tokens.length) {
      switch (tokens[i++]) {
        case 'M':
          path.moveTo(next(), next());
        case 'L':
          path.lineTo(next(), next());
        case 'C':
          path.cubicTo(next(), next(), next(), next(), next(), next());
        case final other:
          throw FormatException('Unexpected "$other" in a digit trail');
      }
    }
    return path;
  }
}
