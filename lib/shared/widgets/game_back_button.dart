import 'package:flutter/material.dart';

import '../jungle/jungle_controls.dart';

/// Back button for the grown-up screens.
class GameBackButton extends StatelessWidget {
  const GameBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RoundButton(
      icon: Icons.arrow_back_rounded,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      onTap: onTap,
    );
  }
}
