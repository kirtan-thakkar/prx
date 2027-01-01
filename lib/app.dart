import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/prx_theme.dart';
import 'data/state/prx_providers.dart';
import 'features/entry/entry_screens.dart';

class PrxApp extends ConsumerStatefulWidget {
  const PrxApp({super.key});

  @override
  ConsumerState<PrxApp> createState() => _PrxAppState();
}

class _PrxAppState extends ConsumerState<PrxApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onPause: () => ref.read(audioServiceProvider).setBackgrounded(true),
      onHide: () => ref.read(audioServiceProvider).setBackgrounded(true),
      onResume: () => ref.read(audioServiceProvider).setBackgrounded(false),
    );
    unawaited(_initAudio());
  }

  Future<void> _initAudio() async {
    final audio = ref.read(audioServiceProvider);
    final s = ref.read(settingsProvider);
    await audio.init();
    audio.setVolumes(
      master: s.masterVolume / 100.0,
      car: s.carVolume / 100.0,
      sfx: s.sfxVolume / 100.0,
      ui: s.uiVolume / 100.0,
    );
    audio.startMusic();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(modeProvider);

    return MaterialApp.router(
      title: 'PRX Racing Controller',
      debugShowCheckedModeBanner: false,
      theme: buildPrxTheme(mode),
      routerConfig: appRouter,
      builder: (context, child) => RotateDeviceGuard(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
