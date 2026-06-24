# Party Games — Developer Guide

> Drop this file in your project root. Everything you need to navigate, edit, and scale the app.

---

## Quick orientation

```
lib/
├── main.dart                          ← App entry point
├── core/
│   ├── constants/
│   │   ├── app_colors.dart            ← Every colour + gradient
│   │   ├── app_strings.dart           ← Every text string + route path
│   │   └── app_text_styles.dart       ← Typography scale
│   ├── theme/
│   │   └── app_theme.dart             ← ThemeData (dark theme)
│   └── utils/
│       ├── app_router.dart            ← All routes (GoRouter)
│       └── json_loader.dart           ← Loads JSON assets into lists
├── features/
│   ├── splash/
│   │   └── splash_screen.dart         ← Animated splash screen
│   ├── home/
│   │   └── screens/home_screen.dart   ← Main game dashboard
│   ├── spy/                           ← Spy game (full feature)
│   │   ├── models/spy_game_state.dart
│   │   ├── providers/spy_provider.dart
│   │   └── screens/
│   │       ├── spy_setup_screen.dart
│   │       └── spy_game_screen.dart
│   ├── wyr/                           ← Would You Rather (full feature)
│   │   ├── models/wyr_question.dart
│   │   ├── providers/wyr_provider.dart
│   │   └── screens/
│   │       ├── wyr_setup_screen.dart
│   │       └── wyr_game_screen.dart
│   ├── nhie/                          ← Never Have I Ever (full feature)
│   │   ├── providers/nhie_provider.dart
│   │   └── screens/
│   │       ├── nhie_setup_screen.dart
│   │       └── nhie_game_screen.dart
│   └── settings/
│       └── screens/settings_screen.dart
└── shared/
    └── widgets/
        ├── game_setup_shell.dart      ← Shared setup screen wrapper
        ├── game_top_bar.dart          ← In-game top bar (title + exit)
        ├── gradient_button.dart       ← Primary CTA button
        └── player_count_stepper.dart  ← +/- player count control
assets/
└── questions/
    ├── spy_locations.json
    ├── wyr_questions.json
    └── nhie_questions.json
```

---

## I want to change the splash screen

**File:** `lib/features/splash/splash_screen.dart`

| What to change | Where in the file |
|---|---|
| App name / tagline | Edit `AppStrings.appName` and `AppStrings.appTagline` in `app_strings.dart` — the splash reads from there |
| Logo emoji | Find `_LogoBadge` widget → change the emoji string |
| Logo colours | Change `AppColors.brandGradient` in `app_colors.dart` |
| How long splash shows | Find `_runSequence()` → change the final `Future.delayed` duration (currently 1400ms) |
| Loading dot colours | Find `_LoadingDots` → change `AppColors.primary` reference |
| Background glow | Find `_BackgroundGlow` → adjust `RadialGradient` opacity values |
| Animation speed | Change duration values in `initState()` on `_logoController`, `_textController`, `_dotsController` |

---

## I want to change the home dashboard

**File:** `lib/features/home/screens/home_screen.dart`

| What to change | Where in the file |
|---|---|
| App name / tagline in header | Edit `AppStrings.appName` / `AppStrings.appTagline` in `app_strings.dart` |
| Featured banner content | Find `_buildFeaturedBanner()` → swap `featured` to any `_games[index]` or hardcode different text |
| Game card order | Reorder items in the `_games` list |
| Game card press animation | Find `_GameCardState` → tweak `lowerBound` value (default `0.97`) |
| Settings icon in header | Find `_buildHeader()` → swap `Icons.settings_outlined` |

---

## I want to change a specific game

### Spy

