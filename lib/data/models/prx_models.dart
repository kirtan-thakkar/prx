import '../../core/theme/prx_tokens.dart';

enum ControlLayoutType { steering, joystick1, joystick2 }

extension ControlLayoutTypeX on ControlLayoutType {
  String get label => switch (this) {
        ControlLayoutType.steering => 'Steering',
        ControlLayoutType.joystick1 => 'Joystick 1',
        ControlLayoutType.joystick2 => 'Joystick 2',
      };
}

enum ConnectionStateStatus { disconnected, connecting, connected, connectionLost, parked }

enum SignalStrength { strong, good, weak, lost }

extension SignalStrengthX on SignalStrength {
  String get label => switch (this) {
        SignalStrength.strong => 'STRONG',
        SignalStrength.good => 'GOOD',
        SignalStrength.weak => 'WEAK',
        SignalStrength.lost => 'LOST',
      };
}

enum RaceType { lap, endToEnd, drag }

extension RaceTypeX on RaceType {
  String get label => switch (this) {
        RaceType.lap => 'LAP RACE',
        RaceType.endToEnd => 'END TO END',
        RaceType.drag => 'DRAG RACE',
      };
}

enum GyroPreset { low, medium, high, manual }

class DriveCommand {
  const DriveCommand({
    this.steering = 0.0, // -1.0 left .. 1.0 right
    this.throttle = 0.0, // 0.0 .. 1.0
    this.brake = 0.0, // 0.0 .. 1.0
    this.headlightsOn = false,
    this.hornActive = false,
    this.mode = PrxMode.race,
    this.speedLimitPercent = 100,
    this.carPowerOn = true,
  });

  final double steering;
  final double throttle;
  final double brake;
  final bool headlightsOn;
  final bool hornActive;
  final PrxMode mode;
  final int speedLimitPercent;
  final bool carPowerOn;

  DriveCommand copyWith({
    double? steering,
    double? throttle,
    double? brake,
    bool? headlightsOn,
    bool? hornActive,
    PrxMode? mode,
    int? speedLimitPercent,
    bool? carPowerOn,
  }) {
    return DriveCommand(
      steering: steering ?? this.steering,
      throttle: throttle ?? this.throttle,
      brake: brake ?? this.brake,
      headlightsOn: headlightsOn ?? this.headlightsOn,
      hornActive: hornActive ?? this.hornActive,
      mode: mode ?? this.mode,
      speedLimitPercent: speedLimitPercent ?? this.speedLimitPercent,
      carPowerOn: carPowerOn ?? this.carPowerOn,
    );
  }
}

class CarTelemetry {
  const CarTelemetry({
    this.speed = 0,
    this.batteryPercent = 82,
    this.latencyMs = 24,
    this.signal = SignalStrength.strong,
    this.connection = ConnectionStateStatus.disconnected,
    this.hotspotName = 'PRX-4827',
    this.headlightsOn = false,
    this.carPowerOn = true,
    this.speedLimitPercent = 100,
    this.raceGateReady = true,
    this.showReconnectedToast = false,
    this.latencySpike = false,
  });

  final int speed;
  final int batteryPercent;
  final int latencyMs;
  final SignalStrength signal;
  final ConnectionStateStatus connection;
  final String hotspotName;
  final bool headlightsOn;
  final bool carPowerOn;
  final int speedLimitPercent;
  final bool raceGateReady;
  final bool showReconnectedToast;
  final bool latencySpike;

  bool get isLowBattery => batteryPercent <= 20 && batteryPercent > 8;
  bool get isCriticalBattery => batteryPercent <= 8;

  CarTelemetry copyWith({
    int? speed,
    int? batteryPercent,
    int? latencyMs,
    SignalStrength? signal,
    ConnectionStateStatus? connection,
    String? hotspotName,
    bool? headlightsOn,
    bool? carPowerOn,
    int? speedLimitPercent,
    bool? raceGateReady,
    bool? showReconnectedToast,
    bool? latencySpike,
  }) {
    return CarTelemetry(
      speed: speed ?? this.speed,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      latencyMs: latencyMs ?? this.latencyMs,
      signal: signal ?? this.signal,
      connection: connection ?? this.connection,
      hotspotName: hotspotName ?? this.hotspotName,
      headlightsOn: headlightsOn ?? this.headlightsOn,
      carPowerOn: carPowerOn ?? this.carPowerOn,
      speedLimitPercent: speedLimitPercent ?? this.speedLimitPercent,
      raceGateReady: raceGateReady ?? this.raceGateReady,
      showReconnectedToast: showReconnectedToast ?? this.showReconnectedToast,
      latencySpike: latencySpike ?? this.latencySpike,
    );
  }
}

