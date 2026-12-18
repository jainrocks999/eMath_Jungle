import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../services/audio_settings_service.dart';

/// Plays short sound effects over the background music.
class AudioService {
  factory AudioService() => _instance;
  AudioService._();

  static final AudioService _instance = AudioService._();

  /// A few players in rotation, so quick taps (drums, fireflies) overlap
  /// instead of cutting each other off.
  late final List<AudioPlayer> _players =
      List.generate(3, (_) => AudioPlayer());
  int _next = 0;
  bool _configured = false;
  bool _sfxEnabled = true;

  /// [file] is relative to `assets/audio`, e.g. `jungle/pop.wav`.
  ///
  /// [volume] and [rate] let gentle effects (like seed pops) stay soft without
  /// adding extra audio files. Defaults keep every existing call unchanged.
  Future<void> playSfx(
    String file, {
    double volume = 1.0,
    double rate = 1.0,
  }) async {
    if (!_sfxEnabled) return;
    try {
      if (!await AudioSettingsService.instance.isSfxEnabled()) return;
      await _configure();
      final player = _players[_next];
      _next = (_next + 1) % _players.length;
      await player.stop();
      await player.setVolume(volume.clamp(0.0, 1.0));
      await player.setPlaybackRate(rate);
      await player.play(AssetSource('audio/$file'));
    } catch (error) {
      debugPrint('Could not play $file: $error');
    }
  }

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    final mixed = AudioContextConfig(
      focus: AudioContextConfigFocus.mixWithOthers,
    ).build();
    for (final player in _players) {
      await player.setAudioContext(mixed);
      await player.setPlayerMode(PlayerMode.lowLatency);
    }
  }

  void setSfxEnabled(bool enabled) => _sfxEnabled = enabled;

  Future<void> handleAppBackgrounded() async {
    if (!_configured) return;
    for (final player in _players) {
      await player.stop();
    }
  }
}