| File | Purpose |
|---|---|
| `features/spy/screens/spy_setup_screen.dart` | Player count + spy count pickers before the game |
| `features/spy/screens/spy_game_screen.dart` | Pass-the-phone role reveal, flip card, progress dots |
| `features/spy/providers/spy_provider.dart` | Game logic — location picking, spy assignment |
| `features/spy/models/spy_game_state.dart` | State shape (players, spies, current index) |
| `assets/questions/spy_locations.json` | The list of locations (plain string array) |

Common edits:
- **Add locations** → edit `spy_locations.json`, add strings to the array
- **Change flip animation speed** → find `_flipController` duration in `spy_game_screen.dart`
- **Change spy card colour** → find `_RoleCard` → edit the purple gradient colours
- **Change location card colour** → find `_RoleCard` → edit the teal gradient colours
- **Change player min/max** → find `PlayerCountStepper` in `spy_setup_screen.dart` → edit `min`/`max`

---

### Would You Rather

| File | Purpose |
|---|---|
| `features/wyr/screens/wyr_setup_screen.dart` | Player count picker |
| `features/wyr/screens/wyr_game_screen.dart` | A/B option cards, transitions, skip button |
| `features/wyr/providers/wyr_provider.dart` | Loads + shuffles questions, tracks current index |
| `features/wyr/models/wyr_question.dart` | Question model (`optionA`, `optionB`) |
| `assets/questions/wyr_questions.json` | Question data (array of `{a, b}` objects) |

Common edits:
- **Add questions** → edit `wyr_questions.json`, add `{"a": "...", "b": "..."}` objects
- **Change option A colour** → find `_OptionCard` for label `"A"` → edit `AppColors.wyrGradient`
- **Change option B colour** → find `_OptionCard` for label `"B"` → edit the inline purple gradient
- **Change transition animation** → find `AnimatedSwitcher` in `wyr_game_screen.dart`

---

### Never Have I Ever

| File | Purpose |
|---|---|
| `features/nhie/screens/nhie_setup_screen.dart` | Player count picker + how-to-play hint |
| `features/nhie/screens/nhie_game_screen.dart` | Prompt card, vote buttons, progress bar |
| `features/nhie/providers/nhie_provider.dart` | Loads + shuffles prompts, tracks index |
| `assets/questions/nhie_questions.json` | Prompt data (plain string array) |

Common edits:
- **Add prompts** → edit `nhie_questions.json`, add strings to the array
- **Change vote button labels** → find `_VoteButton` calls in `nhie_game_screen.dart` → edit `label` and `sublabel`
- **Change card slide direction** → find `AnimatedSwitcher` → change `Offset(1.0, 0)` — use `(0, 1.0)` for vertical
- **Change progress bar colour** → find `LinearProgressIndicator` → edit `AlwaysStoppedAnimation` colour

---

## I want to add a new game

This takes exactly **5 steps** touching **5 files**. Nothing else needs to change.

---

### Step 1 — Add strings and routes

**File:** `lib/core/constants/app_strings.dart`

```dart
// Add under the existing game metadata block:
static const String charadesName = 'Charades';
static const String charadesDesc = 'Act it out. No words allowed.';
static const String charadesEmoji = '🎭';
static const String charadesPath  = 'assets/questions/charades_words.json';

// Add under AppRoutes:
static const String charadesSetup = '/charades/setup';
static const String charadesGame  = '/charades/game';
```

---

### Step 2 — Add a gradient

**File:** `lib/core/constants/app_colors.dart`

Pick one of the pre-defined free gradients (already in the file):

```dart
// Already available — just assign it to your game in Step 4:
static const LinearGradient greenGradient  = ...  // good for Charades
static const LinearGradient blueGradient   = ...  // good for Trivia
static const LinearGradient yellowGradient = ...  // good for Most Likely To
```

No code change needed here unless you want a custom colour.

---

### Step 3 — Create the game feature folder

```
lib/features/charades/
├── models/           ← optional, only if you need a custom model
├── providers/
│   └── charades_provider.dart
└── screens/
    ├── charades_setup_screen.dart
    └── charades_game_screen.dart
```

