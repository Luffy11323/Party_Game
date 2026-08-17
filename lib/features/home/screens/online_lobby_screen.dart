import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/game_top_bar.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../providers/online_lobby_provider.dart';

class OnlineLobbyScreen extends ConsumerStatefulWidget {
  final String? initialRoomId;
  final String? initialGameType;

  const OnlineLobbyScreen({
    super.key,
    this.initialRoomId,
    this.initialGameType,
  });

  @override
  ConsumerState<OnlineLobbyScreen> createState() => _OnlineLobbyScreenState();
}

class _OnlineLobbyScreenState extends ConsumerState<OnlineLobbyScreen> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  String _selectedGame = 'truth_dare';
  bool _isCreating = true; // Toggle between Create and Join forms
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialRoomId != null) {
      _codeController.text = widget.initialRoomId!;
      _isCreating = false; // Join mode if link shared
    }
    if (widget.initialGameType != null) {
      _selectedGame = widget.initialGameType!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  // Helper to copy link to clipboard
  void _copyLobbyLink(String roomCode) {
    // Determine the base URL. If on web, use current origin. Otherwise fallback.
    final String base = kIsWeb
        ? Uri.base.origin
        : 'https://partygames.vercel.app'; // Mock production URL
    
    final String lobbyLink = '$base/#/lobby?room=$roomCode&game=$_selectedGame';
    
    Clipboard.setData(ClipboardData(text: lobbyLink));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lobby link copied: $roomCode 🔗'),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lobbyState = ref.watch(onlineLobbyProvider);
    final notifier = ref.read(onlineLobbyProvider.notifier);
    final isConfigured = notifier.isConfigured;

    // Listen to changes in status. When it changes to 'playing', redirect to the active game!
    ref.listen(onlineLobbyProvider, (previous, next) {
      if (next.status == 'playing' && next.roomId != null) {
        // Route directly to the online game controller
        if (next.gameType == 'truth_dare') {
          context.go(AppRoutes.truthDareGame, extra: {'online': true});
        } else if (next.gameType == 'spy') {
          context.go(AppRoutes.spyGame, extra: {'playerCount': next.players.length, 'spyCount': 1, 'online': true});
        } else if (next.gameType == 'wyr') {
          context.go(AppRoutes.wyrGame, extra: {'playerCount': next.players.length, 'online': true});
        } else if (next.gameType == 'nhie') {
          context.go(AppRoutes.nhieGame, extra: {'playerCount': next.players.length, 'online': true});
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            GameTopBar(
              title: 'Online Multiplayer',
              onExit: () {
                notifier.leaveRoom();
                context.go(AppRoutes.home);
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: !isConfigured
                    ? _buildUnconfiguredWarning()
                    : lobbyState.roomId != null
                        ? _buildActiveLobby(lobbyState, notifier)
                        : _buildSetupForm(notifier),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // UI shown when Supabase URL and Anon Key are placeholders
  Widget _buildUnconfiguredWarning() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.accent.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text('🔌 Setup Required', style: TextStyle(fontSize: 48)),
          ),
          const SizedBox(height: 20),
          Text(
            'Enable Real-Time Rooms',
            style: AppTextStyles.headingMedium.copyWith(color: AppColors.accent),
          ),
          const SizedBox(height: 12),
          Text(
            'To play online with your friends via shared links, follow these 3 simple steps:',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          _buildStep(1, 'Create a free project at https://supabase.com'),
          _buildStep(2, 'Go to Project Settings -> API in Supabase console, and copy your API URL and Anon Key.'),
          _buildStep(3, 'Paste them in your project file:\nlib/core/constants/api_keys.dart'),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Once configured, rebuild the app and online lobbies will start working instantly!',
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  // Form to Create or Join a room
  Widget _buildSetupForm(OnlineLobbyNotifier notifier) {
    final lobbyState = ref.watch(onlineLobbyProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tab Selector
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isCreating = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: _isCreating ? AppColors.bgSurface : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _isCreating ? AppColors.primary.withOpacity(0.5) : Colors.transparent,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'Create Room',
                      style: AppTextStyles.headingMedium.copyWith(
                        color: _isCreating ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isCreating = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: !_isCreating ? AppColors.bgSurface : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: !_isCreating ? AppColors.primary.withOpacity(0.5) : Colors.transparent,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'Join Room',
                      style: AppTextStyles.headingMedium.copyWith(
                        color: !_isCreating ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        if (lobbyState.error != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.danger.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.danger.withOpacity(0.5)),
            ),
            child: Text(
              lobbyState.error!,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.danger),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Player Nickname Input
        Text('YOUR NICKNAME', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          style: AppTextStyles.bodyLarge,
          maxLength: 12,
          decoration: InputDecoration(
            hintText: 'Enter nickname...',
            counterText: '',
            filled: true,
            fillColor: AppColors.bgCard,
            hintStyle: TextStyle(color: AppColors.textMuted),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.bgSurface, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 20),

        if (_isCreating) ...[
          // Game Selector
          Text('SELECT GAME', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          _buildGameSelectionCard('truth_dare', AppStrings.truthDareName, AppStrings.truthDareEmoji, AppColors.greenGradient),
          const SizedBox(height: 10),
          _buildGameSelectionCard('spy', AppStrings.spyName, AppStrings.spyEmoji, AppColors.spyGradient),
          const SizedBox(height: 10),
          _buildGameSelectionCard('wyr', AppStrings.wyrName, AppStrings.wyrEmoji, AppColors.wyrGradient),
          const SizedBox(height: 10),
          _buildGameSelectionCard('nhie', AppStrings.nhieName, AppStrings.nhieEmoji, AppColors.nhieGradient),
        ] else ...[
          // Room Code Input
          Text('ROOM CODE', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _codeController,
            style: AppTextStyles.headingMedium.copyWith(letterSpacing: 4),
            maxLength: 4,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: 'ABCD',
              counterText: '',
              filled: true,
              fillColor: AppColors.bgCard,
              hintStyle: TextStyle(color: AppColors.textMuted, letterSpacing: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.bgSurface, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
        ],

        const SizedBox(height: 32),
        GradientButton(
          label: _isCreating ? 'Create Room' : 'Join Room',
          gradient: AppColors.brandGradient,
          isLoading: _isLoading,
          onTap: () async {
            if (_nameController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter a nickname')),
              );
              return;
            }

            setState(() => _isLoading = true);
            bool success = false;
            
            if (_isCreating) {
              success = await notifier.createRoom(
                _nameController.text.trim(),
                _selectedGame,
              );
            } else {
              if (_codeController.text.trim().length != 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Room code must be 4 characters')),
                );
                setState(() => _isLoading = false);
                return;
              }
              success = await notifier.joinRoom(
                _codeController.text.trim(),
                _nameController.text.trim(),
              );
            }
            
            if (mounted) setState(() => _isLoading = false);
          },
        ),
      ],
    );
  }

  Widget _buildGameSelectionCard(String type, String name, String emoji, LinearGradient gradient) {
    final isSelected = _selectedGame == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedGame = type),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? gradient.colors.first.withOpacity(0.12) : AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? gradient.colors.first : AppColors.bgSurface,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(width: 14),
            Text(
              name,
              style: AppTextStyles.headingMedium.copyWith(
                color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: gradient.colors.first, size: 20),
          ],
        ),
      ),
    );
  }

  // Active Lobby Screen (Connected to channel, waiting for players)
  Widget _buildActiveLobby(OnlineLobbyState state, OnlineLobbyNotifier notifier) {
    final gameTitle = state.gameType == 'truth_dare'
        ? AppStrings.truthDareName
        : state.gameType == 'spy'
            ? AppStrings.spyName
            : state.gameType == 'wyr'
                ? AppStrings.wyrName
                : AppStrings.nhieName;

    final gameGradient = state.gameType == 'truth_dare'
        ? AppColors.greenGradient
        : state.gameType == 'spy'
            ? AppColors.spyGradient
            : state.gameType == 'wyr'
                ? AppColors.wyrGradient
                : AppColors.nhieGradient;

    final gameEmoji = state.gameType == 'truth_dare'
        ? AppStrings.truthDareEmoji
        : state.gameType == 'spy'
            ? AppStrings.spyEmoji
            : state.gameType == 'wyr'
                ? AppStrings.wyrEmoji
                : AppStrings.nhieEmoji;

    return Column(
      children: [
        // Room Code Badge
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.bgSurface),
          ),
          child: Column(
            children: [
              Text(
                'LOBBY CODE',
                style: AppTextStyles.caption.copyWith(letterSpacing: 1.5, color: AppColors.textMuted),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.roomId!,
                    style: AppTextStyles.displayMedium.copyWith(
                      letterSpacing: 6,
                      fontSize: 42,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.share_rounded, color: AppColors.primaryLight),
                    onPressed: () => _copyLobbyLink(state.roomId!),
                  ),
                ],
              ),
              const Divider(color: AppColors.bgSurface, height: 24),
              Text(
                'Share this code or link with friends to play together!',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Game Selection (Host only) or Display
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.bgSurface),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: gameGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(gameEmoji, style: const TextStyle(fontSize: 22)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.isHost ? 'SELECTED GAME (TAP TO CHANGE)' : 'PLAYING GAME',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(gameTitle, style: AppTextStyles.headingMedium),
                  ],
                ),
              ),
              if (state.isHost)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.edit_rounded, color: AppColors.textSecondary),
                  onSelected: (val) => notifier.changeGameType(val),
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'truth_dare', child: Text(AppStrings.truthDareName)),
                    PopupMenuItem(value: 'spy', child: Text(AppStrings.spyName)),
                    PopupMenuItem(value: 'wyr', child: Text(AppStrings.wyrName)),
                    PopupMenuItem(value: 'nhie', child: Text(AppStrings.nhieName)),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Players List
        Row(
          children: [
            Text(
              'PLAYERS (${state.players.length})',
              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textSecondary),
            ),
            const Spacer(),
            if (!state.isHost)
              Row(
                children: [
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryLight),
                  ),
                  const SizedBox(width: 8),
                  Text('Waiting...', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                ],
              ),
          ],
        ),
        const SizedBox(height: 12),

        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.players.length,
          itemBuilder: (context, idx) {
            final player = state.players[idx];
            final isMe = player.id == state.myId;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? AppColors.primary.withOpacity(0.08) : AppColors.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isMe ? AppColors.primary.withOpacity(0.4) : AppColors.bgSurface,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: player.isHost ? AppColors.accent : AppColors.bgSurface,
                    child: Text(
                      player.name[0].toUpperCase(),
                      style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    player.name,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: isMe ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  if (isMe)
                    Text(' (You)', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)),
                  const Spacer(),
                  if (player.isHost)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.accent.withOpacity(0.4)),
                      ),
                      child: Text(
                        'HOST',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.accent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 32),

        // Action CTA
        if (state.isHost)
          GradientButton(
            label: 'Start Game',
            gradient: AppColors.brandGradient,
            // Allow starting with 1 player for solo testing, but prompt in production
            onTap: () {
              if (state.players.length < 2) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('At least 2 players are required to play online.')),
                );
              }
              notifier.startGame();
            },
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.bgSurface),
            ),
            child: Center(
              child: Text(
                'Waiting for the host to start...',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, fontStyle: FontStyle.italic),
              ),
            ),
          ),
      ],
    );
  }
}
