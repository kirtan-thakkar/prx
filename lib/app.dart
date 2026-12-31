import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/prx_theme.dart';
import 'data/state/prx_providers.dart';
import 'features/entry/entry_screens.dart';

class PrxApp extends ConsumerWidget {
  const PrxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