**Setup screen** — use `GameSetupShell`, zero layout work needed:

```dart
// lib/features/charades/screens/charades_setup_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/game_setup_shell.dart';
import '../../../shared/widgets/player_count_stepper.dart';

class CharadesSetupScreen extends StatefulWidget {
  const CharadesSetupScreen({super.key});

  @override
  State<CharadesSetupScreen> createState() => _CharadesSetupScreenState();
}

class _CharadesSetupScreenState extends State<CharadesSetupScreen> {
  int _players = 4;

  @override
  Widget build(BuildContext context) {
    return GameSetupShell(
      gameName: AppStrings.charadesName,
      gameDescription: AppStrings.charadesDesc,
      emoji: AppStrings.charadesEmoji,
      gradient: AppColors.greenGradient,        // ← your chosen gradient
      onStart: () => context.push(
        AppStrings.charadesGame,
        extra: {'playerCount': _players},
      ),
      settings: [
        PlayerCountStepper(
          label: 'Players',
          value: _players,
          min: 2,
          max: 16,
          onChanged: (v) => setState(() => _players = v),
        ),
      ],
    );
  }
}
```

**Provider** — copy `nhie_provider.dart` as a template (simplest pattern):

```dart
// lib/features/charades/providers/charades_provider.dart

import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/json_loader.dart';

class CharadesState {
  final List<String> words;
  final int currentIndex;
  final bool loading;

  const CharadesState({
    this.words = const [],
    this.currentIndex = 0,
    this.loading = true,
  });

  String? get current =>
      words.isNotEmpty ? words[currentIndex % words.length] : null;

  CharadesState copyWith({List<String>? words, int? currentIndex, bool? loading}) {
    return CharadesState(
      words: words ?? this.words,
      currentIndex: currentIndex ?? this.currentIndex,
      loading: loading ?? this.loading,
    );
  }
}

class CharadesNotifier extends StateNotifier<CharadesState> {
  CharadesNotifier() : super(const CharadesState()) { _load(); }

  Future<void> _load() async {
    final list = await JsonLoader.loadStringList(AppStrings.charadesPath);
    final shuffled = List<String>.from(list)..shuffle(Random());
    state = CharadesState(words: shuffled, loading: false);
  }

  void next() => state = state.copyWith(currentIndex: state.currentIndex + 1);
}

final charadesProvider =
    StateNotifierProvider.autoDispose<CharadesNotifier, CharadesState>(
  (ref) => CharadesNotifier(),
);
```

---

### Step 4 — Register routes

**File:** `lib/core/utils/app_router.dart`

Add imports at the top:

```dart
import '../../features/charades/screens/charades_setup_screen.dart';
import '../../features/charades/screens/charades_game_screen.dart';
```

Add routes in the `routes` list:

```dart
GoRoute(
  path: AppRoutes.charadesSetup,
  builder: (context, state) => const CharadesSetupScreen(),
),
GoRoute(
  path: AppRoutes.charadesGame,
  builder: (context, state) {
    final extra = state.extra as Map<String, dynamic>;
    return CharadesGameScreen(playerCount: extra['playerCount'] as int);
  },
),
```

---

### Step 5 — Add to the home dashboard

**File:** `lib/features/home/screens/home_screen.dart`

Add one entry to the `_games` list:

```dart
_GameEntry(
  name: AppStrings.charadesName,
  description: AppStrings.charadesDesc,
  emoji: AppStrings.charadesEmoji,
  gradient: AppColors.greenGradient,
  route: AppRoutes.charadesSetup,
),
```

That's it. The card appears automatically in the dashboard.

---

## JSON formats

### Flat string list
Used by: Spy locations, NHIE prompts, Charades words

```json
[
  "Airport",
  "Hospital",
  "Restaurant"
]
```

Load with: `JsonLoader.loadStringList(path)`

---

### Map list
Used by: Would You Rather (two options per question)

