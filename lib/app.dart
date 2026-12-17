import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:emath_app/app_update_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_typography.dart';
import 'core/router/app_router.dart';
import 'core/services/audio_service.dart';
import 'core/services/device_orientation_service.dart';
import 'core/services/parent_controls_service.dart';
import 'core/utils/audio_service.dart';
import 'core/utils/responsive_layout.dart';

class EMathApp extends StatefulWidget {
  const EMathApp({super.key});

  @override
  State<EMathApp> createState() => _EMathAppState();
}

class _EMathAppState extends State<EMathApp> {
  late final AppLifecycleListener _appLifecycleListener;
  final FlutterTts _lifecycleTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _appLifecycleListener = AppLifecycleListener(
      onStateChange: (state) {
        unawaited(_handleAppLifecycleState(state));
      },
    );
    ParentControlsService.instance.timeUp.addListener(_handleTimeUp);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        DeviceOrientationService.ensureInitialized(context).then((_) {
          if (mounted) setState(() {});
        }),
      );
    });
  }

  /// Daily play time ran out while a game is open: send the child to the
  /// break screen.
  void _handleTimeUp() {
    if (!ParentControlsService.instance.timeUp.value) return;
    final path = appRouter.state.uri.path;
    if (ParentControlsService.playRoutes.contains(path)) {
      appRouter.go('${AppRoutes.playBreak}?reason=time');
    }
  }

  Future<void> _handleAppLifecycleState(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.resumed:
        await ParentControlsService.instance.startSession();
        await DeviceOrientationService.applyLock();
        await AppAudioService.instance.handleAppResumed();
        await AudioService().handleAppResumed();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        await ParentControlsService.instance.stopSession();
        await _lifecycleTts.stop();
        await AudioService().handleAppBackgrounded();
        await AppAudioService.instance.handleAppBackgrounded();
        break;
    }
  }

  @override
  void dispose() {
    ParentControlsService.instance.timeUp.removeListener(_handleTimeUp);
    _appLifecycleListener.dispose();
    _lifecycleTts.stop();
    super.dispose();
  }

  ThemeData _buildTheme({required bool isTablet}) {
    final tapScale = isTablet ? 1.05 : 1.0;
    final tapTarget = 72.0 * tapScale;

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        surfaceBright: AppColors.background,
        surface: AppColors.surface,
      ),
      textTheme: const TextTheme(
        displayLarge: AppTypography.hero,
        headlineLarge: AppTypography.h1,
        headlineMedium: AppTypography.h2,
        bodyMedium: AppTypography.body,
        labelSmall: AppTypography.caption,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          textStyle: AppTypography.button,
          minimumSize: Size(tapTarget, tapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20 * tapScale),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.tr('app.title'),
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: _buildTheme(isTablet: DeviceOrientationService.isTablet),
      builder: (context, child) {
        final isTablet = ResponsiveLayout.isTablet(context);
        final textScale = isTablet ? 1.05 : 1.0;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: StartupUpdateGate(
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
