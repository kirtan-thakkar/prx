import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/prx_theme.dart';
import '../../core/theme/prx_tokens.dart';
import '../../core/theme/prx_typography.dart';
import '../../core/widgets/prx_widgets.dart';
import '../../data/state/prx_providers.dart';

/// S01 · Captive portal — Tap to drive
class EntryPortalScreen extends ConsumerWidget {
  const EntryPortalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prx = context.prx;
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle radial racing glow
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.9,
                colors: [
                  prx.accent.withValues(alpha: 0.22),
                  PrxColors.surfaceBase,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        PrxStatusChip(
                          icon: Icons.wifi_rounded,
                          label: '${settings.hotspotName} · READY',
                          iconColor: PrxColors.success,
                        ),
                        const SizedBox(height: 16),
                        const PrxWordmark(fontSize: 52),
                        const SizedBox(height: 6),
                        Text(
                          'WI-FI RACING CONTROLLER',
                          style: PrxTypography.sectionHeading(color: PrxColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Connect directly to your PRX car hotspot for low-latency phone steering, telemetry, and multiplayer races.',
                          style: PrxTypography.body(color: PrxColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: PrxChamferCard(
                        cut: 16,
                        padding: const EdgeInsets.all(24),
                        borderColor: prx.accent,
                        glowColor: prx.glowAccent.withValues(alpha: 0.35),
                        color: PrxColors.surfacePanel,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'DRIVER: ${settings.driverName.toUpperCase()}',
                              style: PrxTypography.caption(color: PrxColors.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 14),
                            PrxButton(
                              label: 'Tap to drive',
                              icon: Icons.sports_motorsports_rounded,
                              trailingChevron: true,
                              onPressed: () => context.go('/connecting'),
                            ),
                            const SizedBox(height: 10),
                            PrxButton(
                              label: 'Race mode',
                              icon: Icons.flag_rounded,
                              outlined: true,
                              onPressed: () => context.push('/race'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// S02 · Connecting to car
class ConnectingScreen extends ConsumerStatefulWidget {
  const ConnectingScreen({super.key});

  @override
  ConsumerState<ConnectingScreen> createState() => _ConnectingScreenState();
}

class _ConnectingScreenState extends ConsumerState<ConnectingScreen> {
  @override
  void initState() {
    super.initState();
    _startConnect();
  }

  Future<void> _startConnect() async {
    final hotspot = ref.read(settingsProvider).hotspotName;
    await ref.read(carTransportProvider).connect(hotspotName: hotspot);
    if (mounted) {
      final audio = ref.read(audioServiceProvider);
      audio.playCarStart();
      audio.updateEngine(powerOn: true, throttle: 0);
      context.go('/cockpit');
    }
  }

  @override
  Widget build(BuildContext context) {
    final prx = context.prx;
    final hotspot = ref.watch(settingsProvider).hotspotName;

    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: Center(
        child: PrxChamferCard(
          cut: 16,
          borderColor: prx.accent,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PrxWordmark(fontSize: 30),
              const SizedBox(height: 18),
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  color: prx.accent,
                  backgroundColor: PrxColors.surfaceRaised,
                ),
              ),
              const SizedBox(height: 18),
              Text('CONNECTING TO $hotspot...', style: PrxTypography.overlayHeading()),
              const SizedBox(height: 6),
              Text(
                'Establishing local Wi-Fi link & telemetry stream',
                style: PrxTypography.meta(color: PrxColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// S03 · Rotate device (portrait guard)
class RotateDeviceGuard extends StatelessWidget {
  const RotateDeviceGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        final size = MediaQuery.sizeOf(context);
        // Only show guard on genuinely narrow portrait phones.
        if (orientation == Orientation.portrait && size.width < 520) {
          return Scaffold(
            backgroundColor: PrxColors.surfaceBase,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.screen_rotation_rounded, size: 64, color: context.prx.accent),
                    const SizedBox(height: 20),
                    Text('ROTATE DEVICE', style: PrxTypography.title(), textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      'Turn your phone sideways to landscape to use the PRX cockpit controller.',
                      style: PrxTypography.body(color: PrxColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}
