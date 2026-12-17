import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_typography.dart';
import '../../core/router/app_routes.dart';
import '../../core/services/app_session_service.dart';
import '../../shared/jungle/jungle_art.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final done = await AppSessionService.instance.isOnboardingComplete();
    if (!mounted) return;
    context.go(done ? AppRoutes.home : AppRoutes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const JungleBackdrop(JungleScene.camp),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Laal(size: 180, cheering: true),
                  const SizedBox(height: 16),
                  Text(
                    context.tr('app.title'),
                    style: AppTypography.hero.copyWith(fontSize: 42),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('app.subtitle'),
                    style: AppTypography.h3,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
