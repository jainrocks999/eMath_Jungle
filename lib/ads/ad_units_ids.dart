import 'package:flutter/foundation.dart';

/// Android only: the iOS app has no ads (see `adsSupported`).
class AdUnitIds {
  AdUnitIds._();

  static const String _androidBannerId =
      'ca-app-pub-3339897183017333/7430923488';

  static const String _androidInterstitialId =
      'ca-app-pub-3339897183017333/2475864297';

  static const String _testBannerId = 'ca-app-pub-3940256099942544/6300978111';

  static const String _testInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';

  static String get bannerAdId {
    if (kDebugMode) {
      return _testBannerId;
    }

    return _androidBannerId;
  }

  static String get interstitialAdId {
    if (kDebugMode) {
      return _testInterstitialId;
    }

    return _androidInterstitialId;
  }
}
