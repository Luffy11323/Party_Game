import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/json_loader.dart';
import '../models/truth_dare_state.dart';

class TruthDareNotifier extends StateNotifier<TruthDareState> {
  int _truthIndex = 0;
  int _dareIndex = 0;

  TruthDareNotifier() : super(const TruthDareState()) {
    _load();
  }

  Future<void> _load() async {
    final truthsList = await JsonLoader.loadStringList(AppStrings.truthQuestionsPath);
    final daresList = await JsonLoader.loadStringList(AppStrings.dareQuestionsPath);

    final rand = Random();
    final shuffledTruths = List<String>.from(truthsList)..shuffle(rand);
    final shuffledDares = List<String>.from(daresList)..shuffle(rand);

    state = TruthDareState(
      truths: shuffledTruths,
      dares: shuffledDares,
      loading: false,
    );
  }

  void setupGame(List<String> playerList) {
    // Pick a random player to start
    final startIndex = playerList.isNotEmpty ? Random().nextInt(playerList.length) : 0;
    state = state.copyWith(
      players: playerList,
      currentPlayerIndex: startIndex,
      currentChoice: 'none',
      selectedPrompt: null,
      isSpinning: false,
    );
  }

  void chooseTruth() {
    if (state.truths.isEmpty) return;
    
    final prompt = state.truths[_truthIndex % state.truths.length];
    _truthIndex++;

    state = state.copyWith(
      currentChoice: 'truth',
      selectedPrompt: prompt,
    );
  }

  void chooseDare() {
    if (state.dares.isEmpty) return;
    
    final prompt = state.dares[_dareIndex % state.dares.length];
    _dareIndex++;

    state = state.copyWith(
      currentChoice: 'dare',
      selectedPrompt: prompt,
    );
  }

  void startSpinning() {
    state = state.copyWith(isSpinning: true, currentChoice: 'none', selectedPrompt: null);
  }

  void stopSpinning(int selectedPlayerIndex) {
    state = state.copyWith(
      currentPlayerIndex: selectedPlayerIndex,
      isSpinning: false,
    );
  }

  void nextTurn() {
    // Advance sequentially by default if they don't spin, or reset state
    state = state.copyWith(
      currentChoice: 'none',
      selectedPrompt: null,
      currentPlayerIndex: (state.currentPlayerIndex + 1) % state.players.length,
    );
  }
}

final truthDareProvider =
    StateNotifierProvider.autoDispose<TruthDareNotifier, TruthDareState>(
  (ref) => TruthDareNotifier(),
);
