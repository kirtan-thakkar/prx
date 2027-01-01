import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/prx_theme.dart';
import '../../core/theme/prx_tokens.dart';
import '../../core/theme/prx_typography.dart';
import '../../core/widgets/prx_widgets.dart';
import '../../data/audio/prx_audio_service.dart';
import '../../data/models/prx_models.dart';
import '../../data/state/prx_providers.dart';

/// R1 / R2 · Race mode entry v2 (Player stats + Join / Host / Rejoin).
class RaceModeScreen extends ConsumerWidget {
  const RaceModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final telemetry = ref.watch(telemetryProvider).value ??
        ref.read(carTransportProvider).currentTelemetry;

    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  PrxBackButton(onTap: () => context.pop()),
                  const SizedBox(width: 12),
                  Text('RACE MODE', style: PrxTypography.title()),
                  const Spacer(),
                  PrxStatusChip(
                    icon: Icons.sensors_rounded,
                    label:
                        '${settings.driverName.toUpperCase()} · ${settings.hotspotName} · ${telemetry.raceGateReady ? "Race Gate ready" : "Gate offline"}',
                    iconColor: telemetry.raceGateReady ? PrxColors.success : PrxColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Row(
                  children: [
                    // Player stats card (blue/navy gradient matching R1)
                    Expanded(
                      flex: 5,
                      child: PrxChamferCard(
                        cut: 16,
                        borderColor: const Color(0xFF4A71C7),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1F3E7A), Color(0xFF0E1B36)],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('PLAYER STATS', style: PrxTypography.sectionHeading()),
                            const Row(
                              children: [
                                Expanded(child: _StatTile(value: '22', label: 'RACES')),
                                Expanded(child: _StatTile(value: '22', label: 'LAPS COMPLETED')),
                              ],
                            ),
                            const Row(
                              children: [
                                Expanded(child: _StatTile(value: '20', label: 'RACES HOSTED')),
                                Expanded(child: _StatTile(value: '1M 54S', label: 'AVG RACE TIME')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),

                    // Right action cards
                    Expanded(
                      flex: 5,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _RaceActionCard(
                            title: 'JOIN A RACE',
                            subtitle: 'Enter the 4-digit code from the host',
                            icon: Icons.login_rounded,
                            color: const Color(0xFFFF7A00),
                            onTap: () => context.push('/race/join'),
                          ),
                          const SizedBox(height: 12),
                          _RaceActionCard(
                            title: 'HOST A RACE',
                            subtitle: 'Create a room and set up the Race Gate',
                            icon: Icons.flag_rounded,
                            color: PrxColors.chassisNavy,
                            onTap: () => context.push('/race/settings'),
                          ),
                          const SizedBox(height: 12),
                          PrxButton(
                            label: 'Rejoin room 4827',
                            icon: Icons.history_rounded,
                            outlined: true,
                            onPressed: () {
                              ref.read(lobbyProvider.notifier).setAsHost(false);
                              context.push('/race/lobby');
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: PrxTypography.telemetryValue(color: Colors.white).copyWith(fontSize: 28)),
        Text(label, style: PrxTypography.caption(color: const Color(0xFFB3C7EE))),
      ],
    );
  }
}

class _RaceActionCard extends StatelessWidget {
  const _RaceActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: PrxChamferCard(
        cut: 12,
        color: color,
        borderColor: Colors.white.withValues(alpha: 0.25),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: PrxTypography.overlayHeading().copyWith(fontSize: 18)),
                  Text(subtitle, style: PrxTypography.meta(color: Colors.white.withValues(alpha: 0.9))),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 26),
          ],
        ),
      ),
    );
  }
}

/// J1 / J2 / J3 · Custom landscape in-page numeric keypad (no system keyboard).
class JoinRaceScreen extends ConsumerStatefulWidget {
  const JoinRaceScreen({super.key});

  @override
  ConsumerState<JoinRaceScreen> createState() => _JoinRaceScreenState();
}

