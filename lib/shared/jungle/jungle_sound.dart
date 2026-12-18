import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../core/localization/app_localization.dart';
import '../../core/utils/audio_service.dart';

/// Short sound effects, all made for this app.
enum JungleSound {
  right('right'),
  tryAgain('try_again'),
  pop('pop'),
  plop('plop'),
  grow('grow'),
  fanfare('fanfare'),
  drumLow('drum_low'),
  drumMid('drum_mid'),
  drumHigh('drum_high');

  const JungleSound(this._file);

  final String _file;

  void play({double volume = 1.0, double rate = 1.0}) => unawaited(
        AudioService().playSfx(
          'jungle/$_file.wav',
          volume: volume,
          rate: rate,
        ),
      );
}

/// Elo's speaking voice, in the app's language.
///
/// Speech is a helper, not a requirement: on a device without a voice the job
/// carries on silently.
class RangerVoice {
  final FlutterTts _tts = FlutterTts();
  Locale? _readyFor;
  int _turn = 0;

  /// Says [text], cutting off whatever was being said before.
  Future<void> say(BuildContext context, String text) async {
    final turn = ++_turn;
    final locale = context.locale;
    final spoken =
        locale.languageCode == 'en' ? text.replaceAll('Elo', 'Eelo') : text;
    try {
      if (_readyFor != locale) {
        await AppLocalization.configureTts(_tts, context);
        _readyFor = locale;
      }
      if (turn != _turn) return;
      await _tts.stop();
      if (turn != _turn) return;
      await _tts.speak(spoken);
    } catch (error) {
      debugPrint('Voice unavailable: $error');
    }
  }

  Future<void> hush() async {
    _turn++;
    try {
      await _tts.stop();
    } catch (error) {
      debugPrint('Voice unavailable: $error');
    }
  }
}
