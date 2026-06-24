import 'package:go_router/go_router.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/spy/screens/spy_setup_screen.dart';
import '../../features/spy/screens/spy_game_screen.dart';
import '../../features/wyr/screens/wyr_setup_screen.dart';
import '../../features/wyr/screens/wyr_game_screen.dart';
import '../../features/nhie/screens/nhie_setup_screen.dart';
import '../../features/nhie/screens/nhie_game_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../constants/app_strings.dart';

// ADD NEW GAME: import setup + game screens, add two GoRoute entries below.

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
    ),

    // ── SPY ──────────────────────────────────────────────
    GoRoute(
      path: AppRoutes.spySetup,
      builder: (context, state) => const SpySetupScreen(),
    ),
    GoRoute(
      path: AppRoutes.spyGame,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return SpyGameScreen(
          playerCount: extra['playerCount'] as int,
          spyCount: extra['spyCount'] as int,
        );
      },
    ),

    // ── WOULD YOU RATHER ─────────────────────────────────
    GoRoute(
      path: AppRoutes.wyrSetup,
      builder: (context, state) => const WyrSetupScreen(),
    ),
    GoRoute(
      path: AppRoutes.wyrGame,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return WyrGameScreen(playerCount: extra['playerCount'] as int);
      },
    ),

    // ── NEVER HAVE I EVER ────────────────────────────────
    GoRoute(
      path: AppRoutes.nhieSetup,
      builder: (context, state) => const NhieSetupScreen(),
    ),
    GoRoute(
      path: AppRoutes.nhieGame,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return NhieGameScreen(playerCount: extra['playerCount'] as int);
      },
    ),

    // ── SETTINGS ─────────────────────────────────────────
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),

    // ── ADD NEW GAME HERE ─────────────────────────────────
    // GoRoute(
    //   path: AppRoutes.myGameSetup,
    //   builder: (context, state) => const MyGameSetupScreen(),
    // ),
    // GoRoute(
    //   path: AppRoutes.myGameGame,
    //   builder: (context, state) {
    //     final extra = state.extra as Map<String, dynamic>;
    //     return MyGameScreen(playerCount: extra['playerCount'] as int);
    //   },
    // ),
  ],
);
