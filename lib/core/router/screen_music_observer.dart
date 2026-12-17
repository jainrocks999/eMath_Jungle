import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/audio_service.dart';
import 'app_routes.dart';

/// Picks the background tune from the screen on top: the night tune for jobs
/// that happen after dark, silence for grown-up screens, the day tune
/// everywhere else. Screens don't manage music themselves.
class ScreenMusicNavigatorObserver extends NavigatorObserver {
  static const Duration _settleDelay = Duration(milliseconds: 220);

  static const Set<String> _nightRoutes = {
    AppRoutes.lantern,
    AppRoutes.nightSafari,
  };
  static const Set<String> _quietRoutes = {
    AppRoutes.splash,
    AppRoutes.parentDashboard,
    AppRoutes.settings,
  };

  Timer? _pending;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _tuneFor(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _tuneFor(previousRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _tuneFor(previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _tuneFor(newRoute);

  void _tuneFor(Route<dynamic>? route) {
    // Dialogs and sheets have no path: keep whatever is playing.
    final path = route?.settings.name;
    if (path == null || !path.startsWith('/')) return;

    _pending?.cancel();
    _pending = Timer(_settleDelay, () {
      final audio = AppAudioService.instance;
      if (_quietRoutes.contains(path)) {
        audio.stopBackgroundMusic();
      } else if (_nightRoutes.contains(path)) {
        audio.playNightMusic();
      } else {
        audio.playDayMusic();
      }
    });
  }
}
