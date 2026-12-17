import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

/// A sum on a wooden board, e.g. `3 + ? = 7`.
class SumBoard extends StatelessWidget {
  const SumBoard(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.plank,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.plankDark, width: 3),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: FittedBox(
            child: Text(text, style: AppTypography.numeral, maxLines: 1),
          ),
        ),
      ),
    );
  }
}

/// A number on a round disc.
class NumberDisc extends StatelessWidget {
  const NumberDisc(this.number, {super.key, this.highlighted = false});

  final int number;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlighted ? AppColors.accent : AppColors.paper,
        border: Border.all(color: AppColors.plankDark, width: 2.5),
      ),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Text('$number', style: AppTypography.h3),
        ),
      ),
    );
  }
}

/// Makes a stage piece tappable, with a label for screen readers.
class TapSpot extends StatelessWidget {
  const TapSpot({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: child,
      ),
    );
  }
}
