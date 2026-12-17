import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../jungle/jungle_art.dart';

/// Gaju waiting while a screen loads.
class KidLoadingView extends StatelessWidget {
  const KidLoadingView({
    super.key,
    required this.title,
    required this.subtitle,
    this.color = AppColors.primary,
  });

  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Gaju(size: 96),
          const SizedBox(height: 12),
          Text(title, style: AppTypography.h3, textAlign: TextAlign.center),
          Text(
            subtitle,
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 140,
            child: LinearProgressIndicator(
              color: color,
              backgroundColor: AppColors.outline,
              borderRadius: BorderRadius.circular(8),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