class _JoinRaceScreenState extends ConsumerState<JoinRaceScreen> {
  String _code = '';
  bool _joining = false;
  String? _error;

  void _press(String key) {
    if (_joining) return;
    setState(() {
      _error = null;
      if (key == 'clr') {
        _code = '';
      } else if (key == 'back') {
        if (_code.isNotEmpty) _code = _code.substring(0, _code.length - 1);
      } else if (_code.length < 4) {
        _code += key;
      }
    });
  }

  Future<void> _submit() async {
    if (_code.length != 4 || _joining) return;
    setState(() {
      _joining = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    if (_code == '0000') {
      setState(() {
        _joining = false;
        _error = 'Room $_code not found — check the code with the host.';
      });
      return;
    }
    ref.read(lobbyProvider.notifier)
      ..setAsHost(false)
      ..setRoomCode(_code);
    context.pushReplacement('/race/lobby');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  PrxBackButton(onTap: () => context.pop()),
                  const SizedBox(width: 12),
                  Text('ENTER THE CODE', style: PrxTypography.title()),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Row(
                  children: [
                    // Left: 4-digit code slots + status
                    Expanded(
                      flex: 5,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(4, (i) {
                              final ch = i < _code.length ? _code[i] : '–';
                              final active = i == _code.length;
                              return Container(
                                width: 64,
                                height: 74,
                                margin: const EdgeInsets.symmetric(horizontal: 6),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: PrxColors.surfacePanel,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _error != null
                                        ? PrxColors.danger
                                        : active
                                            ? context.prx.accent
                                            : PrxColors.borderDefault,
                                    width: active ? 2 : 1,
                                  ),
                                ),
                                child: Text(
                                  ch,
                                  style: PrxTypography.telemetryValue(
                                    color: i < _code.length
                                        ? PrxColors.telemetryYellow
                                        : PrxColors.textTertiary,
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 14),
                          if (_joining)
                            Text('FINDING ROOM $_code...', style: PrxTypography.caption(color: PrxColors.telemetryYellow))
                          else if (_error != null)
                            Text(_error!, style: PrxTypography.caption(color: PrxColors.danger), textAlign: TextAlign.center)
                          else
                            Text('It’s on the host’s lobby screen (try 4827)', style: PrxTypography.meta()),
                          const SizedBox(height: 16),
                          PrxButton(
                            label: _joining ? 'Joining...' : 'Join room',
                            color: const Color(0xFFFF7A00),
                            trailingChevron: !_joining,
                            onPressed: _code.length == 4 && !_joining ? _submit : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),

                    // Right: numeric keypad
                    Expanded(
                      flex: 5,
                      child: GridView.count(
                        crossAxisCount: 3,
                        childAspectRatio: 2.0,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'clr', '0', 'back'])
                            InkWell(
                              onTap: () => _press(k),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: k == 'clr' || k == 'back'
                                      ? PrxColors.surfaceRaised
                                      : PrxColors.surfacePanel,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: PrxColors.borderDefault),
                                ),
                                child: k == 'back'
                                    ? const Icon(Icons.backspace_outlined, color: Colors.white, size: 20)
                                    : Text(
                                        k.toUpperCase(),
                                        style: PrxTypography.sectionHeading(),
                                      ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// RS1 / RS2 / RS3 · Host Race Settings (Lap · End to end · Drag).
class RaceSettingsScreen extends ConsumerWidget {
  const RaceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lobby = ref.watch(lobbyProvider);
    final cfg = lobby.config;
    final update = ref.read(lobbyProvider.notifier).updateConfig;
    final prx = context.prx;

    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            children: [
              Row(
                children: [
                  PrxBackButton(onTap: () => context.pop()),
                  const SizedBox(width: 12),
                  Text('RACE SETTINGS', style: PrxTypography.title()),
                  const Spacer(),
                  PrxButton(
                    label: 'Reset',
                    compact: true,
                    outlined: true,
                    onPressed: () => update(const RaceConfig()),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3 race-type tabs
              Row(
                children: [
                  for (final t in RaceType.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          onTap: () => update(cfg.copyWith(type: t)),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: cfg.type == t ? prx.accent : PrxColors.surfaceRaised,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: cfg.type == t ? Colors.white : PrxColors.borderDefault,
                              ),
                            ),
                            child: Text(t.label, style: PrxTypography.tab()),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Two side-by-side cards (RS1/RS2/RS3)
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: PrxChamferCard(
                        cut: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cfg.type == RaceType.drag ? 'DRAG RUN' : 'RACE LENGTH',
                              style: PrxTypography.sectionHeading(color: prx.accentHover),
                            ),
                            const SizedBox(height: 16),
                            if (cfg.type == RaceType.lap) ...[
                              PrxStepper(
                                label: 'Number of laps',
                                valueText: '${cfg.laps}',
                                onDecrement: cfg.laps > 1 ? () => update(cfg.copyWith(laps: cfg.laps - 1)) : null,
                                onIncrement: cfg.laps < 20 ? () => update(cfg.copyWith(laps: cfg.laps + 1)) : null,
                              ),
                              const SizedBox(height: 14),
                              PrxStepper(
                                label: 'Time limit',
                                valueText: '${cfg.lapTimeLimitMin} MIN',
                                onDecrement: cfg.lapTimeLimitMin > 1 ? () => update(cfg.copyWith(lapTimeLimitMin: cfg.lapTimeLimitMin - 1)) : null,
                                onIncrement: cfg.lapTimeLimitMin < 30 ? () => update(cfg.copyWith(lapTimeLimitMin: cfg.lapTimeLimitMin + 1)) : null,
                              ),
                            ] else if (cfg.type == RaceType.endToEnd) ...[
                              PrxStepper(
                                label: 'Duration',
                                valueText: '${cfg.endToEndDurationMin} MIN',
                                onDecrement: cfg.endToEndDurationMin > 1 ? () => update(cfg.copyWith(endToEndDurationMin: cfg.endToEndDurationMin - 1)) : null,
                                onIncrement: cfg.endToEndDurationMin < 60 ? () => update(cfg.copyWith(endToEndDurationMin: cfg.endToEndDurationMin + 1)) : null,
                              ),
                              const SizedBox(height: 14),
                              PrxStepper(
                                label: 'Gates',
                                valueText: '${cfg.gates} GATES',
                                onDecrement: cfg.gates > 2 ? () => update(cfg.copyWith(gates: cfg.gates - 1)) : null,
                                onIncrement: cfg.gates < 8 ? () => update(cfg.copyWith(gates: cfg.gates + 1)) : null,
                              ),
                            ] else ...[
                              PrxStepper(
                                label: 'Timeout',
                                valueText: '${cfg.dragTimeoutSec} S',
                                onDecrement: cfg.dragTimeoutSec > 10 ? () => update(cfg.copyWith(dragTimeoutSec: cfg.dragTimeoutSec - 5)) : null,
                                onIncrement: cfg.dragTimeoutSec < 120 ? () => update(cfg.copyWith(dragTimeoutSec: cfg.dragTimeoutSec + 5)) : null,
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(child: Text('LAPS', style: PrxTypography.caption())),
                                  Text('1 RUN', style: PrxTypography.bodyStrong()),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: PrxChamferCard(
                        cut: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('START LIGHTS', style: PrxTypography.sectionHeading(color: prx.accentHover)),
                            const SizedBox(height: 8),
                            PrxToggleRow(
                              label: 'Randomize GO',
                              value: cfg.randomizeGo,
                              onChanged: (v) => update(cfg.copyWith(randomizeGo: v)),
                            ),
                            const SizedBox(height: 8),
                            PrxStepper(
                              label: 'Earliest green',
                              valueText: '${cfg.earliestGreenSec.toStringAsFixed(1)} S',
                              onDecrement: cfg.earliestGreenSec > 0.5
                                  ? () => update(cfg.copyWith(earliestGreenSec: cfg.earliestGreenSec - 0.5))
                                  : null,
                              onIncrement: cfg.earliestGreenSec < cfg.latestGreenSec - 0.5
                                  ? () => update(cfg.copyWith(earliestGreenSec: cfg.earliestGreenSec + 0.5))
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            PrxStepper(
                              label: 'Latest green',
                              valueText: '${cfg.latestGreenSec.toStringAsFixed(1)} S',
                              onDecrement: cfg.latestGreenSec > cfg.earliestGreenSec + 0.5
                                  ? () => update(cfg.copyWith(latestGreenSec: cfg.latestGreenSec - 0.5))
                                  : null,
                              onIncrement: cfg.latestGreenSec < 6.0
                                  ? () => update(cfg.copyWith(latestGreenSec: cfg.latestGreenSec + 0.5))
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Footer bar
              Row(
                children: [
                  PrxButton(label: 'Back', outlined: true, onPressed: () => context.pop()),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(cfg.summary, style: PrxTypography.meta(), overflow: TextOverflow.ellipsis),
                  ),
                  PrxButton(
                    label: 'Create room',
                    trailingChevron: true,
                    onPressed: () {
                      ref.read(lobbyProvider.notifier).setAsHost(true);
                      context.push('/race/lobby');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// V10 / V11 / S17–S20 · Race Lobby (host & participant).
class RaceLobbyScreen extends ConsumerWidget {
  const RaceLobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lobby = ref.watch(lobbyProvider);
    final prx = context.prx;

    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            children: [
              Row(
                children: [
                  PrxBackButton(onTap: () => context.pop()),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('LOBBY', style: PrxTypography.title()),
                      Text(lobby.config.summary, style: PrxTypography.meta()),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: PrxColors.telemetryYellow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'ROOM ${lobby.roomCode}',
                      style: PrxTypography.button(color: PrxColors.textOnWarning),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (lobby.isHost)
                    IconButton(
                      onPressed: () => context.push('/race/settings'),
                      icon: const Icon(Icons.settings_rounded, color: Colors.white),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: lobby.players.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final p = lobby.players[index];
                    final isHostRow = p.status == RacerStatus.host;
                    return InkWell(
                      onTap: () => _showPlayerDetails(context, ref, p, lobby.isHost),
                      child: PrxChamferCard(
                        cut: 10,
                        color: isHostRow ? prx.accentSubtle : PrxColors.surfacePanel,
                        borderColor: isHostRow ? prx.accent : PrxColors.borderDefault,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Icon(Icons.person_rounded, color: isHostRow ? prx.accent : Colors.white),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, style: PrxTypography.bodyStrong()),
                                  Text(
                                    '${p.carId} · ${p.racesCount} races · ${p.latencyMs} ms',
                                    style: PrxTypography.meta(),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              switch (p.status) {
                                RacerStatus.host => 'HOST',
                                RacerStatus.ready => 'READY',
                                RacerStatus.notReady => 'NOT READY',
                                RacerStatus.disconnected => 'OFFLINE',
                              },
                              style: PrxTypography.caption(
                                color: switch (p.status) {
                                  RacerStatus.host => prx.accentHover,
                                  RacerStatus.ready => PrxColors.success,
                                  RacerStatus.notReady => PrxColors.warning,
                                  RacerStatus.disconnected => PrxColors.danger,
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  PrxButton(
                    label: lobby.isHost ? 'Close room' : 'Leave',
                    outlined: true,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      lobby.allReady
                          ? 'All ${lobby.players.length} racers ready'
                          : '${lobby.readyCount} of ${lobby.players.length} ready',
                      style: PrxTypography.caption(
                        color: lobby.allReady ? PrxColors.success : PrxColors.warning,
                      ),
                    ),
                  ),
                  if (lobby.isHost)
                    PrxButton(
                      label: 'Start race',
                      trailingChevron: true,
                      onPressed: lobby.allReady ? () => context.push('/race/countdown') : null,
                    )
                  else
                    PrxButton(
                      label: 'Toggle ready',
                      color: PrxColors.success,
                      textColor: PrxColors.textOnWarning,
                      onPressed: () => ref.read(lobbyProvider.notifier).togglePlayerReady('p2'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPlayerDetails(BuildContext context, WidgetRef ref, Racer p, bool viewerIsHost) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: PrxColors.surfacePanel,
        title: Text(p.name.toUpperCase(), style: PrxTypography.sectionHeading()),
        content: Text(
          'Car: ${p.carId}\nRaces: ${p.racesCount}\nBest lap: ${p.bestLap}\nSignal: ${p.signalLabel} · ${p.latencyMs} ms',
          style: PrxTypography.body(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          if (viewerIsHost && p.status != RacerStatus.host)
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: PrxColors.danger),
              onPressed: () {
                ref.read(lobbyProvider.notifier).kickPlayer(p.id);
                Navigator.pop(context);
              },
              child: const Text('Kick player'),
            ),
        ],
      ),
    );
  }
}

/// S21 / S22 · Start lights countdown → GO! → Live Race HUD.
class RaceCountdownScreen extends ConsumerStatefulWidget {
  const RaceCountdownScreen({super.key});

  @override
  ConsumerState<RaceCountdownScreen> createState() => _RaceCountdownScreenState();
}

class _RaceCountdownScreenState extends ConsumerState<RaceCountdownScreen> {
  int _lit = 1;
  bool _go = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    ref.read(audioServiceProvider).play(PrxSfx.countdown);
    _timer = Timer.periodic(const Duration(milliseconds: 700), (t) {
      if (!mounted) return;
      if (_lit < 5) {
        setState(() => _lit++);
        ref.read(audioServiceProvider).play(PrxSfx.countdown);
      } else if (!_go) {
        setState(() => _go = true);
        ref.read(audioServiceProvider).play(PrxSfx.go);
      } else {
        t.cancel();
        context.go('/race/live');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(5, (i) {
                final color = _go
                    ? PrxColors.success
                    : i < _lit
                        ? PrxColors.danger
                        : PrxColors.surfaceRaised;
                return Container(
                  width: 44,
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    boxShadow: color != PrxColors.surfaceRaised
                        ? [BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 24)]
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            Text(
              _go ? 'GO!' : 'GET READY',
              style: PrxTypography.hero(
                color: _go ? PrxColors.success : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// S25 / V12 · Race Results & Leaderboard.
class RaceResultsScreen extends ConsumerWidget {
  const RaceResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(lobbyProvider).players;

    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.emoji_events_rounded, color: PrxColors.telemetryYellow, size: 32),
                  const SizedBox(width: 10),
                  Text('LEADERBOARD', style: PrxTypography.title()),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: players.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final p = players[i];
                    return PrxChamferCard(
                      cut: 10,
                      borderColor: i == 0 ? PrxColors.telemetryYellow : PrxColors.borderDefault,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Text(
                            '#${i + 1}',
                            style: PrxTypography.sectionHeading(
                              color: i == 0 ? PrxColors.telemetryYellow : PrxColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(child: Text(p.name, style: PrxTypography.bodyStrong())),
                          Text('BEST ${p.bestLap}', style: PrxTypography.meta()),
                          const SizedBox(width: 20),
                          Text(p.finishTime, style: PrxTypography.telemetryChip(color: PrxColors.telemetryYellow)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  PrxButton(label: 'Back to cockpit', outlined: true, onPressed: () => context.go('/cockpit')),
                  const SizedBox(width: 12),
                  PrxButton(label: 'Race again', onPressed: () => context.go('/race/lobby')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
