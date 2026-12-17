import 'package:go_router/go_router.dart';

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

/// Builds the router. Tests use it to start on a screen of their choice.
GoRouter createAppRouter({String initialLocation = AppRoutes.splash}) {
  return GoRouter(
    initialLocation: initialLocation,
    observers: [ScreenMusicNavigatorObserver(), AdNavigatorObserver()],
    redirect: (context, state) => _guard(state.uri.path),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const JoinRangersScreen(),
      ),
      GoRoute(
        path: AppRoutes.createProfile,
        builder: (context, state) => const CreateProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const CampScreen(),
      ),
      GoRoute(
        path: AppRoutes.trails,
        builder: (context, state) => const TrailsScreen(),
      ),
      GoRoute(
        path: AppRoutes.buildCamp,
        builder: (context, state) => const BuildCampScreen(),
      ),
      GoRoute(
        path: AppRoutes.myJungle,
        builder: (context, state) => const MyJungleScreen(),
      ),
      GoRoute(
        path: AppRoutes.journal,
        builder: (context, state) => const FieldJournalScreen(),
      ),
      for (final job in jungleJobs)
        GoRoute(path: job.route, builder: (context, state) => job.screen()),
      GoRoute(
        path: AppRoutes.parentDashboard,
        builder: (context, state) => const ParentDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => SettingsScreen(
          showParentControls: state.uri.queryParameters['source'] == 'parent',
        ),
      ),
      GoRoute(
        path: AppRoutes.playBreak,
        builder: (context, state) => PlayBreakScreen(
          reason: PlayBreakScreen.reasonFromQuery(
            state.uri.queryParameters['reason'],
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
