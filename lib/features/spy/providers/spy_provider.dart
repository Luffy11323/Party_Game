import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/spy_game_state.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/json_loader.dart';

class SpyGameNotifier extends StateNotifier<SpyGameState> {
  SpyGameNotifier() : super(const SpyGameState());

  Future<void> startGame({
    required int playerCount,
    required int spyCount,
  }) async {
    final locations = await JsonLoader.loadStringList(AppStrings.spyLocationsPath);
    if (locations.isEmpty) return;

    final random = Random();
    final location = locations[random.nextInt(locations.length)];

    // Pick random spy indices
    final indices = List<int>.generate(playerCount, (i) => i)..shuffle(random);
    final spyIndices = indices.take(spyCount).toList();

    state = SpyGameState(
      locations: locations,
      currentLocation: location,
      spyIndices: spyIndices,
      totalPlayers: playerCount,
      currentRevealIndex: 0,
      gameStarted: true,
    );
  }

  /// After a player peeks at their card, advance to the next player.
  void nextPlayer() {
    state = state.copyWith(
      currentRevealIndex: state.currentRevealIndex + 1,
    );
  }

  void resetGame() {
    state = const SpyGameState();
  }
}

final spyGameProvider =
    StateNotifierProvider<SpyGameNotifier, SpyGameState>(
  (ref) => SpyGameNotifier(),
);
