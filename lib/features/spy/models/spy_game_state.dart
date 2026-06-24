class SpyGameState {
  final List<String> locations;
  final String currentLocation;
  final List<int> spyIndices;
  final int totalPlayers;
  final int currentRevealIndex; // which player's card is being shown
  final bool gameStarted;

  const SpyGameState({
    this.locations = const [],
    this.currentLocation = '',
    this.spyIndices = const [],
    this.totalPlayers = 4,
    this.currentRevealIndex = 0,
    this.gameStarted = false,
  });

  bool get isSpy => spyIndices.contains(currentRevealIndex);
  bool get allRevealed => currentRevealIndex >= totalPlayers;

  SpyGameState copyWith({
    List<String>? locations,
    String? currentLocation,
    List<int>? spyIndices,
    int? totalPlayers,
    int? currentRevealIndex,
    bool? gameStarted,
  }) {
    return SpyGameState(
      locations: locations ?? this.locations,
      currentLocation: currentLocation ?? this.currentLocation,
      spyIndices: spyIndices ?? this.spyIndices,
      totalPlayers: totalPlayers ?? this.totalPlayers,
      currentRevealIndex: currentRevealIndex ?? this.currentRevealIndex,
      gameStarted: gameStarted ?? this.gameStarted,
    );
  }
}
