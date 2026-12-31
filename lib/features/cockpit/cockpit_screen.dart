import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/prx_theme.dart';
import '../../core/theme/prx_tokens.dart';
import '../../core/theme/prx_typography.dart';
import '../../core/widgets/prx_widgets.dart';
import '../../data/models/prx_models.dart';
import '../../data/state/prx_providers.dart';
import 'cockpit_chassis_painter.dart';
import 'cockpit_controls.dart';

/// S04a/b/c + V01 + S05–S11 · Main landscape driving cockpit HUD.
class CockpitScreen extends ConsumerWidget {
  const CockpitScreen({super.key, this.inRaceMode = false});

  final bool inRaceMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prx = context.prx;
    final mode = ref.watch(modeProvider);
    final settings = ref.watch(settingsProvider);
    final cmd = ref.watch(driveCommandProvider);
    final telemetry = ref.watch(telemetryProvider).value ??
        ref.read(carTransportProvider).currentTelemetry;

    final leftSide = settings.swapControls
        ? _buildPedalsOrRightControl(ref, settings.controlLayout, settings.controlScale)
        : _buildSteeringOrLeftControl(ref, settings.controlLayout, settings.controlScale);
    final rightSide = settings.swapControls
        ? _buildSteeringOrLeftControl(ref, settings.controlLayout, settings.controlScale)
        : _buildPedalsOrRightControl(ref, settings.controlLayout, settings.controlScale);

    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Curved cockpit chassis
          CustomPaint(
            painter: CockpitChassisPainter(rimColor: prx.chassisRim),
          ),

          // Top mode switcher housing (Drift · Race · Casual)
          Align(
            alignment: Alignment.topCenter,
            child: _ModeSwitcherBar(
              currentMode: mode,
              onSelect: (m) {
                ref.read(driveCommandProvider.notifier).setMode(m);
                if (m == PrxMode.race && !inRaceMode) {
                  // Stay on cockpit theme; Race mode hub is accessed via the flag badge tap.
                }
              },
              onOpenRaceHub: () => context.push('/race'),
            ),
          ),

          // Top-left battery & top-right fullscreen corner badges
          Positioned(
            top: 10,
            left: 14,
            child: Icon(
              telemetry.isCriticalBattery || telemetry.isLowBattery
                  ? Icons.battery_alert_rounded
                  : Icons.local_gas_station_rounded,
              color: telemetry.isCriticalBattery
                  ? PrxColors.danger
                  : telemetry.isLowBattery
                      ? PrxColors.warning
                      : PrxColors.success,
              size: 24,
            ),
          ),
          Positioned(
            top: 10,
            right: 14,
            child: InkWell(
              onTap: () => SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
              child: const Icon(Icons.fullscreen_rounded, color: Colors.white, size: 24),
            ),
          ),

