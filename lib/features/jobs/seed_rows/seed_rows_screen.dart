import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_ambient.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../job_frame.dart';
import '../job_math.dart';
import '../job_session.dart';

/// Multiplication: mark rows and columns, then plant.
class SeedRowsScreen extends StatefulWidget {
  const SeedRowsScreen({super.key});

  @override
  State<SeedRowsScreen> createState() => _SeedRowsScreenState();
}

class _SeedRowsScreenState extends State<SeedRowsScreen> with JobSession {
  late PlantingRound _roundData;
  int _selRows = 0;
  int _selCols = 0;
  int _grownRows = 0;
  bool _planting = false;

  @override
  String get moduleId => RewardModuleIds.multiplication;

  @override
  void setUpRound() {
    _roundData = PlantingRound.create(random, level);
    _selRows = 0;
    _selCols = 0;
    _grownRows = 0;
    _planting = false;
  }

  @override
  String mission(BuildContext context) => jobText('mission',
      {'rows': '${_roundData.rows}', 'cols': '${_roundData.columns}'});

  void _setSelection(int rows, int cols) {
    if (!open || _planting) return;
    setState(() {
      _selRows = rows.clamp(0, _roundData.gridRows);
      _selCols = cols.clamp(0, _roundData.gridColumns);
      note = null;
    });
  }

  void _plant() {
    if (!open || _planting) return;
    if (_selRows == 0 || _selCols == 0) {
      miss(jobText('mark_first'));
      return;
    }
    if (_selRows == _roundData.rows && _selCols == _roundData.columns) {
      _startGrowing();
    } else {
      miss(jobText('try_again_count', {
        'rows': '$_selRows',
        'cols': '$_selCols',
        'total': '${_selRows * _selCols}',
      }));
    }
  }

  void _startGrowing() {
    setState(() {
      _planting = true;
      _grownRows = 0;
    });
    _growNext();
  }

  void _growNext() {
    if (!mounted) return;
    if (_grownRows >= _roundData.rows) {
      solve(
        item: '${_roundData.rows} × ${_roundData.columns}',
        praise: jobText('praise'),
      );
      return;
    }
    setState(() {
      _grownRows++;
      final total = _grownRows * _roundData.columns;
      note = '$total';
    });
    JungleSound.grow.play();
    say('${_grownRows * _roundData.columns}');
    Future<void>.delayed(const Duration(milliseconds: 700), _growNext);
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.garden,
      hideAmbient: const {AmbientKind.butterfly},
      stage: _buildStage,
      actions: [
        PlankButton(
          icon: Icons.local_florist_rounded,
          label: jobText('plant'),
          onTap: open && !_planting ? _plant : null,
        ),
      ],
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final gridTop = 40.0;
    final gridLeft = 30.0;
    final gridW = size.width - 60;
    final gridH = size.height - 120;
    final cellW = gridW / _roundData.gridColumns;
    final cellH = gridH / _roundData.gridRows;

    void updateFromOffset(Offset local) {
      final c = (local.dx / cellW).floor() + 1;
      final r = (local.dy / cellH).floor() + 1;
      _setSelection(r, c);
    }

    return Stack(
      children: [
        Positioned(
          left: gridLeft,
          top: gridTop,
          width: gridW,
          height: gridH,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (d) => updateFromOffset(d.localPosition),
            onPanUpdate: (d) => updateFromOffset(d.localPosition),
            onTapDown: (d) => updateFromOffset(d.localPosition),
            child: CustomPaint(
              painter: _SoilGridPainter(
                rows: _roundData.gridRows,
                cols: _roundData.gridColumns,
                selRows: _selRows,
                selCols: _selCols,
                grownRows: _grownRows,
              ),
            ),
          ),
        ),
        // top labels (columns)
        for (var c = 0; c < _selCols; c++)
          Positioned(
            left: gridLeft + c * cellW,
            top: gridTop - 26,
            width: cellW,
            height: 24,
            child: Center(
              child: Text('${c + 1}',
                  style: AppTypography.bodySmall
                      .copyWith(fontWeight: FontWeight.w700)),
            ),
          ),
        // left labels (rows)
        for (var r = 0; r < _selRows; r++)
          Positioned(
            left: 4,
            top: gridTop + r * cellH,
            width: 24,
            height: cellH,
            child: Center(
              child: Text('${r + 1}',
                  style: AppTypography.bodySmall
                      .copyWith(fontWeight: FontWeight.w700)),
            ),
          ),
        // flowers
        for (var r = 0; r < _grownRows; r++)
          for (var c = 0; c < _roundData.columns; c++)
            Positioned(
              left: gridLeft + c * cellW + cellW * 0.15,
              top: gridTop + r * cellH + cellH * 0.1,
              width: cellW * 0.7,
              height: cellH * 0.8,
              child: const FittedBox(
                  child: Text('🌸', style: TextStyle(fontSize: 32))),
            ),
        // selection info
        Positioned(
          left: 0,
          right: 0,
          bottom: 8,
          child: Center(
            child: PaperCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                _selRows == 0 && _selCols == 0
                    ? jobText('drag_hint')
                    : jobText('selected', {
                        'rows': '$_selRows',
                        'cols': '$_selCols',
                        'total': '${_selRows * _selCols}'
                      }),
                style: AppTypography.bodyStrong,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SoilGridPainter extends CustomPainter {
  _SoilGridPainter({
    required this.rows,
    required this.cols,
    required this.selRows,
    required this.selCols,
    required this.grownRows,
  });
  final int rows;
  final int cols;
  final int selRows;
  final int selCols;
  final int grownRows;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final soil = Paint()..color = const Color(0xFF8B5A2B);
    final soilLight = Paint()..color = const Color(0xFFA06A3A);
    final selected = Paint()
      ..color = const Color(0xFFB7E07A).withValues(alpha: 0.75);
    final grown = Paint()
      ..color = const Color(0xFF7AC45A).withValues(alpha: 0.55);
    final border = Paint()
      ..color = const Color(0xFF5B3A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final rect =
            Rect.fromLTWH(c * cellW + 2, r * cellH + 2, cellW - 4, cellH - 4);
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(8));
        canvas.drawRRect(rr, (r + c).isEven ? soil : soilLight);
        if (r < selRows && c < selCols) {
          canvas.drawRRect(rr, r < grownRows ? grown : selected);
        }
        canvas.drawRRect(rr, border);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SoilGridPainter old) =>
      old.rows != rows ||
      old.cols != cols ||
      old.selRows != selRows ||
      old.selCols != selCols ||
      old.grownRows != grownRows;
}
