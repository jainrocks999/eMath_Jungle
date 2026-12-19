import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import 'jungle_motion.dart';

/// A chunky wooden or leafy button that presses down when tapped.
class PlankButton extends StatefulWidget {
  const PlankButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = AppColors.primary,
    this.edge = AppColors.leafDark,
    this.ink = Colors.white,
    this.big = false,
  });

  final String label;

  /// Null greys the button out.
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final Color edge;
  final Color ink;
  final bool big;

  @override
  State<PlankButton> createState() => _PlankButtonState();
}

class _PlankButtonState extends State<PlankButton> {
  static const double _depth = 5;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final ink = enabled ? widget.ink : AppColors.textSecondary;
    final size = widget.big ? 22.0 : 22.0;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: Squishy(
        onTap: widget.onTap,
        pressDown: true,
        tapSound: true,
        haptic: true,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          margin: const EdgeInsets.only(bottom: _depth),
          padding: EdgeInsets.symmetric(
            horizontal: widget.big ? 28 : 20,
            vertical: widget.big ? 13 : 10,
          ),
          constraints: const BoxConstraints(minHeight: 48, minWidth: 64),
          decoration: BoxDecoration(
            color: enabled ? widget.color : AppColors.outline,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: enabled ? widget.edge : AppColors.disabled,
                offset: const Offset(0, _depth),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.extraBold.copyWith(
                    color: ink,
                    fontSize: size,
                  ),
                ),
              ),
              if (widget.icon != null) ...[
                const SizedBox(width: 8),
                // Icon(widget.icon, color: ink, size: size + 4),
                Container(
                  width: size + 16,
                  height: size + 16,
                  decoration: const BoxDecoration(
                    color: Colors.white30,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    widget.icon,
                    color: Colors.white,
                    size: size + 4,
                    weight: 900, 
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Round icon button used in the corners of every screen.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.paper,
    this.ink = AppColors.bark,
  });

  final IconData icon;

  /// Read out by screen readers.
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Squishy(
        onTap: onTap,
        tapSound: true,
        haptic: true,
        child: Material(
          color: color,
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.plankDark, width: 2.5),
          ),
          elevation: 2,
          child: SizedBox.square(
            dimension: 48,
            child: Icon(icon, color: ink, size: 26),
          ),
        ),
      ),
    );
  }
}

/// Paper card with a wooden edge.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.paper,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.plankDark, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Small pill with the number of seeds the child can spend.
class SeedPouch extends StatelessWidget {
  const SeedPouch({super.key, required this.seeds, required this.icon});

  final int seeds;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.plankDark, width: 2.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(dimension: 26, child: icon),
          const SizedBox(width: 6),
          Text('$seeds', style: AppTypography.h3),
        ],
      ),
    );
  }
}
