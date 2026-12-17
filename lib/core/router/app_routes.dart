/// Every screen's path. Kept apart from the router so services can use the
/// paths without importing screens.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboarding = '/join-the-rangers';
  static const createProfile = '/create-profile';

  // Camp
  static const home = '/camp';
  static const trails = '/trails';
  static const buildCamp = '/build-camp';
  static const myJungle = '/my-jungle';
  static const journal = '/field-journal';

  // Ranger jobs
  static const countInOrder = '/jobs/count-in-order';
  static const lantern = '/jobs/firefly-lantern';
  static const elephantTrail = '/jobs/elephant-trail';
  static const basket = '/jobs/toucan-basket';
  static const lilyPads = '/jobs/lily-pads';
  static const nests = '/jobs/weaver-nests';
  static const nightSafari = '/jobs/night-safari';
  static const logBridge = '/jobs/log-bridge';
  static const slothTree = '/jobs/sloth-tree';
  static const seedRows = '/jobs/seed-rows';
  static const fairPicnic = '/jobs/fair-picnic';
  static const antParade = '/jobs/ant-parade';
  static const drumCircle = '/jobs/drum-circle';

  // Grown-ups
  static const parentDashboard = '/parent-dashboard';
  static const settings = '/settings';
  static const playBreak = '/play-break';
}
