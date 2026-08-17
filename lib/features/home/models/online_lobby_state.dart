class OnlinePlayer {
  final String id;
  final String name;
  final bool isHost;

  const OnlinePlayer({
    required this.id,
    required this.name,
    required this.isHost,
  });

  factory OnlinePlayer.fromJson(Map<String, dynamic> json) {
    return OnlinePlayer(
      id: json['id'] as String,
      name: json['name'] as String,
      isHost: json['isHost'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isHost': isHost,
      };
}

class OnlineLobbyState {
  final String? roomId;
  final String gameType; // 'spy', 'wyr', 'nhie', 'truth_dare'
  final String status; // 'lobby', 'playing'
  final List<OnlinePlayer> players;
  final String? myId;
  final bool isConnected;
  final String? error;
  final List<dynamic> chats;
  
  // Game-specific shared state fields (synchronized in real-time)
  final Map<String, dynamic> gameState;

  const OnlineLobbyState({
    this.roomId,
    this.gameType = 'truth_dare',
    this.status = 'lobby',
    this.players = const [],
    this.myId,
    this.isConnected = false,
    this.error,
    this.chats = const [],
    this.gameState = const {},
  });

  bool get isHost {
    if (players.isEmpty || myId == null) return false;
    final me = players.firstWhere(
      (p) => p.id == myId,
      orElse: () => const OnlinePlayer(id: '', name: '', isHost: false),
    );
    return me.isHost;
  }

  OnlineLobbyState copyWith({
    String? roomId,
    String? gameType,
    String? status,
    List<OnlinePlayer>? players,
    String? myId,
    bool? isConnected,
    String? error,
    List<dynamic>? chats,
    Map<String, dynamic>? gameState,
  }) {
    return OnlineLobbyState(
      roomId: roomId ?? this.roomId,
      gameType: gameType ?? this.gameType,
      status: status ?? this.status,
      players: players ?? this.players,
      myId: myId ?? this.myId,
      isConnected: isConnected ?? this.isConnected,
      error: error ?? this.error,
      chats: chats ?? this.chats,
      gameState: gameState ?? this.gameState,
    );
  }
}
