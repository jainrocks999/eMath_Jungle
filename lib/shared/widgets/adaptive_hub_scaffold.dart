import 'package:flutter/material.dart';

import '../../core/utils/responsive_layout.dart';
import '../jungle/jungle_art.dart';
import 'bottom_banner_layout.dart';

/// Backdrop, safe area and banner slot for screens that aren't jobs.
class AdaptiveHubScaffold extends StatelessWidget {
  const AdaptiveHubScaffold({
    super.key,
    required this.body,
    this.scene = JungleScene.camp,
    this.showBanner = true,
  });

  final Widget body;
  final JungleScene scene;
  final bool showBanner;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          JungleBackdrop(scene),
          ScreenBannerHost(
            showBanner: showBanner,
            child: SafeArea(
              bottom: !showBanner,
              child: AdaptiveContentWidth(
                padding: ResponsiveLayout.hubPadding(context)
                    .copyWith(bottom: showBanner ? 0 : null),
                child: body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