          // Telemetry status pills (V01 + S04)
          Positioned(
            top: 56,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PrxStatusChip(
                  icon: telemetry.isCriticalBattery
                      ? Icons.battery_alert_rounded
                      : Icons.battery_charging_full_rounded,
                  label: '${telemetry.batteryPercent}%',
                  iconColor: telemetry.isCriticalBattery
                      ? PrxColors.danger
                      : telemetry.isLowBattery
                          ? PrxColors.warning
                          : Colors.white,
                  borderColor: telemetry.isCriticalBattery
                      ? PrxColors.danger
                      : PrxColors.borderDefault,
                ),
                const SizedBox(width: 8),
                PrxStatusChip(
                  icon: Icons.monitor_heart_rounded,
                  label: '${telemetry.latencyMs} MS',
                  iconColor: telemetry.latencySpike ? PrxColors.warning : PrxColors.success,
                  borderColor: telemetry.latencySpike ? PrxColors.warning : PrxColors.borderDefault,
                  onTap: () => ref.read(carTransportProvider).toggleLatencySpike(),
                ),
                const SizedBox(width: 8),
                PrxStatusChip(
                  icon: Icons.signal_cellular_alt_rounded,
                  label: telemetry.signal.label,
                  iconColor: telemetry.signal == SignalStrength.strong
                      ? PrxColors.success
                      : telemetry.signal == SignalStrength.weak
                          ? PrxColors.warning
                          : PrxColors.danger,
                ),
                const SizedBox(width: 8),
                // V01 Speed limit pill
                PrxStatusChip(
                  icon: Icons.speed_rounded,
                  label: 'LIMIT ${cmd.speedLimitPercent}%',
                  iconColor: PrxColors.telemetryYellow,
                  onTap: () => ref.read(driveCommandProvider.notifier).cycleSpeedLimit(),
                ),
              ],
            ),
          ),

          // S05 Latency spike / S06 Low battery / S07 Critical battery / S09 Reconnected banners
          if (telemetry.latencySpike || telemetry.isLowBattery || telemetry.isCriticalBattery || telemetry.showReconnectedToast)
            Positioned(
              top: 90,
              left: 0,
              right: 0,
              child: Center(
                child: _LiveStateBanner(telemetry: telemetry),
              ),
            ),

          // Left side rail: Headlights + Power
          Positioned(
            left: 16,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SideRailButton(
                  icon: Icons.light_mode_rounded,
                  color: cmd.headlightsOn ? const Color(0xFF4D86FF) : PrxColors.textSecondary,
                  onTap: () => ref.read(driveCommandProvider.notifier).toggleHeadlights(),
                ),
                const SizedBox(height: 12),
                _SideRailButton(
                  icon: Icons.power_settings_new_rounded,
                  color: cmd.carPowerOn ? PrxColors.success : PrxColors.danger,
                  onTap: () => ref.read(driveCommandProvider.notifier).togglePower(),
                ),
              ],
            ),
          ),

          // Right side rail: Settings + Horn
          Positioned(
            right: 16,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SideRailButton(
                  icon: Icons.settings_rounded,
                  color: Colors.white,
                  onTap: () => context.push('/settings'),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTapDown: (_) => ref.read(driveCommandProvider.notifier).setHorn(true),
                  onTapUp: (_) => ref.read(driveCommandProvider.notifier).setHorn(false),
                  onTapCancel: () => ref.read(driveCommandProvider.notifier).setHorn(false),
                  child: _SideRailButton(
                    icon: Icons.volume_up_rounded,
                    color: cmd.hornActive ? prx.accent : Colors.white,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),

          // Main driving controls
          Positioned(
            left: 88,
            right: 88,
            bottom: 34,
            top: 108,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                leftSide,
                rightSide,
              ],
            ),
          ),

          // Center speedometer + PRX logo
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${telemetry.speed}',
                    style: PrxTypography.hero(color: PrxColors.telemetryYellow).copyWith(fontSize: 48),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PrxWordmark(fontSize: 15),
                      if (inRaceMode) ...[
                        const SizedBox(width: 10),
                        PrxStatusChip(
                          icon: Icons.close_rounded,
                          label: 'QUIT',
                          iconColor: PrxColors.danger,
                          onTap: () => context.go('/cockpit'),
                        ),
                      ] else ...[
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () => context.push('/race'),
                          child: Text(
                            'RACE HUB →',
                            style: PrxTypography.caption(color: prx.accentHover),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          // In-race overlay pill (S23)
          if (inRaceMode)
            Positioned(
              left: 96,
              top: 56,
              child: const PrxStatusChip(
                icon: Icons.timer_rounded,
                label: 'LAP 2/5 · P1 · 01:14',
                iconColor: PrxColors.telemetryYellow,
              ),
            ),

          // S08 Connection lost auto-stop overlay
          if (telemetry.connection == ConnectionStateStatus.connectionLost)
            _ConnectionLostOverlay(
              onReconnect: () => ref.read(carTransportProvider).triggerReconnect(),
              onExit: () => context.go('/'),
            ),

          // S11 Safe disconnect parked overlay
          if (telemetry.connection == ConnectionStateStatus.parked)
            _ParkedOverlay(
              onReconnect: () => ref.read(carTransportProvider).connect(),
              onHome: () => context.go('/'),
            ),
        ],
      ),
    );
  }

  Widget _buildSteeringOrLeftControl(
    WidgetRef ref,
    ControlLayoutType layout,
    double scale,
  ) {
    final notifier = ref.read(driveCommandProvider.notifier);
    return switch (layout) {
      ControlLayoutType.steering => PrxSteeringWheel(
          size: 162 * scale,
          onChanged: notifier.setSteering,
        ),
      ControlLayoutType.joystick1 => PrxJoystick(
          size: 144 * scale,
          label: 'STEER',
          horizontalOnly: true,
          onChanged: (o) => notifier.setSteering(o.dx),
        ),
      ControlLayoutType.joystick2 => PrxJoystick(
          size: 144 * scale,
          label: 'STEER',
          onChanged: (o) => notifier.setSteering(o.dx),
        ),
    };
  }

  Widget _buildPedalsOrRightControl(
    WidgetRef ref,
    ControlLayoutType layout,
    double scale,
  ) {
    final notifier = ref.read(driveCommandProvider.notifier);
    if (layout == ControlLayoutType.joystick2) {
      return PrxJoystick(
        size: 144 * scale,
        label: 'DRIVE',
        onChanged: (o) {
          notifier.setThrottle(o.dy > 0 ? o.dy : 0);
          notifier.setBrake(o.dy < 0 ? -o.dy : 0);
        },
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PrxGasPedal(scale: scale, onChanged: notifier.setThrottle),
        const SizedBox(height: 12),
        PrxBrakePedal(scale: scale, onChanged: notifier.setBrake),
      ],
    );
  }
}

