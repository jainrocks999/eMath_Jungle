import 'package:easy_localization/easy_localization.dart';
import 'package:emath_app/core/services/premium_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'ads/ad_service.dart';
import 'app.dart';
import 'core/localization/app_locale_config.dart';
import 'core/services/device_orientation_service.dart';
import 'core/services/parent_controls_service.dart';
import 'data/models/child_profile.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PremiumService.instance.initialize();
  await AdService.instance.initialize();
  await EasyLocalization.ensureInitialized();
  await AppLocaleConfig.ensureLoaded();
  await Hive.initFlutter();

  Hive.registerAdapter(ChildProfileAdapter());

  await Hive.openBox<ChildProfile>('profiles');
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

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
      child: const EMathApp(),
    ),
  );
}
