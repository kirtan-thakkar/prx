import '../models/prx_models.dart';

/// Swappable transport interface for the PRX Wi-Fi RC car.
/// When the real hotspot protocol (UDP / TCP / WebSocket / HTTP) is provided,
/// implement this class and swap it in `prx_providers.dart` without touching UI.
abstract class CarTransport {
  Stream<CarTelemetry> get telemetryStream;
  CarTelemetry get currentTelemetry;

  Future<void> connect({String? hotspotName});
  Future<void> parkAndDisconnect();
  void sendCommand(DriveCommand command);
  void setHotspotName(String name);

  // Simulation helpers (no-op on real hardware transport)
  void triggerBatteryLevel(int percent);
  void triggerConnectionLost();
  void triggerReconnect();
  void toggleLatencySpike();

  void dispose();
}
