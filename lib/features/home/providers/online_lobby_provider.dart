import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/json_loader.dart';
import '../models/online_lobby_state.dart';

class OnlineLobbyNotifier extends StateNotifier<OnlineLobbyState> {
  RealtimeChannel? _channel;
  bool _isSupabaseInitialized = false;
  List<String> _spyLocations = [];

  OnlineLobbyNotifier() : super(const OnlineLobbyState()) {
    _checkSupabase();
  }

  void _checkSupabase() {
    try {
      // Check if Supabase client is initialized and valid
      final client = Supabase.instance.client;
      _isSupabaseInitialized = client.supabaseUrl.isNotEmpty && 
                              !client.supabaseUrl.contains('YOUR_SUPABASE_URL');
    } catch (_) {
      _isSupabaseInitialized = false;
    }
  }

  bool get isConfigured => _isSupabaseInitialized;

  // Initialize and connect to the room channel
  Future<bool> createRoom(String playerName, String gameType) async {
    _checkSupabase();
    if (!_isSupabaseInitialized) {
      state = state.copyWith(error: 'Supabase is not configured yet. Please configure Supabase URL and Anon Key.');
      return false;
    }

    try {
      _spyLocations = await JsonLoader.loadStringList(AppStrings.spyLocationsPath);
    } catch (_) {
      _spyLocations = ['Submarine', 'Space Station', 'Circus', 'Pirate Ship', 'Casino'];
    }

    final roomId = _generateRoomCode();
    final myId = _generateId();
    final me = OnlinePlayer(id: myId, name: playerName, isHost: true);

    state = OnlineLobbyState(
      roomId: roomId,
      gameType: gameType,
      status: 'lobby',
      players: [me],
      myId: myId,
      isConnected: true,
      gameState: {},
    );

    await _connectToChannel(roomId);
    _broadcastSync();
    return true;
  }

