import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

enum PrxSfx { uiClick, modeSwitch, countdown, go }

/// Every method is safe to call even if init failed or a file is missing.
class PrxAudioService {
  final SoLoud _so = SoLoud.instance;

  static const _dir = 'assets/audio/';
  static const _engineFiles = [
    'engine_idle.wav',
    'engine_rpm_low.wav',
    'engine_rpm_mid.wav',
    'engine_rpm_high.wav',
  ];
  static const _otherFiles = [
    'car_start.wav', 'car_off.wav', 'brake_decel.wav', 'horn.wav',
    'music.mp3', 'ui_click.wav', 'mode_switch.wav',
    'countdown_beep.wav', 'go_tone.wav',
  ];

  final Map<String, AudioSource> _sources = {};
  final List<SoundHandle?> _engine = List.filled(4, null);
  SoundHandle? _horn;
  SoundHandle? _music;
  Timer? _ticker;
  Future<void>? _initFuture;

  double _master = 1, _car = 1, _sfx = 1, _ui = 1;
  double _targetRpm = 0, _rpm = 0, _gain = 0, _lastThrottle = 0;
  bool _engineOn = false, _wasBraking = false, _driving = false;
  int _startDelayTicks = 0;
  DateTime _lastPop = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    try {
      if (!_so.isInitialized) await _so.init();
    } catch (e) {
      debugPrint('PRX audio unavailable: $e');
      return;
    }
    for (final name in [..._engineFiles, ..._otherFiles]) {
      try {
        _sources[name] = await _so.loadAsset('$_dir$name');
      } catch (e) {
        debugPrint('PRX audio: skipped $name ($e)');
      }
    }
  }

  /// Wire these to the Riverpod sliders. All values are 0.0 to 1.0.
  void setVolumes({
    required double master,
    required double car,
    required double sfx,
    required double ui,
  }) {
    _master = master;
    _car = car;
    _sfx = sfx;
    _ui = ui;
    _applyMusicVolume();
    if (_valid(_horn)) _so.setVolume(_horn!, _master * _car);
  }

  // ---------- engine ----------

  void powerOn() {
    if (_engineOn) return;
    _engineOn = true;
    _targetRpm = _rpm = 0;
    _wasBraking = false;
    _startDelayTicks = 25; // let the starter play for ~0.75 s
    _oneShot('car_start.wav', _car);
    for (var i = 0; i < 4; i++) {
      if (_valid(_engine[i])) continue;
      final src = _sources[_engineFiles[i]];
      if (src == null) continue;
      final h = _so.play(src, volume: 0, looping: true);
      _so.setProtectVoice(h, true);
      _engine[i] = h;
    }
    _ticker ??= Timer.periodic(const Duration(milliseconds: 30), _tick);
  }

  void powerOff() {
    if (!_engineOn) return;
    _engineOn = false;
    _driving = false;
    _lastThrottle = 0;
    hornUp();
    _applyMusicVolume();
    _oneShot('car_off.wav', _car);
  }

  /// Call whenever throttle, brake or RPM changes. All values 0.0 to 1.0.
  void updateDrive({
    required double rpm,
    required double throttle,
    bool braking = false,
  }) {
    if (!_engineOn) return;
    // Gas revs the engine even if the reported RPM lags; brake drops it.
    _targetRpm = braking
        ? 0.0
        : math.max(rpm, throttle * 0.9).clamp(0.0, 1.0).toDouble();

    final released = _lastThrottle > 0.5 && throttle < 0.1 && _rpm > 0.35;
    final brakePressed = braking && !_wasBraking;
    final now = DateTime.now();
    if (brakePressed ||
        (released && now.difference(_lastPop).inMilliseconds > 600)) {
      _lastPop = now;
      _oneShot('brake_decel.wav', _car);
    }
    _lastThrottle = throttle;
    _wasBraking = braking;

    final driving = !braking && throttle > 0.05;
    if (driving != _driving) {
      _driving = driving;
      _applyMusicVolume();
    }
  }

  void _tick(Timer t) {
    if (_engineOn && _startDelayTicks > 0) {
      _startDelayTicks--;
      return;
    }
    _gain = (_gain + (_engineOn ? 0.06 : -0.08)).clamp(0.0, 1.0).toDouble();
    // Rev up quickly, fall slower, and drop fastest under braking.
    final rate = _targetRpm > _rpm ? 0.2 : (_wasBraking ? 0.25 : 0.08);
    _rpm += (_targetRpm - _rpm) * rate;

    // Equal-power crossfade between the two layers nearest the current RPM.
    final pos = _rpm * 3;
    final low = math.min(pos.floor(), 2);
    final mix = pos - low;

    for (var i = 0; i < 4; i++) {
      final h = _engine[i];
      if (!_valid(h)) continue;
      var weight = 0.0;
      if (i == low) weight = math.cos(mix * math.pi / 2);
      if (i == low + 1) weight = math.sin(mix * math.pi / 2);
      _so.setVolume(h!, weight * _gain * _master * _car);
      // Bend pitch around each layer's own RPM point.
      final speed = 1.0 + (_rpm - i / 3) * 0.35;
      _so.setRelativePlaySpeed(h, speed.clamp(0.8, 1.25).toDouble());
    }

    if (!_engineOn && _gain == 0) {
      for (var i = 0; i < 4; i++) {
        if (_valid(_engine[i])) unawaited(_so.stop(_engine[i]!));
        _engine[i] = null;
      }
      t.cancel();
      _ticker = null;
    }
  }

  // ---------- horn ----------

  void hornDown() {
    final src = _sources['horn.wav'];
    if (src == null) return;
    if (_valid(_horn)) unawaited(_so.stop(_horn!));
    _horn = _so.play(src, volume: _master * _car, looping: true);
    _so.setProtectVoice(_horn!, true);
  }

  /// Also call this from onTapCancel, or the horn can stick.
  void hornUp() {
    final h = _horn;
    _horn = null;
    if (!_valid(h)) return;
    const fade = Duration(milliseconds: 250);
    _so.fadeVolume(h!, 0, fade);
    _so.scheduleStop(h, fade);
  }

  // ---------- music and one-shots ----------

  double get _musicLevel => _master * _sfx * (_driving ? 0.3 : 0.5);

  void startMusic() {
    final src = _sources['music.mp3'];
    if (src == null || _valid(_music)) return;
    _music = _so.play(src, volume: _musicLevel, looping: true);
    _so.setProtectVoice(_music!, true);
  }

  void stopMusic() {
    if (_valid(_music)) unawaited(_so.stop(_music!));
    _music = null;
  }

  void _applyMusicVolume() {
    if (!_valid(_music)) return;
    _so.fadeVolume(_music!, _musicLevel, const Duration(milliseconds: 400));
  }

  void play(PrxSfx sfx) {
    final (file, volume) = switch (sfx) {
      PrxSfx.uiClick => ('ui_click.wav', _ui),
      PrxSfx.modeSwitch => ('mode_switch.wav', _ui),
      PrxSfx.countdown => ('countdown_beep.wav', _sfx),
      PrxSfx.go => ('go_tone.wav', _sfx),
    };
    _oneShot(file, volume);
  }

  void _oneShot(String file, double channel) {
    final src = _sources[file];
    if (src != null) _so.play(src, volume: _master * channel);
  }

  bool _valid(SoundHandle? h) =>
      h != null && _so.isInitialized && _so.getIsValidVoiceHandle(h);

  // ---------- lifecycle ----------

  /// Call from an AppLifecycleListener so nothing plays in the background.
  void setBackgrounded(bool hidden) {
    if (hidden) hornUp();
    for (final h in [..._engine, _music]) {
      if (_valid(h)) _so.setPause(h!, hidden);
    }
  }

  void dispose() {
    _ticker?.cancel();
    if (_so.isInitialized) _so.deinit();
    _sources.clear();
    _engine.fillRange(0, 4, null);
    _horn = _music = null;
    _ticker = null;
    _initFuture = null;
    _engineOn = false;
    _gain = 0;
  }
}
