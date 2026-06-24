import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/wyr_question.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/json_loader.dart';

class WyrState {
  final List<WyrQuestion> questions;
  final int currentIndex;
  final bool loading;

  const WyrState({
    this.questions = const [],
    this.currentIndex = 0,
    this.loading = true,
  });

  WyrQuestion? get current =>
      questions.isNotEmpty ? questions[currentIndex % questions.length] : null;

  WyrState copyWith({
    List<WyrQuestion>? questions,
    int? currentIndex,
    bool? loading,
  }) {
    return WyrState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      loading: loading ?? this.loading,
    );
  }
}

class WyrNotifier extends StateNotifier<WyrState> {
  WyrNotifier() : super(const WyrState()) {
    _load();
  }

  Future<void> _load() async {
    final maps = await JsonLoader.loadMapList(AppStrings.wyrQuestionsPath);
    final questions = maps.map(WyrQuestion.fromMap).toList()..shuffle(Random());
    state = WyrState(questions: questions, loading: false);
  }

  void next() {
    state = state.copyWith(currentIndex: state.currentIndex + 1);
  }

  void shuffle() {
    final shuffled = List<WyrQuestion>.from(state.questions)..shuffle(Random());
    state = state.copyWith(questions: shuffled, currentIndex: 0);
  }
}

final wyrProvider =
    StateNotifierProvider.autoDispose<WyrNotifier, WyrState>(
  (ref) => WyrNotifier(),
);