class _ModeSwitcherBar extends StatelessWidget {
  const _ModeSwitcherBar({
    required this.currentMode,
    required this.onSelect,
    required this.onOpenRaceHub,
  });

  final PrxMode currentMode;
  final ValueChanged<PrxMode> onSelect;
  final VoidCallback onOpenRaceHub;

  @override
  Widget build(BuildContext context) {
    final prx = context.prx;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: PrxColors.chassisNavy.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PrxColors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final mode in [PrxMode.drift, PrxMode.race, PrxMode.casual])
            GestureDetector(
              onTap: () {
                if (mode == PrxMode.race && currentMode == PrxMode.race) {
                  onOpenRaceHub();
                } else {
                  onSelect(mode);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: currentMode == mode ? prx.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(mode.icon, size: 18, color: Colors.white),
                    if (currentMode == mode) ...[
                      const SizedBox(width: 6),
                      Text(mode.label, style: PrxTypography.tab()),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SideRailButton extends StatelessWidget {
  const _SideRailButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: PrxColors.chassisDark.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: PrxColors.borderDefault),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}

class _LiveStateBanner extends StatelessWidget {
  const _LiveStateBanner({required this.telemetry});

  final CarTelemetry telemetry;

  @override
  Widget build(BuildContext context) {
    String text = '';
    Color color = PrxColors.warning;
    IconData icon = Icons.warning_amber_rounded;

    if (telemetry.isCriticalBattery) {
      text = 'CRITICAL BATTERY (${telemetry.batteryPercent}%) — SPEED LIMITED TO 40%';
      color = PrxColors.danger;
    } else if (telemetry.isLowBattery) {
      text = 'LOW BATTERY (${telemetry.batteryPercent}%) — CHARGE SOON';
      color = PrxColors.warning;
    } else if (telemetry.latencySpike) {
      text = 'HIGH LATENCY (${telemetry.latencyMs} MS) — DRIVE CAREFULLY';
      color = PrxColors.warning;
    } else if (telemetry.showReconnectedToast) {
      text = 'RECONNECTED TO ${telemetry.hotspotName}';
      color = PrxColors.success;
      icon = Icons.check_circle_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(text, style: PrxTypography.caption(color: color)),
        ],
      ),
    );
  }
}

class _ConnectionLostOverlay extends StatelessWidget {
  const _ConnectionLostOverlay({required this.onReconnect, required this.onExit});

  final VoidCallback onReconnect;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: PrxColors.surfaceScrim,
      alignment: Alignment.center,
      child: PrxChamferCard(
        cut: 16,
        borderColor: PrxColors.danger,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: PrxColors.danger, size: 42),
            const SizedBox(height: 10),
            Text('CONNECTION LOST', style: PrxTypography.overlayHeading()),
            const SizedBox(height: 6),
            Text(
              'The car stopped automatically. Reconnecting...',
              style: PrxTypography.body(color: PrxColors.textSecondary),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PrxButton(label: 'Exit', outlined: true, onPressed: onExit),
                const SizedBox(width: 12),
                PrxButton(label: 'Reconnect', icon: Icons.refresh_rounded, onPressed: onReconnect),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ParkedOverlay extends StatelessWidget {
  const _ParkedOverlay({required this.onReconnect, required this.onHome});

  final VoidCallback onReconnect;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: PrxColors.surfaceScrim,
      alignment: Alignment.center,
      child: PrxChamferCard(
        cut: 16,
        borderColor: PrxColors.success,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_parking_rounded, color: PrxColors.success, size: 42),
            const SizedBox(height: 10),
            Text('CAR PARKED SAFELY', style: PrxTypography.overlayHeading()),
            const SizedBox(height: 6),
            Text(
              'Motors disarmed and Wi-Fi link closed cleanly.',
              style: PrxTypography.body(color: PrxColors.textSecondary),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PrxButton(label: 'Home', outlined: true, onPressed: onHome),
                const SizedBox(width: 12),
                PrxButton(label: 'Drive again', onPressed: onReconnect),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
