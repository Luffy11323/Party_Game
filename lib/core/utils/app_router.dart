import 'package:go_router/go_router.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/spy/screens/spy_setup_screen.dart';
import '../../features/spy/screens/spy_game_screen.dart';
import '../../features/wyr/screens/wyr_setup_screen.dart';
import '../../features/wyr/screens/wyr_game_screen.dart';
import '../../features/nhie/screens/nhie_setup_screen.dart';
import '../../features/nhie/screens/nhie_game_screen.dart';
import '../../features/truth_dare/screens/truth_dare_setup_screen.dart';
import '../../features/truth_dare/screens/truth_dare_game_screen.dart';
import '../../features/home/screens/online_lobby_screen.dart';
import '../../features/home/screens/api_status_screen.dart';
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
        final extra = state.extra as Map<String, dynamic>?;
        final isOnline = extra?['online'] as bool? ?? false;
        final playerCount = extra?['playerCount'] as int? ?? 4;
        final spyCount = extra?['spyCount'] as int? ?? 1;
        return SpyGameScreen(
          playerCount: playerCount,
          spyCount: spyCount,
          online: isOnline,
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
        final extra = state.extra as Map<String, dynamic>?;
        final isOnline = extra?['online'] as bool? ?? false;
        final playerCount = extra?['playerCount'] as int? ?? 4;
        return WyrGameScreen(
          playerCount: playerCount,
          online: isOnline,
        );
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
        final extra = state.extra as Map<String, dynamic>?;
        final isOnline = extra?['online'] as bool? ?? false;
        final playerCount = extra?['playerCount'] as int? ?? 4;
        return NhieGameScreen(
          playerCount: playerCount,
          online: isOnline,
        );
      },
    ),

    // ── TRUTH OR DARE ────────────────────────────────────
    GoRoute(
      path: AppRoutes.truthDareSetup,
      builder: (context, state) => const TruthDareSetupScreen(),
    ),
    GoRoute(
      path: AppRoutes.truthDareGame,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final isOnline = extra?['online'] as bool? ?? false;
        return TruthDareGameScreen(online: isOnline);
      },
    ),

    // ── ONLINE LOBBY ─────────────────────────────────────
    GoRoute(
      path: AppRoutes.onlineLobby,
      builder: (context, state) {
        final room = state.uri.queryParameters['room'];
        final game = state.uri.queryParameters['game'];
        return OnlineLobbyScreen(
          initialRoomId: room,
          initialGameType: game,
        );
      },
    ),

    // ── DIAGNOSTICS ──────────────────────────────────────
    GoRoute(
      path: AppRoutes.status,
      builder: (context, state) => const ApiStatusScreen(),
    ),

    // ── SETTINGS ─────────────────────────────────────────
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
