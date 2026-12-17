import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../utils/tts_voice_helper.dart';

/// Shared localization helpers for UI strings and TTS locale selection.
abstract final class AppLocalization {
  static bool isHindi(BuildContext context) =>
      context.locale.languageCode == 'hi';

  static String ttsLocale(BuildContext context) =>
      isHindi(context) ? 'hi-IN' : 'en-IN';

  static List<String> ttsFallbackLocales(BuildContext context) =>
      isHindi(context)
          ? const ['hi-IN', 'en-IN', 'en-US']
          : const ['en-IN', 'en-US', 'en-GB'];

  static String tr(BuildContext context, String key, [Map<String, String>? args]) {
    if (args == null || args.isEmpty) {
      return context.tr(key);
    }
    return context.tr(key, namedArgs: args);
  }

  static String plural(
    BuildContext context,
    String key,
    num count, {
    Map<String, String>? namedArgs,
  }) {
    return context.plural(key, count, namedArgs: namedArgs);
  }

  static String numberWord(BuildContext context, int value) {
    return context.tr('numbers.$value');
  }

  static Future<void> configureTts(
    FlutterTts tts,
    BuildContext context, {
    double normalRate = 0.42,
    double slowRate = 0.3,
  }) async {
    final locale = ttsLocale(context);
    final fallbackLocales = ttsFallbackLocales(context);
    await TtsVoiceHelper.configureSharedAudio(tts);
    await TtsVoiceHelper.applyPreferredVoice(
      tts,
      locale: locale,
      fallbackLocales: fallbackLocales,
    );
    await TtsVoiceHelper.applyPreferredSpeechRate(
      tts,
      normalRate: normalRate,
      slowRate: slowRate,
    );
  }
}
