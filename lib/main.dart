import 'package:easy_localization/easy_localization.dart';
import 'package:emath_app/core/services/premium_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'ads/ad_service.dart';
import 'app.dart';
import 'core/localization/app_locale_config.dart';
import 'core/services/device_orientation_service.dart';
import 'core/services/parent_controls_service.dart';
import 'data/models/child_profile.dart';
import 'data/models/kingdom_state.dart';
import 'data/models/lesson_progress.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PremiumService.instance.initialize();
  await AdService.instance.initialize();
  await EasyLocalization.ensureInitialized();
  await AppLocaleConfig.ensureLoaded();
  await Hive.initFlutter();

  // Register Hive adapters used by local storage.
  Hive.registerAdapter(ChildProfileAdapter());
  Hive.registerAdapter(KingdomStateAdapter());
  Hive.registerAdapter(KingdomItemAdapter());
  Hive.registerAdapter(LessonProgressAdapter());

  // Open boxes
  await Hive.openBox<ChildProfile>('profiles');
  final kingdomsBox = await Hive.openBox<KingdomState>('kingdoms');
  if (kingdomsBox.get('current') == null) {
    await kingdomsBox.put('current', KingdomState.empty());
  }
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await Hive.openBox<LessonProgress>('progress');

  await DeviceOrientationService.initialize();
  await ParentControlsService.instance.startSession();

  runApp(
    EasyLocalization(
      supportedLocales: AppLocaleConfig.supportedLocales,
      path: AppLocaleConfig.translationsPath,
      fallbackLocale: AppLocaleConfig.fallbackLocale,
      useOnlyLangCode: true,
      saveLocale: true,
      useFallbackTranslations: true,
      child: const ProviderScope(child: MathKingdomApp()),
    ),
  );
}
