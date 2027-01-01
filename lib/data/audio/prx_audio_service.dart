import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Centralized PRX audio service with:
/// - Dynamic RPM engine pitch/volume loop (accelerates up & decelerates smoothly down)
/// - Brake / deceleration downshift crackle sound cue
/// - Continuous horn loop with smooth ~280ms fade-out on release
/// - Swap any `.wav` in `assets/audio/` with real Lamborghini recordings anytime.
class PrxAudioService {
  PrxAudioService() {
    _configurePlayers();
  }

  final AudioPlayer _sfx = AudioPlayer();
  final AudioPlayer _brake = AudioPlayer();
  final AudioPlayer _ui = AudioPlayer();
  final AudioPlayer _horn = AudioPlayer();
  final AudioPlayer _engine = AudioPlayer();
  final AudioPlayer _music = AudioPlayer();

  Timer? _hornFadeTimer;
  Timer? _rpmTimer;

  bool _engineRunning = false;
  bool _musicRunning = false;
  bool _hornActive = false;
  double _hornCurrentVol = 0;

  double _targetRpm = 0.0; // 0.0 idle .. 1.0 redline
  double _currentRpm = 0.0;
  bool _powerOn = false;
  bool _braking = false;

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
      await _brake.setReleaseMode(ReleaseMode.stop);
      await _ui.setReleaseMode(ReleaseMode.stop);
      await _horn.setReleaseMode(ReleaseMode.loop);
      await _engine.setReleaseMode(ReleaseMode.loop);
      await _music.setReleaseMode(ReleaseMode.loop);
    } catch (e) {
      debugPrint('PRX Audio configure error: $e');
    }

    // Smooth 20Hz RPM simulation loop for realistic acceleration & deceleration feel.
    _rpmTimer = Timer.periodic(const Duration(milliseconds: 50), (_) => _tickRpm());
  }

  void _tickRpm() {
    if (!_engineRunning || !_powerOn) return;

    final rate = _targetRpm > _currentRpm
        ? 0.085 // punchy acceleration climb
        : (_braking ? 0.14 : 0.045); // faster drop under brake, smooth coast-down off gas
    final next = _currentRpm + (_targetRpm - _currentRpm) * rate;
    if ((next - _currentRpm).abs() < 0.004) return;
    _currentRpm = next.clamp(0.0, 1.0);

    final playbackRate = (0.62 + _currentRpm * 1.65).clamp(0.5, 2.4);
    final vol = (_master * _car * (0.20 + _currentRpm * 0.62)).clamp(0.0, 1.0);
    try {
      _engine.setPlaybackRate(playbackRate);
      _engine.setVolume(vol);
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
      _engine.setVolume((_master * _car * (0.20 + _currentRpm * 0.62)).clamp(0.0, 1.0));
      if (_hornActive) {
        _hornCurrentVol = (_master * _car * 0.85).clamp(0.0, 1.0);
        _horn.setVolume(_hornCurrentVol);
      }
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

  Future<void> playBrakeDecel() =>
      _play(_brake, 'brake_decel.wav', (_master * _car * 0.85).clamp(0.0, 1.0));

  Future<void> setHorn(bool active) async {
    _hornFadeTimer?.cancel();
    _hornActive = active;
    try {
      if (active) {
        final vol = (_master * _car * 0.85).clamp(0.0, 1.0);
        if (vol <= 0.01) return;
        _hornCurrentVol = vol;
        await _horn.play(AssetSource('audio/horn.wav'), volume: vol);
      } else {
        // Smooth fade-out over ~280ms when horn is released.
        const steps = 10;
        final startVol = _hornCurrentVol > 0 ? _hornCurrentVol : (_master * _car * 0.85);
        var step = 0;
        _hornFadeTimer = Timer.periodic(const Duration(milliseconds: 28), (t) async {
          step++;
          final nextVol = (startVol * (1.0 - step / steps)).clamp(0.0, 1.0);
          _hornCurrentVol = nextVol;
          try {
            if (step >= steps || nextVol <= 0.01) {
              t.cancel();
              await _horn.stop();
            } else {
              await _horn.setVolume(nextVol);
            }
          } catch (_) {
            t.cancel();
          }
        });
      }
    } catch (e) {
      debugPrint('PRX Audio horn error: $e');
    }
  }

  Future<void> updateEngine({
    required bool powerOn,
    required double throttle,
    bool braking = false,
  }) async {
    _powerOn = powerOn;
    _braking = braking;
    _targetRpm = braking ? 0.0 : throttle.clamp(0.0, 1.0);
    try {
      if (!powerOn) {
        _targetRpm = 0.0;
        _currentRpm = 0.0;
        if (_engineRunning) {
          _engineRunning = false;
          await _engine.stop();
        }
        return;
      }
      if (!_engineRunning) {
        _engineRunning = true;
        final initVol = (_master * _car * 0.22).clamp(0.0, 1.0);
        await _engine.play(AssetSource('audio/engine_idle.wav'), volume: initVol);
        await _engine.setPlaybackRate(0.62);
      }
    } catch (e) {
      debugPrint('PRX Audio engine error: $e');
    }
  }

  /// Starts looping background music if `assets/audio/music.mp3` is provided.
  Future<void> setMusicEnabled(bool enabled) async {
    try {
      if (!enabled) {
        if (_musicRunning) {
          _musicRunning = false;
          await _music.stop();
        }
        return;
      }
      if (!_musicRunning) {
        _musicRunning = true;
        await _music.play(
          AssetSource('audio/music.mp3'),
          volume: (_master * 0.35).clamp(0.0, 1.0),
        );
      }
    } catch (_) {
      _musicRunning = false;
    }
  }

  void dispose() {
    _hornFadeTimer?.cancel();
    _rpmTimer?.cancel();
    try {
      _sfx.dispose();
      _brake.dispose();
      _ui.dispose();
      _horn.dispose();
      _engine.dispose();
      _music.dispose();
    } catch (_) {}
  }
}
