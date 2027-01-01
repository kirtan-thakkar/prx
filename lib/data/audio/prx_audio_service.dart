import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Centralized PRX audio service playing local synthesized WAV effects
/// (easy to swap with final team audio files in `assets/audio/` later).
/// Uses `AndroidAudioFocus.none` so engine hum, horn, SFX, and UI sounds
/// can play simultaneously without muting each other on Android 15.
class PrxAudioService {
  PrxAudioService() {
    _configurePlayers();
  }

  final AudioPlayer _sfx = AudioPlayer();
  final AudioPlayer _ui = AudioPlayer();
  final AudioPlayer _horn = AudioPlayer();
  final AudioPlayer _engine = AudioPlayer();

  bool _engineRunning = false;
  double _master = 0.8;
  double _car = 1.0;
  double _sfxVol = 0.75;
  double _uiVol = 0.6;

  Future<void> _configurePlayers() async {
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        ),
      );
      await _sfx.setReleaseMode(ReleaseMode.stop);
      await _ui.setReleaseMode(ReleaseMode.stop);
      await _horn.setReleaseMode(ReleaseMode.loop);
      await _engine.setReleaseMode(ReleaseMode.loop);
    } catch (e) {
      debugPrint('PRX Audio configure error: $e');
    }
  }

  void updateVolumes({
    required double master,
    required double car,
    required double sfx,
    required double ui,
  }) {
    _master = (master / 100).clamp(0.0, 1.0);
    _car = (car / 100).clamp(0.0, 1.0);
    _sfxVol = (sfx / 100).clamp(0.0, 1.0);
    _uiVol = (ui / 100).clamp(0.0, 1.0);
    try {
      _engine.setVolume((_master * _car * 0.45).clamp(0.0, 1.0));
      _horn.setVolume((_master * _car * 0.8).clamp(0.0, 1.0));
    } catch (e) {
      debugPrint('PRX Audio volume error: $e');
    }
  }

  Future<void> _play(AudioPlayer player, String file, double vol) async {
    if (vol <= 0.01) return;
    try {
      await player.stop();
      await player.play(AssetSource('audio/$file'), volume: vol.clamp(0.0, 1.0));
    } catch (e) {
      debugPrint('PRX Audio play($file) error: $e');
    }
  }

  Future<void> playUiClick() => _play(_ui, 'ui_click.wav', _master * _uiVol * 0.75);
  Future<void> playModeSwitch() => _play(_ui, 'mode_switch.wav', _master * _uiVol);
  Future<void> playCarStart() => _play(_sfx, 'car_start.wav', _master * _car);
  Future<void> playCarOff() => _play(_sfx, 'car_off.wav', _master * _car);
  Future<void> playCountdownBeep() => _play(_sfx, 'beep_ready.wav', _master * _sfxVol);
  Future<void> playGoBeep() => _play(_sfx, 'beep_go.wav', _master * _sfxVol);

  Future<void> setHorn(bool active) async {
    try {
      if (active) {
        final vol = (_master * _car * 0.8).clamp(0.0, 1.0);
        if (vol <= 0.01) return;
        await _horn.play(AssetSource('audio/horn.wav'), volume: vol);
      } else {
        await _horn.stop();
      }
    } catch (e) {
      debugPrint('PRX Audio horn error: $e');
    }
  }

  Future<void> updateEngine({required bool powerOn, required double throttle}) async {
    try {
      if (!powerOn) {
        if (_engineRunning) {
          _engineRunning = false;
          await _engine.stop();
        }
        return;
      }
      final baseVol = (_master * _car * (0.22 + throttle.clamp(0.0, 1.0) * 0.45)).clamp(0.0, 1.0);
      final rate = (0.88 + throttle.clamp(0.0, 1.0) * 1.15).clamp(0.5, 2.5);
      if (!_engineRunning) {
        _engineRunning = true;
        await _engine.play(AssetSource('audio/engine_idle.wav'), volume: baseVol);
        await _engine.setPlaybackRate(rate);
      } else {
        await _engine.setVolume(baseVol);
        await _engine.setPlaybackRate(rate);
      }
    } catch (e) {
      debugPrint('PRX Audio engine error: $e');
    }
  }

  void dispose() {
    try {
      _sfx.dispose();
      _ui.dispose();
      _horn.dispose();
      _engine.dispose();
    } catch (_) {}
  }
}
