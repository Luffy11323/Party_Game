class TruthDareState {
  final List<String> truths;
  final List<String> dares;
  final List<String> players;
  final int currentPlayerIndex;
  final String? selectedPrompt;
  final String currentChoice; // 'truth', 'dare', 'none'
  final bool loading;
  final bool isSpinning;

  const TruthDareState({
    this.truths = const [],
    this.dares = const [],
    this.players = const [],
    this.currentPlayerIndex = 0,
    this.selectedPrompt,
    this.currentChoice = 'none',
    this.loading = true,
    this.isSpinning = false,
  });

  String get activePlayer =>
      players.isNotEmpty ? players[currentPlayerIndex % players.length] : 'Player';

  TruthDareState copyWith({
    List<String>? truths,
    List<String>? dares,
    List<String>? players,
    int? currentPlayerIndex,
    String? selectedPrompt,
    String? currentChoice,
    bool? loading,
    bool? isSpinning,
  }) {
    return TruthDareState(
      truths: truths ?? this.truths,
      dares: dares ?? this.dares,
      players: players ?? this.players,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      selectedPrompt: selectedPrompt ?? this.selectedPrompt,
      currentChoice: currentChoice ?? this.currentChoice,
      loading: loading ?? this.loading,
      isSpinning: isSpinning ?? this.isSpinning,
    );
  }
}
