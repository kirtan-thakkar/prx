import 'package:audioplayers/audioplayers.dart';

/// Centralized PRX audio service playing local synthesized WAV effects
/// (easy to swap with final team audio files in `assets/audio/` later).
/// All methods fail silently in headless widget tests or missing-audio environments.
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

  void _configurePlayers() {
    try {
      _sfx.setReleaseMode(ReleaseMode.stop);
      _ui.setReleaseMode(ReleaseMode.stop);
      _horn.setReleaseMode(ReleaseMode.loop);
      _engine.setReleaseMode(ReleaseMode.loop);
    } catch (_) {}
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
    } catch (_) {}
  }

  Future<void> _play(AudioPlayer player, String file, double vol) async {
    if (vol <= 0.01) return;
    try {
      await player.stop();
      await player.setVolume(vol.clamp(0.0, 1.0));
      await player.play(AssetSource('audio/$file'));
    } catch (_) {}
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
        await _horn.setVolume(vol);
        await _horn.play(AssetSource('audio/horn.wav'));
      } else {
        await _horn.stop();
      }
    } catch (_) {}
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
      final baseVol = (_master * _car * (0.16 + throttle.clamp(0.0, 1.0) * 0.34)).clamp(0.0, 1.0);
      final rate = (0.88 + throttle.clamp(0.0, 1.0) * 1.15).clamp(0.5, 2.5);
      if (!_engineRunning) {
        _engineRunning = true;
        await _engine.setVolume(baseVol);
        await _engine.setPlaybackRate(rate);
        await _engine.play(AssetSource('audio/engine_idle.wav'));
      } else {
        await _engine.setVolume(baseVol);
        await _engine.setPlaybackRate(rate);
      }
    } catch (_) {}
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
