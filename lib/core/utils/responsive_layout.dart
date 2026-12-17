import 'package:flutter/material.dart';

/// Breakpoints shared by phone (portrait) and tablet (landscape) layouts.
class ResponsiveLayout {
  ResponsiveLayout._();

  static const double tabletBreakpoint = 600;
  static const double hubMaxWidth = 1120;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= tabletBreakpoint;

  static EdgeInsets hubPadding(BuildContext context) => isTablet(context)
      ? const EdgeInsets.fromLTRB(28, 14, 28, 18)
      : const EdgeInsets.fromLTRB(16, 12, 16, 16);
}

/// Keeps content centred and readable on wide tablets.
class AdaptiveContentWidth extends StatelessWidget {
  const AdaptiveContentWidth({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveLayout.hubMaxWidth,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