```json
[
  { "a": "Option A text", "b": "Option B text" },
  { "a": "Option A text", "b": "Option B text" }
]
```

Load with: `JsonLoader.loadMapList(path)`

---

## Colour rules for new games

| Gradient | Constant | Available | Good for |
|---|---|---|---|
| Teal | `spyGradient` | ❌ Used | Spy |
| Orange | `wyrGradient` | ❌ Used | Would You Rather |
| Pink–Purple | `nhieGradient` | ❌ Used | Never Have I Ever |
| Green | `greenGradient` | ✅ Free | Charades, Truth or Dare |
| Blue | `blueGradient` | ✅ Free | Trivia, Quiz |
| Yellow | `yellowGradient` | ✅ Free | Most Likely To, Ranking |

To add a completely custom gradient, go to `app_colors.dart` and add:

```dart
static const LinearGradient myGameGradient = LinearGradient(
  colors: [Color(0xFFXXXXXX), Color(0xFFXXXXXX)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
```

---

## Shared widgets reference

### `GameSetupShell`
Used by every setup screen. Handles the full layout so you only pass content.

```dart
GameSetupShell(
  gameName: 'My Game',
  gameDescription: 'Short description.',
  emoji: '🎮',
  gradient: AppColors.blueGradient,
  onStart: () => context.push(AppRoutes.myGameGame, extra: {...}),
  settings: [
    // Any widgets go here — they appear inside the settings card
    PlayerCountStepper(...),
  ],
)
```

---

### `GradientButton`
Primary CTA button with press animation and optional loading state.

```dart
GradientButton(
  label: 'Start Game',
  gradient: AppColors.spyGradient,
  icon: Icons.play_arrow_rounded,  // optional
  isLoading: false,                // optional
  onTap: () {},
)
```

---

### `GameTopBar`
In-game top bar with title and exit button.

```dart
GameTopBar(
  title: 'My Game',
  onExit: () => context.go('/home'),  // optional, defaults to /home
)
```

---

### `PlayerCountStepper`
+/− stepper used in setup screens.

```dart
PlayerCountStepper(
  label: 'Players',
  subtitle: 'Min 2, Max 10',  // optional
  value: _players,
  min: 2,
  max: 10,
  onChanged: (v) => setState(() => _players = v),
)
```

---

## Routing rules

| Situation | Use |
|---|---|
| Navigate to a new screen (adds to stack) | `context.push(AppRoutes.screen)` |
| Navigate and replace current screen | `context.go(AppRoutes.screen)` |
| Go back one screen | `context.pop()` |
| Exit a game back to home | `context.go('/home')` — always use `go`, not `pop` |
| Pass data to next screen | `context.push(route, extra: {'key': value})` |
| Read data in destination | `state.extra as Map<String, dynamic>` |

---

## Scaling checklist

When adding game #4, #5, #6 — tick these off:

- [ ] Strings + routes added to `app_strings.dart`
- [ ] Gradient assigned (or new one added to `app_colors.dart`)
- [ ] `features/my_game/` folder created with `providers/` and `screens/`
- [ ] Setup screen uses `GameSetupShell`
- [ ] Game screen uses `GameTopBar`
- [ ] Provider uses `StateNotifierProvider.autoDispose`
- [ ] JSON file added to `assets/questions/`
- [ ] JSON path registered in `pubspec.yaml` under `assets:`
- [ ] Two routes added to `app_router.dart`
- [ ] One `_GameEntry` added to `home_screen.dart`

---

## pubspec.yaml — registering new assets

Every new JSON file must be declared here or Flutter won't find it:

```yaml
flutter:
  assets:
    - assets/questions/spy_locations.json
    - assets/questions/wyr_questions.json
    - assets/questions/nhie_questions.json
    - assets/questions/charades_words.json    # ← add new files here
```

Run `flutter pub get` after editing `pubspec.yaml`.
