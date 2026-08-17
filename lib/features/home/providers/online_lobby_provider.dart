import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/json_loader.dart';
import '../models/online_lobby_state.dart';

class OnlineLobbyNotifier extends StateNotifier<OnlineLobbyState> {
  Timer? _pollTimer;
  List<String> _spyLocations = [];

  OnlineLobbyNotifier() : super(const OnlineLobbyState());

  // Determine API URL based on platform/origin
  String get _apiUrl {
    if (kIsWeb) {
      final origin = Uri.base.origin;
      if (origin.contains('localhost') || origin.contains('127.0.0.1')) {
        return 'http://localhost:3000/api/lobby';
      }
      return '$origin/api/lobby';
    }
    // Mobile or production fallback
    return 'https://party-game-drab.vercel.app/api/lobby';
  }

  // We are always configured for Vercel edge functions
  bool get isConfigured => true;

  Future<bool> createRoom(String playerName, String gameType) async {
    try {
      _spyLocations = await JsonLoader.loadStringList(AppStrings.spyLocationsPath);
    } catch (_) {
      _spyLocations = ['Submarine', 'Space Station', 'Circus', 'Pirate Ship', 'Casino'];
    }

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'create',
          'data': {
            'playerName': playerName,
            'gameType': gameType,
          }
        }),
      );

      if (response.statusCode == 200) {
        final resBody = json.decode(response.body);
        final roomState = resBody['state'];
        final myId = resBody['myId'] as String;

        final hostPlayersList = (roomState['players'] as List<dynamic>?)
            ?.map((p) => OnlinePlayer.fromJson(p as Map<String, dynamic>))
            .toList() ?? [];

        state = OnlineLobbyState(
          roomId: roomState['roomId'] as String,
          gameType: roomState['gameType'] as String,
          status: roomState['status'] as String,
          players: hostPlayersList,
          myId: myId,
          isConnected: true,
          chats: roomState['chats'] as List<dynamic>? ?? [],
          gameState: roomState['gameState'] as Map<String, dynamic>? ?? {},
        );

        _startPolling(state.roomId!);
        return true;
      } else {
        state = state.copyWith(error: 'Failed to create room. Server error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      state = state.copyWith(error: 'Connection error: $e');
      return false;
    }
  }

  Future<bool> joinRoom(String roomId, String playerName) async {
    final cleanRoomId = roomId.trim().toUpperCase();
    if (cleanRoomId.length != 4) {
      state = state.copyWith(error: 'Invalid Room Code. Must be 4 letters.');
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse('$_apiUrl?room=$cleanRoomId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'join',
          'data': {
            'playerName': playerName,
          }
        }),
      );

      if (response.statusCode == 200) {
        final resBody = json.decode(response.body);
        final roomState = resBody['state'];
        final myId = resBody['myId'] as String;

        final playersList = (roomState['players'] as List<dynamic>?)
            ?.map((p) => OnlinePlayer.fromJson(p as Map<String, dynamic>))
            .toList() ?? [];

        state = OnlineLobbyState(
          roomId: roomState['roomId'] as String,
          gameType: roomState['gameType'] as String,
          status: roomState['status'] as String,
          players: playersList,
          myId: myId,
          isConnected: true,
          chats: roomState['chats'] as List<dynamic>? ?? [],
          gameState: roomState['gameState'] as Map<String, dynamic>? ?? {},
        );

        _startPolling(state.roomId!);
        return true;
      } else {
        final errorMsg = json.decode(response.body)['error'] ?? 'Room not found.';
        state = state.copyWith(error: errorMsg);
        return false;
      }
    } catch (e) {
      state = state.copyWith(error: 'Connection error: $e');
      return false;
    }
  }

  void _startPolling(String roomId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 1200), (timer) async {
      await _fetchRoomState(roomId);
    });
  }

  Future<void> _fetchRoomState(String roomId) async {
    if (!mounted || state.roomId == null) return;

    try {
      final response = await http.get(Uri.parse('$_apiUrl?room=$roomId'));
      if (response.statusCode == 200) {
        final roomState = json.decode(response.body);
        
        final playersList = (roomState['players'] as List<dynamic>?)
            ?.map((p) => OnlinePlayer.fromJson(p as Map<String, dynamic>))
            .toList() ?? [];

        final pendingActions = roomState['actions'] as List<dynamic>? ?? [];

        // Check if I was kicked or room closed
        final amIInList = playersList.any((p) => p.id == state.myId);
        if (!amIInList) {
          leaveRoom();
          return;
        }

        // Host side action processor
        if (state.isHost && pendingActions.isNotEmpty) {
          _processPendingActions(pendingActions);
        } else {
          // Normal state sync
          state = state.copyWith(
            roomId: roomState['roomId'] as String,
            status: roomState['status'] as String,
            gameType: roomState['gameType'] as String,
            players: playersList,
            chats: roomState['chats'] as List<dynamic>? ?? [],
            gameState: roomState['gameState'] as Map<String, dynamic>? ?? {},
            error: null,
          );
        }
      } else if (response.statusCode == 404) {
        state = state.copyWith(error: 'Room closed or not found.');
        leaveRoom();
      }
    } catch (e) {
      debugPrint('Polling state error: $e');
    }
  }

  void _processPendingActions(List<dynamic> actions) {
    if (!state.isHost) return;

    final newGameState = Map<String, dynamic>.from(state.gameState);

    for (final action in actions) {
      final senderId = action['senderId'] as String;
      final type = action['type'] as String?;

      if (state.gameType == 'truth_dare') {
        _handleTruthDareAction(type, senderId, action, newGameState);
      } else if (state.gameType == 'wyr') {
        _handleWyrAction(type, senderId, action, newGameState);
      } else if (state.gameType == 'nhie') {
        _handleNhieAction(type, senderId, action, newGameState);
      } else if (state.gameType == 'spy') {
        _handleSpyAction(type, senderId, action, newGameState);
      }
    }

    // Host updates state and clears actions queue on server
    sendGameAction('sync_all', newGameState);
  }

  Future<void> leaveRoom() async {
    _pollTimer?.cancel();
    _pollTimer = null;

    if (state.roomId != null && state.myId != null) {
      try {
        await http.post(
          Uri.parse('$_apiUrl?room=${state.roomId}'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'action': 'leave',
            'senderId': state.myId,
          }),
        );
      } catch (_) {}
    }

    state = const OnlineLobbyState();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  // --- Dynamic Game Control Actions (Host and Guests) ---

  Future<void> changeGameType(String newGameType) async {
    if (!state.isHost || state.roomId == null) return;

    try {
      final response = await http.post(
        Uri.parse('$_apiUrl?room=${state.roomId}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'change_game',
          'data': {'gameType': newGameType}
        }),
      );

      if (response.statusCode == 200) {
        final roomState = json.decode(response.body)['state'];
        state = state.copyWith(
          gameType: roomState['gameType'] as String,
          gameState: {},
        );
      }
    } catch (e) {
      debugPrint('Change game error: $e');
    }
  }

  Future<void> startGame() async {
    if (!state.isHost || state.roomId == null) return;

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

    try {
      final response = await http.post(
        Uri.parse('$_apiUrl?room=${state.roomId}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'start_game',
          'data': {'gameState': initialGameState}
        }),
      );

      if (response.statusCode == 200) {
        final roomState = json.decode(response.body)['state'];
        state = state.copyWith(
          status: 'playing',
          gameState: roomState['gameState'] as Map<String, dynamic>? ?? {},
        );
      }
    } catch (e) {
      debugPrint('Start game error: $e');
    }
  }

  // Dispatch action: Host posts directly, Guests push to queue
  Future<void> sendGameAction(String type, Map<String, dynamic> actionData) async {
    if (state.roomId == null) return;

    try {
      if (state.isHost) {
        // Host updates the shared game state directly
        final response = await http.post(
          Uri.parse('$_apiUrl?room=${state.roomId}'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'action': 'game_action',
            'data': actionData,
          }),
        );
        if (response.statusCode == 200) {
          final roomState = json.decode(response.body)['state'];
          state = state.copyWith(
            gameState: roomState['gameState'] as Map<String, dynamic>? ?? {},
          );
        }
      } else {
        // Guests push to the actions queue
        await http.post(
          Uri.parse('$_apiUrl?room=${state.roomId}'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'action': 'guest_action',
            'senderId': state.myId,
            'data': {'type': type, ...actionData},
          }),
        );
      }
    } catch (e) {
      debugPrint('Send game action error: $e');
    }
  }

  // --- Real-time Chat ---

  Future<void> sendChatMessage(String message) async {
    if (state.roomId == null || state.myId == null) return;

    final me = state.players.firstWhere((p) => p.id == state.myId);

    try {
      final response = await http.post(
        Uri.parse('$_apiUrl?room=${state.roomId}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'chat',
          'data': {
            'senderName': me.name,
            'message': message,
          }
        }),
      );

      if (response.statusCode == 200) {
        final roomState = json.decode(response.body)['state'];
        state = state.copyWith(
          chats: roomState['chats'] as List<dynamic>? ?? [],
        );
      }
    } catch (e) {
      debugPrint('Send chat message error: $e');
    }
  }

  // --- Initial Game State Creators ---

  Map<String, dynamic> _initializeSpyState() {
    final rand = Random();
    final activeIndex = rand.nextInt(state.players.length);
    final spyIndex = rand.nextInt(state.players.length);
    final location = _spyLocations.isNotEmpty
        ? _spyLocations[rand.nextInt(_spyLocations.length)]
        : 'Submarine';
    
    return {
      'spyPlayerId': state.players[spyIndex].id,
      'location': location,
      'revealed': <String>[],
    };
  }

  Map<String, dynamic> _initializeWyrState() {
    return {
      'questionIndex': 0,
      'votesA': <String>[],
      'votesB': <String>[],
    };
  }

  Map<String, dynamic> _initializeNhieState() {
    return {
      'promptIndex': 0,
      'haves': <String>[],
      'havents': <String>[],
    };
  }

  Map<String, dynamic> _initializeTruthDareState() {
    final rand = Random();
    final activeIndex = rand.nextInt(state.players.length);
    return {
      'activePlayerId': state.players[activeIndex].id,
      'status': 'spinning', // spinning, choosing, answering
      'choice': 'none', // truth, dare, none
      'prompt': '',
      'answerText': '',
    };
  }

  // --- Game-specific State Handlers (Host Only) ---

  void _handleTruthDareAction(String? type, String senderId, Map<String, dynamic> data, Map<String, dynamic> current) {
    final activePlayerId = current['activePlayerId'] as String;

    if (type == 'spin_complete' && senderId == state.myId) {
      final nextPlayer = data['selectedPlayerId'] as String;
      current['activePlayerId'] = nextPlayer;
      current['status'] = 'choosing';
      current['choice'] = 'none';
      current['prompt'] = '';
      current['answerText'] = '';
    } else if (type == 'choose' && senderId == activePlayerId) {
      current['choice'] = data['choice'];
      current['prompt'] = data['prompt'];
      current['status'] = 'answering';
      current['answerText'] = '';
    } else if (type == 'answer' && senderId == activePlayerId) {
      current['answerText'] = data['answerText'];
    } else if (type == 'complete' && senderId == activePlayerId) {
      current['status'] = 'spinning';
      current['choice'] = 'none';
      current['prompt'] = '';
      current['answerText'] = '';
    }
  }

  void _handleWyrAction(String? type, String senderId, Map<String, dynamic> data, Map<String, dynamic> current) {
    if (type == 'vote') {
      final vote = data['vote'] as String;
      final List<dynamic> votesA = List<dynamic>.from(current['votesA'] ?? []);
      final List<dynamic> votesB = List<dynamic>.from(current['votesB'] ?? []);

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
      final vote = data['vote'] as String;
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
      final rand = Random();
      final spyIndex = rand.nextInt(state.players.length);
      final location = _spyLocations.isNotEmpty
          ? _spyLocations[rand.nextInt(_spyLocations.length)]
          : 'Submarine';
      current['spyPlayerId'] = state.players[spyIndex].id;
      current['location'] = location;
      current['revealed'] = <String>[];
    }
  }
}

final onlineLobbyProvider = StateNotifierProvider<OnlineLobbyNotifier, OnlineLobbyState>(
  (ref) => OnlineLobbyNotifier(),
);
