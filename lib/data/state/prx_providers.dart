import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/prx_tokens.dart';
import '../audio/prx_audio_service.dart';
import '../models/prx_models.dart';
import '../transport/car_transport.dart';
import '../transport/mock_car_transport.dart';

final audioServiceProvider = Provider<PrxAudioService>((ref) {
  final audio = PrxAudioService();
  ref.onDispose(audio.dispose);
  return audio;
});

/// Swap `MockCarTransport()` with `RealCarTransport(...)` when Wi-Fi protocol arrives.
final carTransportProvider = Provider<CarTransport>((ref) {
  final transport = MockCarTransport();
  ref.onDispose(transport.dispose);
  return transport;
});

final telemetryProvider = StreamProvider<CarTelemetry>((ref) {
  final transport = ref.watch(carTransportProvider);
  return transport.telemetryStream;
});

class ModeNotifier extends Notifier<PrxMode> {
  @override
  PrxMode build() => PrxMode.race;

  void setMode(PrxMode mode) => state = mode;
}

final modeProvider = NotifierProvider<ModeNotifier, PrxMode>(ModeNotifier.new);

class DriveCommandNotifier extends Notifier<DriveCommand> {
  @override
  DriveCommand build() => const DriveCommand();

  void _sync() {
    ref.read(carTransportProvider).sendCommand(state);
  }

  void setSteering(double value) {
    state = state.copyWith(steering: value.clamp(-1.0, 1.0));
    _sync();
  }

  void setThrottle(double value) {
    final prev = state.throttle;
    final next = value.clamp(0.0, 1.0);
    state = state.copyWith(throttle: next);
    final audio = ref.read(audioServiceProvider);
    audio.updateEngine(
      powerOn: state.carPowerOn,
      throttle: next,
      braking: state.brake > 0.1,
    );
    if (prev > 0.4 && next == 0 && state.carPowerOn) {
      audio.playBrakeDecel();
    }
    _sync();
  }

  void setBrake(double value) {
    final prev = state.brake;
    final next = value.clamp(0.0, 1.0);
    state = state.copyWith(brake: next);
    final audio = ref.read(audioServiceProvider);
    audio.updateEngine(
      powerOn: state.carPowerOn,
      throttle: state.throttle,
      braking: next > 0.1,
    );
    if (next > 0.1 && prev <= 0.1 && state.carPowerOn) {
      audio.playBrakeDecel();
    }
    _sync();
  }

  void toggleHeadlights() {
    state = state.copyWith(headlightsOn: !state.headlightsOn);
    ref.read(audioServiceProvider).playUiClick();
    _sync();
  }

  void setHorn(bool active) {
    state = state.copyWith(hornActive: active);
    ref.read(audioServiceProvider).setHorn(active);
    _sync();
  }

  void togglePower() {
    final turningOn = !state.carPowerOn;
    state = state.copyWith(carPowerOn: turningOn, throttle: 0);
    final audio = ref.read(audioServiceProvider);
    if (turningOn) {
      audio.playCarStart();
      audio.updateEngine(powerOn: true, throttle: 0);
    } else {
      audio.updateEngine(powerOn: false, throttle: 0);
      audio.playCarOff();
    }
    _sync();
  }

  void cycleSpeedLimit() {
    const steps = [40, 60, 80, 100];
    final idx = steps.indexOf(state.speedLimitPercent);
    final next = steps[(idx + 1) % steps.length];
    state = state.copyWith(speedLimitPercent: next);
    ref.read(audioServiceProvider).playUiClick();
    _sync();
  }

  void setMode(PrxMode mode) {
    state = state.copyWith(mode: mode);
    ref.read(modeProvider.notifier).setMode(mode);
    ref.read(audioServiceProvider).playModeSwitch();
    _sync();
  }
}

final driveCommandProvider =
    NotifierProvider<DriveCommandNotifier, DriveCommand>(DriveCommandNotifier.new);

class SettingsNotifier extends Notifier<PrxSettings> {
  @override
  PrxSettings build() => const PrxSettings();

  void update(PrxSettings Function(PrxSettings s) fn) {
    state = fn(state);
    ref.read(audioServiceProvider).updateVolumes(
          master: state.masterVolume,
          car: state.carVolume,
          sfx: state.sfxVolume,
          ui: state.uiVolume,
        );
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, PrxSettings>(SettingsNotifier.new);

class LobbyNotifier extends Notifier<LobbyState> {
  @override
  LobbyState build() => const LobbyState(
        roomCode: '4827',
        isHost: true,
        players: [
          Racer(
            id: 'you',
            name: 'You — Host',
            carId: 'PRX-4827',
            racesCount: 22,
            bestLap: '11.8 s',
            latencyMs: 24,
            signalLabel: 'Strong',
            status: RacerStatus.host,
            isYou: true,
            finishTime: '1:51.4',
          ),
          Racer(
            id: 'p2',
            name: 'Krishna',
            carId: 'PRX-5190',
            racesCount: 12,
            bestLap: '12.4 s',
            latencyMs: 38,
            signalLabel: 'Good',
            status: RacerStatus.ready,
            finishTime: '1:54.2',
          ),
          Racer(
            id: 'p3',
            name: 'Alpesh',
            carId: 'PRX-4560',
            racesCount: 22,
            bestLap: '12.1 s',
            latencyMs: 42,
            signalLabel: 'Good',
            status: RacerStatus.ready,
            finishTime: '1:56.8',
          ),
          Racer(
            id: 'p4',
            name: 'Tanish',
            carId: 'PRX-3902',
            racesCount: 8,
            bestLap: '13.8 s',
            latencyMs: 140,
            signalLabel: 'Weak',
            status: RacerStatus.ready,
            finishTime: '2:03.1',
          ),
        ],
      );

  void updateConfig(RaceConfig config) {
    state = state.copyWith(config: config);
  }

  void setAsHost(bool isHost) {
    state = state.copyWith(isHost: isHost);
  }

  void setRoomCode(String code) {
    state = state.copyWith(roomCode: code);
  }

  void kickPlayer(String id) {
    state = state.copyWith(
      players: state.players.where((p) => p.id != id).toList(),
    );
  }

  void togglePlayerReady(String id) {
    state = state.copyWith(
      players: state.players.map((p) {
        if (p.id != id || p.status == RacerStatus.host) return p;
        return p.copyWith(
          status: p.status == RacerStatus.ready
              ? RacerStatus.notReady
              : RacerStatus.ready,
        );
      }).toList(),
    );
  }
}

final lobbyProvider = NotifierProvider<LobbyNotifier, LobbyState>(LobbyNotifier.new);
