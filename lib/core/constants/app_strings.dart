class AppStrings {
  // App
  static const String appName = 'Party Games';
  static const String appTagline = 'Break the ice. Anywhere.';

  // ── Game metadata ─────────────────────────────────────────────
  // ADD NEW GAME: add name, description, emoji here.

  static const String spyName = 'Spy';
  static const String spyDesc = 'One player is the spy. Can they figure out the location?';
  static const String spyEmoji = '🕵️';

  static const String wyrName = 'Would You Rather';
  static const String wyrDesc = 'Choose between two impossible options.';
  static const String wyrEmoji = '⚡';

  static const String nhieName = 'Never Have I Ever';
  static const String nhieDesc = 'Reveal your secrets — or take a sip.';
  static const String nhieEmoji = '🍹';

  // ── Asset paths ───────────────────────────────────────────────
  static const String spyLocationsPath = 'assets/questions/spy_locations.json';
  static const String wyrQuestionsPath = 'assets/questions/wyr_questions.json';
  static const String nhieQuestionsPath = 'assets/questions/nhie_questions.json';
}

class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String spySetup = '/spy/setup';
  static const String spyGame = '/spy/game';
  static const String wyrSetup = '/wyr/setup';
  static const String wyrGame = '/wyr/game';
  static const String nhieSetup = '/nhie/setup';
  static const String nhieGame = '/nhie/game';
  static const String settings = '/settings';

  // ADD NEW GAME: add two routes here (setup + game).
}
