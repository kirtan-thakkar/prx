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

enum _SettingsTab { basic, controls, sound, haptics, sensitivity, lights, account }

extension _SettingsTabX on _SettingsTab {
  String get label => switch (this) {
        _SettingsTab.basic => 'Basic',
        _SettingsTab.controls => 'Controls',
        _SettingsTab.sound => 'Sound',
        _SettingsTab.haptics => 'Haptics',
        _SettingsTab.sensitivity => 'Sensitivity',
        _SettingsTab.lights => 'Lights',
        _SettingsTab.account => 'Account',
      };

  IconData get icon => switch (this) {
        _SettingsTab.basic => Icons.tune_rounded,
        _SettingsTab.controls => Icons.sports_esports_rounded,
        _SettingsTab.sound => Icons.volume_up_rounded,
        _SettingsTab.haptics => Icons.vibration_rounded,
        _SettingsTab.sensitivity => Icons.screen_rotation_alt_rounded,
        _SettingsTab.lights => Icons.lightbulb_rounded,
        _SettingsTab.account => Icons.person_outline_rounded,
      };
}

/// Complete PRX Settings suite (V02–V08, S12–S14, UI Map tabs).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  _SettingsTab _tab = _SettingsTab.basic;

  @override
  Widget build(BuildContext context) {
    final prx = context.prx;

    return Scaffold(
      backgroundColor: PrxColors.surfaceBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Left sidebar menu
              SizedBox(
                width: 190,
                child: PrxChamferCard(
                  cut: 12,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  child: ListView(
                    children: [
                      for (final t in _SettingsTab.values)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _tab = t);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: _tab == t ? prx.accent : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    t.icon,
                                    size: 18,
                                    color: _tab == t ? Colors.white : PrxColors.textSecondary,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    t.label.toUpperCase(),
                                    style: PrxTypography.tab(
                                      color: _tab == t ? Colors.white : PrxColors.textSecondary,
                                    ),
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
              const SizedBox(width: 12),

              // Right content panel
              Expanded(
                child: PrxChamferCard(
                  cut: 14,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(_tab.label.toUpperCase(), style: PrxTypography.title()),
                          const Spacer(),
                          IconButton(
                            onPressed: () => context.pop(),
                            style: IconButton.styleFrom(
                              backgroundColor: PrxColors.surfaceRaised,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: const BorderSide(color: PrxColors.borderDefault),
                              ),
                            ),
                            icon: const Icon(Icons.close_rounded, color: Colors.white),
                          ),
                        ],
                      ),
                      const Divider(color: PrxColors.borderDefault, height: 18),
                      Expanded(
                        child: SingleChildScrollView(
                          child: switch (_tab) {
                            _SettingsTab.basic => const _BasicTab(),
                            _SettingsTab.controls => const _ControlsTab(),
                            _SettingsTab.sound => const _SoundTab(),
                            _SettingsTab.haptics => const _HapticsTab(),
                            _SettingsTab.sensitivity => const _SensitivityTab(),
                            _SettingsTab.lights => const _LightsTab(),
                            _SettingsTab.account => const _AccountTab(),
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BasicTab extends ConsumerWidget {
  const _BasicTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final transport = ref.read(carTransportProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionBox(
          title: 'DRIVER PROFILE',
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Racer Name', style: PrxTypography.caption()),
                    const SizedBox(height: 2),
                    Text(settings.driverName, style: PrxTypography.bodyStrong()),
                  ],
                ),
              ),
              PrxButton(
                label: 'Edit',
                compact: true,
                outlined: true,
                onPressed: () => _showEditNameDialog(context, ref, settings.driverName),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionBox(
          title: 'ACCESS POINT',
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hotspot name', style: PrxTypography.caption()),
                    const SizedBox(height: 2),
                    Text(settings.hotspotName, style: PrxTypography.bodyStrong()),
                  ],
                ),
              ),
              PrxButton(
                label: 'Change',
                compact: true,
                outlined: true,
                onPressed: () => _showEditHotspotDialog(context, ref, settings.hotspotName),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionBox(
          title: 'SAFETY & SIMULATION',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PrxButton(
                label: 'Park & Disconnect',
                icon: Icons.local_parking_rounded,
                color: PrxColors.danger,
                compact: true,
                onPressed: () async {
                  ref.read(audioServiceProvider).powerOff();
                  await transport.parkAndDisconnect();
                  if (context.mounted) context.go('/cockpit');
                },
              ),
              PrxButton(
                label: 'Sim Low Bat',
                compact: true,
                outlined: true,
                onPressed: () => transport.triggerBatteryLevel(15),
              ),
              PrxButton(
                label: 'Sim Critical',
                compact: true,
                outlined: true,
                onPressed: () => transport.triggerBatteryLevel(6),
              ),
              PrxButton(
                label: 'Sim Drop Link',
                compact: true,
                outlined: true,
                onPressed: () {
                  transport.triggerConnectionLost();
                  context.go('/cockpit');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showEditNameDialog(BuildContext context, WidgetRef ref, String current) {
    final ctrl = TextEditingController(text: current);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: PrxColors.surfacePanel,
        title: Text('EDIT RACER NAME', style: PrxTypography.sectionHeading()),
        content: TextField(
          controller: ctrl,
          style: PrxTypography.body(),
          decoration: const InputDecoration(hintText: 'New name (3–15 characters)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final next = ctrl.text.trim();
              if (next.length >= 2) {
                ref.read(settingsProvider.notifier).update((s) => s.copyWith(driverName: next));
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEditHotspotDialog(BuildContext context, WidgetRef ref, String current) {
    final ctrl = TextEditingController(text: current);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: PrxColors.surfacePanel,
        title: Text('ACCESS POINT CHANGE', style: PrxTypography.sectionHeading()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Changing the hotspot will temporarily disconnect the car.',
              style: PrxTypography.meta(),
            ),
            const SizedBox(height: 10),
            TextField(controller: ctrl, style: PrxTypography.body()),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final next = ctrl.text.trim();
              if (next.isNotEmpty) {
                ref.read(settingsProvider.notifier).update((s) => s.copyWith(hotspotName: next));
                ref.read(carTransportProvider).setHotspotName(next);
              }
              Navigator.pop(context);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}

class _ControlsTab extends ConsumerWidget {
  const _ControlsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final update = ref.read(settingsProvider.notifier).update;
    final prx = context.prx;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionBox(
          title: 'CONTROL TYPE',
          child: Row(
            children: [
              for (final layout in ControlLayoutType.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => update((s) => s.copyWith(controlLayout: layout)),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: settings.controlLayout == layout
                              ? prx.accent
                              : PrxColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: settings.controlLayout == layout
                                ? Colors.white
                                : PrxColors.borderDefault,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              layout == ControlLayoutType.steering
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.gamepad_rounded,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 6),
                            Text(layout.label.toUpperCase(), style: PrxTypography.caption(color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionBox(
          title: 'LAYOUT & ERGONOMICS',
          child: Column(
            children: [
              PrxToggleRow(
                label: 'Swap controls',
                subtitle: 'Mirror steering and pedals left / right',
                value: settings.swapControls,
                onChanged: (v) => update((s) => s.copyWith(swapControls: v)),
              ),
              PrxToggleRow(
                label: 'Dynamic joystick',
                subtitle: 'Re-center joystick wherever your thumb lands',
                value: settings.dynamicJoystick,
                onChanged: (v) => update((s) => s.copyWith(dynamicJoystick: v)),
              ),
              const SizedBox(height: 6),
              _SliderRow(
                label: 'Control size (S14)',
                value: settings.controlScale * 100,
                min: 75,
                max: 120,
                suffix: '%',
                onChanged: (v) => update((s) => s.copyWith(controlScale: v / 100)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SoundTab extends ConsumerWidget {
  const _SoundTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final update = ref.read(settingsProvider.notifier).update;
    return Column(
      children: [
        _SectionBox(
          title: 'VOLUME MIX',
          child: Column(
            children: [
              _SliderRow(
                label: 'Master game volume',
                value: s.masterVolume,
                onChanged: (v) => update((x) => x.copyWith(masterVolume: v)),
              ),
              _SliderRow(
                label: 'Car volume',
                value: s.carVolume,
                onChanged: (v) => update((x) => x.copyWith(carVolume: v)),
              ),
              _SliderRow(
                label: 'SFX volume',
                value: s.sfxVolume,
                onChanged: (v) => update((x) => x.copyWith(sfxVolume: v)),
              ),
              _SliderRow(
                label: 'UI volume',
                value: s.uiVolume,
                onChanged: (v) => update((x) => x.copyWith(uiVolume: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionBox(
          title: 'CUSTOMIZE ENGINE',
          child: Wrap(
            spacing: 8,
            children: ['V8 Turbo', 'F1 High-Rev', 'Electric Whine', 'Rally Pop']
                .map(
                  (preset) => ChoiceChip(
                    label: Text(preset),
                    selected: s.engineSoundPreset == preset,
                    onSelected: (_) => update((x) => x.copyWith(engineSoundPreset: preset)),
                    selectedColor: context.prx.accent,
                    labelStyle: PrxTypography.caption(color: Colors.white),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _HapticsTab extends ConsumerWidget {
  const _HapticsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final update = ref.read(settingsProvider.notifier).update;
    return _SectionBox(
      title: 'CAR FEEDBACK (${s.hapticsAuto ? 'AUTO' : 'MANUAL'})',
      child: Column(
        children: [
          PrxToggleRow(
            label: 'Auto feedback mode',
            subtitle: 'Disable to customize individual vibration events',
            value: s.hapticsAuto,
            onChanged: (v) {
              HapticFeedback.mediumImpact();
              update((x) => x.copyWith(hapticsAuto: v));
            },
          ),
          const Divider(color: PrxColors.borderSubtle),
          PrxToggleRow(
            label: 'Car hit',
            value: s.hapticCarHit,
            onChanged: (v) {
              HapticFeedback.heavyImpact();
              update((x) => x.copyWith(hapticCarHit: v));
            },
          ),
          PrxToggleRow(
            label: 'Engine hum',
            value: s.hapticEngineHum,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              update((x) => x.copyWith(hapticEngineHum: v));
            },
          ),
          PrxToggleRow(
            label: 'Tyre impact',
            value: s.hapticTyreImpact,
            onChanged: (v) {
              HapticFeedback.mediumImpact();
              update((x) => x.copyWith(hapticTyreImpact: v));
            },
          ),
          PrxToggleRow(
            label: 'Brake',
            value: s.hapticBrake,
            onChanged: (v) {
              HapticFeedback.mediumImpact();
              update((x) => x.copyWith(hapticBrake: v));
            },
          ),
          PrxToggleRow(
            label: 'Acceleration',
            value: s.hapticAccel,
            onChanged: (v) {
              HapticFeedback.lightImpact();
              update((x) => x.copyWith(hapticAccel: v));
            },
          ),
          PrxToggleRow(
            label: 'Drift',
            value: s.hapticDrift,
            onChanged: (v) {
              HapticFeedback.vibrate();
              update((x) => x.copyWith(hapticDrift: v));
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              PrxButton(
                label: 'Test Light',
                compact: true,
                outlined: true,
                onPressed: () => HapticFeedback.lightImpact(),
              ),
              const SizedBox(width: 8),
              PrxButton(
                label: 'Test Strong',
                compact: true,
                outlined: true,
                onPressed: () => HapticFeedback.heavyImpact(),
              ),
              const SizedBox(width: 8),
              PrxButton(
                label: 'Test Buzz',
                compact: true,
                onPressed: () => HapticFeedback.vibrate(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SensitivityTab extends ConsumerWidget {
  const _SensitivityTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final update = ref.read(settingsProvider.notifier).update;
    return Column(
      children: [
        _SectionBox(
          title: 'GYROSCOPE PRESET',
          child: Wrap(
            spacing: 8,
            children: GyroPreset.values
                .map(
                  (preset) => ChoiceChip(
                    label: Text(preset.name.toUpperCase()),
                    selected: s.gyroPreset == preset,
                    onSelected: (_) => update((x) => x.copyWith(gyroPreset: preset)),
                    selectedColor: context.prx.accent,
                    labelStyle: PrxTypography.caption(color: Colors.white),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
        _SectionBox(
          title: 'STEERING & ASSIST',
          child: Column(
            children: [
              _SliderRow(
                label: 'Steering sensitivity',
                value: s.steeringSensitivity,
                onChanged: (v) => update((x) => x.copyWith(steeringSensitivity: v)),
              ),
              PrxToggleRow(
                label: 'Drift Assist',
                subtitle: 'Stabilizes counter-steer angle during high slip',
                value: s.driftAssist,
                onChanged: (v) => update((x) => x.copyWith(driftAssist: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LightsTab extends ConsumerWidget {
  const _LightsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final update = ref.read(settingsProvider.notifier).update;
    return _SectionBox(
      title: 'CAR LIGHTS (V08)',
      child: Column(
        children: [
          _SliderRow(
            label: 'Headlight brightness',
            value: s.headlightBrightness,
            onChanged: (v) => update((x) => x.copyWith(headlightBrightness: v)),
          ),
          PrxToggleRow(
            label: 'Underglow strip',
            value: s.underglowEnabled,
            onChanged: (v) => update((x) => x.copyWith(underglowEnabled: v)),
          ),
          PrxToggleRow(
            label: 'Dynamic brake lights',
            value: s.brakeLightsEnabled,
            onChanged: (v) => update((x) => x.copyWith(brakeLightsEnabled: v)),
          ),
        ],
      ),
    );
  }
}

class _AccountTab extends ConsumerWidget {
  const _AccountTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return _SectionBox(
      title: 'ACCOUNT & LEGAL',
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Language', style: PrxTypography.bodyStrong()),
            trailing: Text(s.language, style: PrxTypography.body(color: PrxColors.textSecondary)),
          ),
          const Divider(color: PrxColors.borderSubtle),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Terms of use', style: PrxTypography.bodyStrong()),
            trailing: const Icon(Icons.chevron_right_rounded, color: PrxColors.textSecondary),
          ),
          const Divider(color: PrxColors.borderSubtle),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Legal and privacy', style: PrxTypography.bodyStrong()),
            trailing: const Icon(Icons.chevron_right_rounded, color: PrxColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SectionBox extends StatelessWidget {
  const _SectionBox({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PrxColors.surfaceSunken,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: PrxColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: PrxTypography.caption(color: context.prx.accentHover)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.suffix = '',
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String suffix;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 170, child: Text(label, style: PrxTypography.bodyStrong())),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            activeColor: context.prx.accent,
            inactiveColor: PrxColors.surfaceRaised,
            onChangeStart: (_) => HapticFeedback.selectionClick(),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            '${value.round()}$suffix',
            textAlign: TextAlign.right,
            style: PrxTypography.telemetryChip(color: PrxColors.telemetryYellow),
          ),
        ),
      ],
    );
  }
}
