import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/json_loader.dart';

class NhieState {
  final List<String> prompts;
  final int currentIndex;
  final bool loading;

  const NhieState({
    this.prompts = const [],
    this.currentIndex = 0,
    this.loading = true,
  });

  String? get current =>
      prompts.isNotEmpty ? prompts[currentIndex % prompts.length] : null;

  NhieState copyWith({
    List<String>? prompts,
    int? currentIndex,
    bool? loading,
  }) {
    return NhieState(
      prompts: prompts ?? this.prompts,
      currentIndex: currentIndex ?? this.currentIndex,
      loading: loading ?? this.loading,
    );
  }
}

class NhieNotifier extends StateNotifier<NhieState> {
  NhieNotifier() : super(const NhieState()) {
    _load();
  }

  Future<void> _load() async {
    final list = await JsonLoader.loadStringList(AppStrings.nhieQuestionsPath);
    final shuffled = List<String>.from(list)..shuffle(Random());
    state = NhieState(prompts: shuffled, loading: false);
  }

  void next() {
    state = state.copyWith(currentIndex: state.currentIndex + 1);
  }

  void shuffle() {
    final shuffled = List<String>.from(state.prompts)..shuffle(Random());
    state = state.copyWith(prompts: shuffled, currentIndex: 0);
  }
}

final nhieProvider =
    StateNotifierProvider.autoDispose<NhieNotifier, NhieState>(
  (ref) => NhieNotifier(),
);
