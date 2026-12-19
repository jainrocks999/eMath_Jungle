import 'package:go_router/go_router.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../ads/ad_navigator_observer.dart';
import '../../features/camp/build_camp_screen.dart';
import '../../features/camp/camp_screen.dart';
import '../../features/camp/field_journal_screen.dart';
import '../../features/camp/my_jungle_screen.dart';
import '../../features/camp/trails_screen.dart';
import '../../features/jobs/job_catalog.dart';
import '../../features/parent_dashboard/create_profile_screen.dart';
import '../../features/parent_dashboard/parent_dashboard_screen.dart';
import '../../features/parent_dashboard/play_break_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/welcome/join_rangers_screen.dart';
import '../../features/welcome/splash_screen.dart';
import '../services/child_profile_service.dart';
import '../services/parent_controls_service.dart';
import 'app_routes.dart';
import 'screen_music_observer.dart';

export 'app_routes.dart';

GoRouter get appRouter => _appRouter;

final GoRouter _appRouter = createAppRouter();

enum _RouteTransitionGroup { hub, job, welcome, parent }

_RouteTransitionGroup _transitionGroupFor(String path) {
  if (AppRoutes.trails == path ||
      AppRoutes.buildCamp == path ||
      AppRoutes.myJungle == path ||
      AppRoutes.journal == path) {
    return _RouteTransitionGroup.hub;
  }
  if (jungleJobs.any((job) => job.route == path)) {
    return _RouteTransitionGroup.job;
  }
  if (path == AppRoutes.splash ||
      path == AppRoutes.onboarding ||
      path == AppRoutes.home) {
    return _RouteTransitionGroup.welcome;
  }
  return _RouteTransitionGroup.parent;
}

/// Builds the route transition for a page without changing router guards or
/// navigation observers.
Page<void> _pageFor({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  final path = state.uri.path;
  final group = _transitionGroupFor(path);
  if (group == _RouteTransitionGroup.parent) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoPage<void>(key: state.pageKey, child: child);
    }
    return MaterialPage<void>(key: state.pageKey, child: child);
  }

  final reducedMotion = MediaQuery.disableAnimationsOf(context);
  if (group == _RouteTransitionGroup.hub &&
      Theme.of(context).platform == TargetPlatform.iOS) {
    return CupertinoPage<void>(key: state.pageKey, child: child);
  }

  final duration = reducedMotion
      ? const Duration(milliseconds: 150)
      : switch (group) {
          _RouteTransitionGroup.hub => const Duration(milliseconds: 320),
          _RouteTransitionGroup.job => const Duration(milliseconds: 300),
          _RouteTransitionGroup.welcome => const Duration(milliseconds: 400),
          _RouteTransitionGroup.parent => Duration.zero,
        };

  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      ));
      if (reducedMotion) {
        return FadeTransition(opacity: fade, child: child);
      }
      if (group == _RouteTransitionGroup.hub) {
        final slide = Tween<Offset>(
          begin: const Offset(0.08, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ));
        return SlideTransition(
          position: slide,
          child: FadeTransition(opacity: fade, child: child),
        );
      }
      if (group == _RouteTransitionGroup.job) {
        final scale = Tween<double>(begin: 0.92, end: 1).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
        );
        return ScaleTransition(
          scale: scale,
          child: FadeTransition(opacity: fade, child: child),
        );
      }
      return FadeTransition(opacity: fade, child: child);
    },
  );
}

/// Builds the router. Tests use it to start on a screen of their choice.
GoRouter createAppRouter({String initialLocation = AppRoutes.splash}) {
  return GoRouter(
    initialLocation: initialLocation,
    observers: [ScreenMusicNavigatorObserver(), AdNavigatorObserver()],
    redirect: (context, state) => _guard(state.uri.path),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: const JoinRangersScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.createProfile,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: const CreateProfileScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: const CampScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.trails,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: const TrailsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.buildCamp,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: const BuildCampScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.myJungle,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: const MyJungleScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.journal,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: const FieldJournalScreen(),
        ),
      ),
      for (final job in jungleJobs)
        GoRoute(
          path: job.route,
          pageBuilder: (context, state) => _pageFor(
            context: context,
            state: state,
            child: job.screen(),
          ),
        ),
      GoRoute(
        path: AppRoutes.parentDashboard,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: const ParentDashboardScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: SettingsScreen(
            showParentControls: state.uri.queryParameters['source'] == 'parent',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.playBreak,
        pageBuilder: (context, state) => _pageFor(
          context: context,
          state: state,
          child: PlayBreakScreen(
            reason: PlayBreakScreen.reasonFromQuery(
              state.uri.queryParameters['reason'],
            ),
          ),
        ),
      ),
    ],
  );
}

/// Sends the child elsewhere when a profile is missing, or when a grown-up has
/// switched a job off or today's play time is used up.
String? _guard(String path) {
  final hasProfiles = ChildProfileService.instance.hasProfiles;
  const openWithoutProfile = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.createProfile,
  };
  if (!hasProfiles && !openWithoutProfile.contains(path)) {
    return AppRoutes.createProfile;
  }
  if (hasProfiles && path == AppRoutes.createProfile) return AppRoutes.home;

  final controls = ParentControlsService.instance;
  if (controls.isRouteDisabled(path)) {
    return '${AppRoutes.playBreak}?reason=off';
  }
  if (ParentControlsService.playRoutes.contains(path) && controls.isTimeUp) {
    return '${AppRoutes.playBreak}?reason=time';
  }
  return null;
}
