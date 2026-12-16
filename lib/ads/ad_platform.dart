import 'package:flutter/foundation.dart';

/// Ads, and the "Remove ads" purchase, exist on Android only.
///
/// The iOS app is in the App Store Kids Category, where third-party
/// advertising is not allowed (App Review Guideline 1.3). The iOS build does
/// not contain the ads SDK at all, so no ad code may run there.
bool get adsSupported =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
