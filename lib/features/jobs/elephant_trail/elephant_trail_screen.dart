import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../job_session.dart';
import 'digit_trails.dart';

/// Writing numbers: walk Laal along a trail shaped like a digit to reach the
/// banana at the end.
class ElephantTrailScreen extends StatefulWidget {
  const ElephantTrailScreen({super.key});

  @override
  State<ElephantTrailScreen> createState() => _ElephantTrailScreenState();
}

class _ElephantTrailScreenState extends State<ElephantTrailScreen>
    with JobSession {
  // Distances on the 100 x 140 digit board.
  static const double _grabReach = 34;
  static const double _followReach = 22;
  static const double _lostReach = 46;
  static const double _lookAhead = 30;

  List<int> _digits = const [];
  List<PathMetric> _strokes = const [];
  int _stroke = 0;
  double _walked = 0;
  bool _holding = false;
  bool _wasLost = false;

  @override
  String get moduleId => RewardModuleIds.traceNumbers;

  int get _digit => _digits[round];

  @override
  void setUpRound() {
    if (round == 0) {
      _digits = level.pick(
        cub: climbingNumbers(random, 1, 5, rounds),
        scout: climbingNumbers(random, 0, 9, rounds)..shuffle(random),
        ranger: climbingNumbers(random, 0, 9, rounds)..shuffle(random),
      );
    }
    _strokes = DigitTrails.metricsFor(_digit);
    _stroke = 0;
    _walked = 0;
    _holding = false;
  }

  @override
  String mission(BuildContext context) => jobText('mission', {
        'word': AppLocalization.numberWord(context, _digit),
      });

  Offset _at(PathMetric stroke, double distance) =>
      stroke.getTangentForOffset(distance)?.position ?? Offset.zero;

  Offset get _gaju {
    final index = math.min(_stroke, _strokes.length - 1);
    final done = _stroke >= _strokes.length;
    final stroke = _strokes[index];
    return _at(stroke, done ? stroke.length : _walked);
  }

  void _grab(Offset finger) {
    _holding = open && (finger - _gaju).distance < _grabReach;
    _wasLost = false;
  }

  void _follow(Offset finger) {
    if (!_holding || !open) return;
    final stroke = _strokes[_stroke];

    // The closest point of the trail just ahead of Gaju.
    final end = math.min(_walked + _lookAhead, stroke.length);
    var best = _walked;
    var bestGap = (_at(stroke, _walked) - finger).distance;
    for (var d = _walked; d <= end; d += 2) {
      final gap = (_at(stroke, d) - finger).distance;
      if (gap < bestGap) {
        best = d;
        bestGap = gap;
      }
    }

    if (bestGap <= _followReach) {
      if (best > _walked) {
        setState(() {
          _walked = best;
          note = null;
        });
      }
      if (stroke.length - _walked < 5) _finishStroke();
    } else if (bestGap > _lostReach && !_wasLost) {
      // One reminder per attempt, not one per pixel.
      _wasLost = true;
      _holding = false;
      miss(jobText('off_trail'));
    }
  }

  void _finishStroke() {
    _holding = false;
    final last = _stroke == _strokes.length - 1;
    setState(() {
      _stroke++;
      _walked = 0;
      if (!last) note = jobText('next_part');
    });
    if (last) {
      solve(
        item: '$_digit',
        praise: jobText('praise', {
          'word': AppLocalization.numberWord(context, _digit),
        }),
      );
    } else {
      JungleSound.grow.play();
      say(jobText('next_part'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.garden,
      stage: _buildStage,
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    const board = DigitTrails.board;
    final scale = math.min(
      (size.width - 90) / board.width,
      (size.height - 70) / board.height,
    );
    final origin = Offset(
      (size.width - board.width * scale) / 2,
      (size.height - board.height * scale) / 2 + 6,
    );
    Offset onStage(Offset point) => origin + point * scale;
    Offset onBoard(Offset point) => (point - origin) / scale;

    final done = _stroke >= _strokes.length;
    final current = _strokes[math.min(_stroke, _strokes.length - 1)];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanDown: (details) => _grab(onBoard(details.localPosition)),
      onPanUpdate: (details) => _follow(onBoard(details.localPosition)),
      onPanEnd: (_) => _holding = false,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _TrailPainter(
                strokes: _strokes,
                stroke: _stroke,
                walked: _walked,
                origin: origin,
                scale: scale,
              ),
            ),
          ),
          if (!done)
            StageItem(
              center: onStage(_at(current, current.length)),
              width: 46,
              height: 46,
              child: const JungleArt('banana'),
            ),
          StageItem(
            center: onStage(_gaju) - const Offset(0, 14),
            width: 76,
            height: 76,
            child: IgnorePointer(
              child: JungleArt(
                done ? 'buddy_cheer' : 'buddy',
                label: jobText('buddy'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter({
    required this.strokes,
    required this.stroke,
    required this.walked,
    required this.origin,
    required this.scale,
  });

  final List<PathMetric> strokes;
  final int stroke;
  final double walked;
  final Offset origin;
  final double scale;

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..scale(scale);

    for (final part in strokes) {
      final whole = part.extractPath(0, part.length);
      canvas
        ..drawPath(whole, _line(AppColors.plankDark, 24))
        ..drawPath(whole, _line(AppColors.plank, 19));
    }
    for (var i = 0; i < strokes.length; i++) {
      final part = strokes[i];
      final reached =
          i < stroke ? part.length : (i == stroke ? walked : 0.0);
      if (reached > 0) {
        canvas.drawPath(
          part.extractPath(0, reached),
          _line(AppColors.leafBright, 19),
        );
      }
      // Stepping stones still to walk.
      if (i == stroke) {
        final stone = Paint()..color = AppColors.paper;
        for (var d = reached + 10; d < part.length - 8; d += 11) {
          final point = part.getTangentForOffset(d)?.position;
          if (point != null) canvas.drawCircle(point, 2.6, stone);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.walked != walked ||
      old.stroke != stroke ||
      old.strokes != strokes ||
      old.scale != scale ||
      old.origin != origin;
}
