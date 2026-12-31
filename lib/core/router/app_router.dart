import 'package:go_router/go_router.dart';
import '../../features/cockpit/cockpit_screen.dart';
import '../../features/entry/entry_screens.dart';
import '../../features/race/race_screens.dart';
import '../../features/settings/settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const EntryPortalScreen()),
    GoRoute(path: '/connecting', builder: (_, _) => const ConnectingScreen()),
    GoRoute(path: '/cockpit', builder: (_, _) => const CockpitScreen()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    GoRoute(path: '/race', builder: (_, _) => const RaceModeScreen()),
    GoRoute(path: '/race/join', builder: (_, _) => const JoinRaceScreen()),
    GoRoute(path: '/race/settings', builder: (_, _) => const RaceSettingsScreen()),
    GoRoute(path: '/race/lobby', builder: (_, _) => const RaceLobbyScreen()),
    GoRoute(path: '/race/countdown', builder: (_, _) => const RaceCountdownScreen()),
    GoRoute(path: '/race/live', builder: (_, _) => const CockpitScreen(inRaceMode: true)),
    GoRoute(path: '/race/results', builder: (_, _) => const RaceResultsScreen()),
  ],
);