class PrxSettings {
  const PrxSettings({
    this.driverName = 'Alpesh',
    this.hotspotName = 'PRX-4827',
    this.controlLayout = ControlLayoutType.steering,
    this.swapControls = false,
    this.dynamicJoystick = true,
    this.controlScale = 1.0,
    this.masterVolume = 80,
    this.carVolume = 100,
    this.sfxVolume = 75,
    this.uiVolume = 60,
    this.engineSoundPreset = 'V8 Turbo',
    this.hapticsAuto = true,
    this.hapticCarHit = true,
    this.hapticEngineHum = true,
    this.hapticTyreImpact = true,
    this.hapticBrake = true,
    this.hapticAccel = true,
    this.hapticDrift = true,
    this.gyroPreset = GyroPreset.medium,
    this.steeringSensitivity = 80,
    this.driftAssist = true,
    this.headlightBrightness = 80,
    this.underglowEnabled = true,
    this.brakeLightsEnabled = true,
    this.language = 'English',
  });

  final String driverName;
  final String hotspotName;
  final ControlLayoutType controlLayout;
  final bool swapControls;
  final bool dynamicJoystick;
  final double controlScale;
  final double masterVolume;
  final double carVolume;
  final double sfxVolume;
  final double uiVolume;
  final String engineSoundPreset;
  final bool hapticsAuto;
  final bool hapticCarHit;
  final bool hapticEngineHum;
  final bool hapticTyreImpact;
  final bool hapticBrake;
  final bool hapticAccel;
  final bool hapticDrift;
  final GyroPreset gyroPreset;
  final double steeringSensitivity;
  final bool driftAssist;
  final double headlightBrightness;
  final bool underglowEnabled;
  final bool brakeLightsEnabled;
  final String language;

  PrxSettings copyWith({
    String? driverName,
    String? hotspotName,
    ControlLayoutType? controlLayout,
    bool? swapControls,
    bool? dynamicJoystick,
    double? controlScale,
    double? masterVolume,
    double? carVolume,
    double? sfxVolume,
    double? uiVolume,
    String? engineSoundPreset,
    bool? hapticsAuto,
    bool? hapticCarHit,
    bool? hapticEngineHum,
    bool? hapticTyreImpact,
    bool? hapticBrake,
    bool? hapticAccel,
    bool? hapticDrift,
    GyroPreset? gyroPreset,
    double? steeringSensitivity,
    bool? driftAssist,
    double? headlightBrightness,
    bool? underglowEnabled,
    bool? brakeLightsEnabled,
    String? language,
  }) {
    return PrxSettings(
      driverName: driverName ?? this.driverName,
      hotspotName: hotspotName ?? this.hotspotName,
      controlLayout: controlLayout ?? this.controlLayout,
      swapControls: swapControls ?? this.swapControls,
      dynamicJoystick: dynamicJoystick ?? this.dynamicJoystick,
      controlScale: controlScale ?? this.controlScale,
      masterVolume: masterVolume ?? this.masterVolume,
      carVolume: carVolume ?? this.carVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      uiVolume: uiVolume ?? this.uiVolume,
      engineSoundPreset: engineSoundPreset ?? this.engineSoundPreset,
      hapticsAuto: hapticsAuto ?? this.hapticsAuto,
      hapticCarHit: hapticCarHit ?? this.hapticCarHit,
      hapticEngineHum: hapticEngineHum ?? this.hapticEngineHum,
      hapticTyreImpact: hapticTyreImpact ?? this.hapticTyreImpact,
      hapticBrake: hapticBrake ?? this.hapticBrake,
      hapticAccel: hapticAccel ?? this.hapticAccel,
      hapticDrift: hapticDrift ?? this.hapticDrift,
      gyroPreset: gyroPreset ?? this.gyroPreset,
      steeringSensitivity: steeringSensitivity ?? this.steeringSensitivity,
      driftAssist: driftAssist ?? this.driftAssist,
      headlightBrightness: headlightBrightness ?? this.headlightBrightness,
      underglowEnabled: underglowEnabled ?? this.underglowEnabled,
      brakeLightsEnabled: brakeLightsEnabled ?? this.brakeLightsEnabled,
      language: language ?? this.language,
    );
  }
}

