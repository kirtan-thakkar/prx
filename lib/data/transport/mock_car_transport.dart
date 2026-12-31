import 'dart:async';
import 'dart:math';
import '../models/prx_models.dart';
import 'car_transport.dart';

/// Realistic simulated PRX car transport used until the real Wi-Fi protocol is plugged in.
class MockCarTransport implements CarTransport {
  MockCarTransport() {
    _timer = Timer.periodic(const Duration(milliseconds: 80), (_) => _tick());
  }

  final _controller = StreamController<CarTelemetry>.broadcast();
  final _rng = Random();
  Timer? _timer;
  CarTelemetry _telemetry = const CarTelemetry();
  DriveCommand _command = const DriveCommand();
  double _speedFloat = 0;

  @override
  Stream<CarTelemetry> get telemetryStream => _controller.stream;

  @override
  CarTelemetry get currentTelemetry => _telemetry;

  void _emit(CarTelemetry next) {
    _telemetry = next;
    if (!_controller.isClosed) {
      _controller.add(next);
    }
  }

  @override
  Future<void> connect({String? hotspotName}) async {
    final ssid = hotspotName ?? _telemetry.hotspotName;
    _emit(_telemetry.copyWith(
      hotspotName: ssid,
      connection: ConnectionStateStatus.connecting,
    ));
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    _emit(_telemetry.copyWith(
      hotspotName: ssid,
      connection: ConnectionStateStatus.connected,
      latencyMs: 24,
      signal: SignalStrength.strong,
      batteryPercent: _telemetry.batteryPercent < 10 ? 82 : _telemetry.batteryPercent,
      showReconnectedToast: false,
      latencySpike: false,
    ));
  }

  @override
  Future<void> parkAndDisconnect() async {
    _speedFloat = 0;
    _command = _command.copyWith(throttle: 0, brake: 1, steering: 0);
    _emit(_telemetry.copyWith(
      speed: 0,
      connection: ConnectionStateStatus.parked,
      showReconnectedToast: false,
      latencySpike: false,
    ));
  }

  @override
  void sendCommand(DriveCommand command) {
    _command = command;
    _emit(_telemetry.copyWith(
      headlightsOn: command.headlightsOn,
      carPowerOn: command.carPowerOn,
      speedLimitPercent: command.speedLimitPercent,
    ));
  }

  @override
  void setHotspotName(String name) {
    _emit(_telemetry.copyWith(hotspotName: name));
  }

  @override
  void triggerBatteryLevel(int percent) {
    final clamped = percent.clamp(0, 100);
    final autoLimit = clamped <= 8 ? 40 : _telemetry.speedLimitPercent;
    _emit(_telemetry.copyWith(
      batteryPercent: clamped,
      speedLimitPercent: autoLimit,
    ));
  }

  @override
  void triggerConnectionLost() {
    _speedFloat = 0;
    _emit(_telemetry.copyWith(
      speed: 0,
      connection: ConnectionStateStatus.connectionLost,
      signal: SignalStrength.lost,
      latencyMs: 999,
      showReconnectedToast: false,
    ));
  }

  @override
  void triggerReconnect() {
    _emit(_telemetry.copyWith(
      connection: ConnectionStateStatus.connected,
      signal: SignalStrength.strong,
      latencyMs: 26,
      latencySpike: false,
      showReconnectedToast: true,
    ));
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (!_controller.isClosed && _telemetry.showReconnectedToast) {
        _emit(_telemetry.copyWith(showReconnectedToast: false));
      }
    });
  }

  @override
  void toggleLatencySpike() {
    final spike = !_telemetry.latencySpike;
    _emit(_telemetry.copyWith(
      latencySpike: spike,
      latencyMs: spike ? 185 : 24,
      signal: spike ? SignalStrength.weak : SignalStrength.strong,
    ));
  }

  void _tick() {
    if (_telemetry.connection != ConnectionStateStatus.connected) return;

    final maxAllowed = _command.carPowerOn
        ? (_telemetry.isCriticalBattery ? 40.0 : _command.speedLimitPercent.toDouble())
        : 0.0;

    if (_command.throttle > 0.01 && _command.carPowerOn) {
      final target = _command.throttle * maxAllowed;
      _speedFloat += (target - _speedFloat) * 0.16;
    } else if (_command.brake > 0.01) {
      _speedFloat = max(0, _speedFloat - 6.5 * _command.brake);
    } else {
      _speedFloat = max(0, _speedFloat - 1.8);
    }

    final latency = _telemetry.latencySpike
        ? 165 + _rng.nextInt(45)
        : 20 + _rng.nextInt(12);

    _emit(_telemetry.copyWith(
      speed: _speedFloat.round().clamp(0, 100),
      latencyMs: latency,
    ));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}