  Future<bool> joinRoom(String roomId, String playerName) async {
    _checkSupabase();
    if (!_isSupabaseInitialized) {
      state = state.copyWith(error: 'Supabase is not configured yet.');
      return false;
    }

    final cleanRoomId = roomId.trim().toUpperCase();
    if (cleanRoomId.length != 4) {
      state = state.copyWith(error: 'Invalid Room Code. Must be 4 letters.');
      return false;
    }

    final myId = _generateId();
    state = OnlineLobbyState(
      roomId: cleanRoomId,
      myId: myId,
      isConnected: false,
    );

    await _connectToChannel(cleanRoomId);

    // Request join
    _sendAction('join', {'id': myId, 'name': playerName});
    
    // Wait for Host to sync. If we don't get a sync in 4 seconds, time out.
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && !state.isConnected && state.error == null) {
        state = state.copyWith(error: 'Could not connect to room. Host might be offline.');
        leaveRoom();
      }
    });

    return true;
  }

  void leaveRoom() {
    if (_channel != null) {
      if (state.roomId != null) {
        _sendAction('leave', {'id': state.myId});
      }
      Supabase.instance.client.removeChannel(_channel!);
      _channel = null;
    }
    state = const OnlineLobbyState();
  }

  // --- Real-time Actions & Sync ---

  Future<void> _connectToChannel(String roomId) async {
    if (_channel != null) {
      Supabase.instance.client.removeChannel(_channel!);
    }

    _channel = Supabase.instance.client.channel('room_$roomId');

    // 1. Listen for Host's sync state updates
    _channel!.onBroadcast(
      event: 'sync_state',
      callback: (payload) {
        if (!mounted) return;
        
        final hostRoomId = payload['roomId'] as String?;
        final hostStatus = payload['status'] as String?;
        final hostGameType = payload['gameType'] as String?;
        final hostPlayersList = (payload['players'] as List<dynamic>?)
            ?.map((p) => OnlinePlayer.fromJson(p as Map<String, dynamic>))
            .toList() ?? [];

        // Check if I am still in this player list (otherwise I might have been kicked or left)
        final amIInList = hostPlayersList.any((p) => p.id == state.myId);

        if (state.isHost) {
          // As a Host, we ignore sync states from others
          return;
        }

        if (amIInList) {
          state = state.copyWith(
            roomId: hostRoomId,
            status: hostStatus,
            gameType: hostGameType,
            players: hostPlayersList,
            isConnected: true,
            gameState: payload['gameState'] as Map<String, dynamic>? ?? {},
            error: null,
          );
        }
      },
    );

    // 2. Listen for Client Actions (Host only handles these)
    _channel!.onBroadcast(
      event: 'client_action',
      callback: (payload) {
        if (!mounted || !state.isHost) return;

        final actionType = payload['type'] as String?;
        final data = payload['data'] as Map<String, dynamic>? ?? {};

        if (actionType == 'join') {
          final newPlayer = OnlinePlayer(id: data['id'], name: data['name'], isHost: false);
          
          // Check if already in lobby to prevent duplicate listings
          if (!state.players.any((p) => p.id == newPlayer.id)) {
            final updatedPlayers = [...state.players, newPlayer];
            state = state.copyWith(players: updatedPlayers);
            _broadcastSync();
          }
        } else if (actionType == 'leave') {
          final idToRemove = data['id'];
          final updatedPlayers = state.players.where((p) => p.id != idToRemove).toList();
          state = state.copyWith(players: updatedPlayers);
          _broadcastSync();
        } else if (actionType == 'game_action') {
          _handleGameAction(payload['senderId'] as String, data);
        }
      },
    );

    _channel!.subscribe();
  }

  // Host sends its current state to all clients
  void _broadcastSync() {
    if (_channel == null || state.roomId == null) return;

    _channel!.sendBroadcast(
      event: 'sync_state',
      payload: {
        'roomId': state.roomId,
        'status': state.status,
        'gameType': state.gameType,
        'players': state.players.map((p) => p.toJson()).toList(),
        'gameState': state.gameState,
      },
    );
  }

  // Client sends action to Host
  void _sendAction(String type, Map<String, dynamic> data) {
    if (_channel == null) return;

    _channel!.sendBroadcast(
      event: 'client_action',
      payload: {
        'type': type,
        'senderId': state.myId,
        'data': data,
      },
    );
  }

  // --- Dynamic Game Control Actions (Host Calls Directly, Clients send actions) ---

  // Host changes the active game in the lobby
  void changeGameType(String newGameType) {
    if (!state.isHost) return;
    state = state.copyWith(gameType: newGameType, gameState: {});
    _broadcastSync();
  }

  // Host starts the active game
  void startGame() {
    if (!state.isHost) return;
    
    // Set status to playing and initialize game states
    Map<String, dynamic> initialGameState = {};
    
    if (state.gameType == 'spy') {
      initialGameState = _initializeSpyState();
    } else if (state.gameType == 'wyr') {
      initialGameState = _initializeWyrState();
    } else if (state.gameType == 'nhie') {
      initialGameState = _initializeNhieState();
    } else if (state.gameType == 'truth_dare') {
      initialGameState = _initializeTruthDareState();
    }

    state = state.copyWith(status: 'playing', gameState: initialGameState);
    _broadcastSync();
  }

  // Clients use this to submit actions in-game
  void sendGameAction(String type, Map<String, dynamic> actionData) {
    if (state.isHost) {
      _handleGameAction(state.myId!, {'type': type, ...actionData});
    } else {
      _sendAction('game_action', {'type': type, ...actionData});
    }
  }

  // Host handles incoming game actions and computes the next state
  void _handleGameAction(String senderId, Map<String, dynamic> data) {
    if (!state.isHost) return;

    final actionType = data['type'] as String?;
    final newGameState = Map<String, dynamic>.from(state.gameState);

    // Dynamic actions based on game type
    if (state.gameType == 'truth_dare') {
      _handleTruthDareAction(actionType, senderId, data, newGameState);
    } else if (state.gameType == 'wyr') {
      _handleWyrAction(actionType, senderId, data, newGameState);
    } else if (state.gameType == 'nhie') {
      _handleNhieAction(actionType, senderId, data, newGameState);
    } else if (state.gameType == 'spy') {
      _handleSpyAction(actionType, senderId, data, newGameState);
    }

    state = state.copyWith(gameState: newGameState);
    _broadcastSync();
  }

  // --- Initial Game State Creators ---

  Map<String, dynamic> _initializeSpyState() {
    final rand = Random();
    // Choose active player who is drawing roles
    final activeIndex = rand.nextInt(state.players.length);
    final spyIndex = rand.nextInt(state.players.length);
    final location = _spyLocations.isNotEmpty
        ? _spyLocations[rand.nextInt(_spyLocations.length)]
        : 'Submarine';
    
    return {
      'activeIndex': activeIndex,
      'spyPlayerId': state.players[spyIndex].id,
      'location': location,
      'revealed': <String>[], // List of player IDs who viewed their role
    };
  }

  Map<String, dynamic> _initializeWyrState() {
    return {
      'questionIndex': 0,
      'votesA': <String>[], // player IDs
      'votesB': <String>[], // player IDs
    };
  }

  Map<String, dynamic> _initializeNhieState() {
    return {
      'promptIndex': 0,
      'haves': <String>[], // player IDs
      'havents': <String>[], // player IDs
    };
  }

  Map<String, dynamic> _initializeTruthDareState() {
    // Select a random active player to start
    final rand = Random();
    final activeIndex = rand.nextInt(state.players.length);
    return {
      'activePlayerId': state.players[activeIndex].id,
      'status': 'spinning', // spinning, choosing, answering
      'choice': 'none', // truth, dare, none
      'prompt': '',
    };
  }

  // --- Game-specific State Handlers (Host Only) ---

  void _handleTruthDareAction(String? type, String senderId, Map<String, dynamic> data, Map<String, dynamic> current) {
    final activePlayerId = current['activePlayerId'] as String;

    if (type == 'spin_complete' && senderId == state.myId) {
      // Host selects the next player randomly or sequentially
      final nextPlayer = data['selectedPlayerId'] as String;
      current['activePlayerId'] = nextPlayer;
      current['status'] = 'choosing';
      current['choice'] = 'none';
      current['prompt'] = '';
    } else if (type == 'choose' && senderId == activePlayerId) {
      current['choice'] = data['choice']; // 'truth' or 'dare'
      current['prompt'] = data['prompt'];
      current['status'] = 'answering';
    } else if (type == 'complete' && senderId == activePlayerId) {
      // Reset back to spinning for next round
      current['status'] = 'spinning';
      current['choice'] = 'none';
      current['prompt'] = '';
    }
  }

  void _handleWyrAction(String? type, String senderId, Map<String, dynamic> data, Map<String, dynamic> current) {
    if (type == 'vote') {
      final vote = data['vote'] as String; // 'A' or 'B'
      final List<dynamic> votesA = List<dynamic>.from(current['votesA'] ?? []);
      final List<dynamic> votesB = List<dynamic>.from(current['votesB'] ?? []);

      // Remove previous vote if any
      votesA.remove(senderId);
      votesB.remove(senderId);

      if (vote == 'A') {
        votesA.add(senderId);
      } else {
        votesB.add(senderId);
      }

      current['votesA'] = votesA;
      current['votesB'] = votesB;
    } else if (type == 'next' && senderId == state.myId) {
      current['questionIndex'] = (current['questionIndex'] as int? ?? 0) + 1;
      current['votesA'] = <String>[];
      current['votesB'] = <String>[];
    }
  }

  void _handleNhieAction(String? type, String senderId, Map<String, dynamic> data, Map<String, dynamic> current) {
    if (type == 'vote') {
      final vote = data['vote'] as String; // 'have' or 'havent'
      final List<dynamic> haves = List<dynamic>.from(current['haves'] ?? []);
      final List<dynamic> havents = List<dynamic>.from(current['havents'] ?? []);

      haves.remove(senderId);
      havents.remove(senderId);

      if (vote == 'have') {
        haves.add(senderId);
      } else {
        havents.add(senderId);
      }

      current['haves'] = haves;
      current['havents'] = havents;
    } else if (type == 'next' && senderId == state.myId) {
      current['promptIndex'] = (current['promptIndex'] as int? ?? 0) + 1;
      current['haves'] = <String>[];
      current['havents'] = <String>[];
    }
  }

  void _handleSpyAction(String? type, String senderId, Map<String, dynamic> data, Map<String, dynamic> current) {
    if (type == 'reveal') {
      final List<dynamic> revealed = List<dynamic>.from(current['revealed'] ?? []);
      if (!revealed.contains(senderId)) {
        revealed.add(senderId);
      }
      current['revealed'] = revealed;
    } else if (type == 'next' && senderId == state.myId) {
      // Re-initialize a new Spy game state
      final rand = Random();
      final activeIndex = rand.nextInt(state.players.length);
      final spyIndex = rand.nextInt(state.players.length);
      final location = _spyLocations.isNotEmpty
          ? _spyLocations[rand.nextInt(_spyLocations.length)]
          : 'Submarine';
      current['activeIndex'] = activeIndex;
      current['spyPlayerId'] = state.players[spyIndex].id;
      current['location'] = location;
      current['revealed'] = <String>[];
    }
  }

  // --- Helper Generators ---

  String _generateRoomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ'; // Removed ambiguous characters like I, O, 1, 0
    final rand = Random();
    return List.generate(4, (index) => chars[rand.nextInt(chars.length)]).join();
  }

  String _generateId() {
    final rand = Random();
    return DateTime.now().millisecondsSinceEpoch.toString() + rand.nextInt(1000).toString();
  }
}

final onlineLobbyProvider = StateNotifierProvider<OnlineLobbyNotifier, OnlineLobbyState>(
  (ref) => OnlineLobbyNotifier(),
);