class RaceConfig {
  const RaceConfig({
    this.type = RaceType.lap,
    this.laps = 5,
    this.lapTimeLimitMin = 4,
    this.endToEndDurationMin = 2,
    this.gates = 2,
    this.dragTimeoutSec = 30,
    this.randomizeGo = true,
    this.earliestGreenSec = 1.0,
    this.latestGreenSec = 3.0,
  });

  final RaceType type;
  final int laps;
  final int lapTimeLimitMin;
  final int endToEndDurationMin;
  final int gates;
  final int dragTimeoutSec;
  final bool randomizeGo;
  final double earliestGreenSec;
  final double latestGreenSec;

  String get summary => switch (type) {
        RaceType.lap => 'Lap race · $laps laps · max $lapTimeLimitMin min · green ${earliestGreenSec.toStringAsFixed(0)}–${latestGreenSec.toStringAsFixed(0)} s',
        RaceType.endToEnd => 'End to end · $endToEndDurationMin min · $gates gates · green ${earliestGreenSec.toStringAsFixed(0)}–${latestGreenSec.toStringAsFixed(0)} s',
        RaceType.drag => 'Drag race · 1 run · timeout ${dragTimeoutSec}s · green ${earliestGreenSec.toStringAsFixed(1)}–${latestGreenSec.toStringAsFixed(1)} s',
      };

  RaceConfig copyWith({
    RaceType? type,
    int? laps,
    int? lapTimeLimitMin,
    int? endToEndDurationMin,
    int? gates,
    int? dragTimeoutSec,
    bool? randomizeGo,
    double? earliestGreenSec,
    double? latestGreenSec,
  }) {
    return RaceConfig(
      type: type ?? this.type,
      laps: laps ?? this.laps,
      lapTimeLimitMin: lapTimeLimitMin ?? this.lapTimeLimitMin,
      endToEndDurationMin: endToEndDurationMin ?? this.endToEndDurationMin,
      gates: gates ?? this.gates,
      dragTimeoutSec: dragTimeoutSec ?? this.dragTimeoutSec,
      randomizeGo: randomizeGo ?? this.randomizeGo,
      earliestGreenSec: earliestGreenSec ?? this.earliestGreenSec,
      latestGreenSec: latestGreenSec ?? this.latestGreenSec,
    );
  }
}

enum RacerStatus { host, ready, notReady, disconnected }

class Racer {
  const Racer({
    required this.id,
    required this.name,
    required this.carId,
    required this.racesCount,
    required this.bestLap,
    required this.latencyMs,
    required this.signalLabel,
    required this.status,
    this.isYou = false,
    this.finishTime = '—',
  });

  final String id;
  final String name;
  final String carId;
  final int racesCount;
  final String bestLap;
  final int latencyMs;
  final String signalLabel;
  final RacerStatus status;
  final bool isYou;
  final String finishTime;

  Racer copyWith({RacerStatus? status, String? finishTime}) {
    return Racer(
      id: id,
      name: name,
      carId: carId,
      racesCount: racesCount,
      bestLap: bestLap,
      latencyMs: latencyMs,
      signalLabel: signalLabel,
      status: status ?? this.status,
      isYou: isYou,
      finishTime: finishTime ?? this.finishTime,
    );
  }
}

class LobbyState {
  const LobbyState({
    this.roomCode = '4827',
    this.isHost = true,
    this.config = const RaceConfig(),
    this.players = const [],
  });

  final String roomCode;
  final bool isHost;
  final RaceConfig config;
  final List<Racer> players;

  bool get allReady => players.every(
        (p) => p.status == RacerStatus.host || p.status == RacerStatus.ready,
      );

  int get readyCount => players
      .where((p) => p.status == RacerStatus.host || p.status == RacerStatus.ready)
      .length;

  LobbyState copyWith({
    String? roomCode,
    bool? isHost,
    RaceConfig? config,
    List<Racer>? players,
  }) {
    return LobbyState(
      roomCode: roomCode ?? this.roomCode,
      isHost: isHost ?? this.isHost,
      config: config ?? this.config,
      players: players ?? this.players,
    );
  }
}
