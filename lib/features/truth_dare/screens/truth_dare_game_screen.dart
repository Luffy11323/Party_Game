import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/game_top_bar.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/chat_drawer.dart';
import '../../home/providers/online_lobby_provider.dart';
import '../providers/truth_dare_provider.dart';

class TruthDareGameScreen extends ConsumerWidget {
  final bool online;

  const TruthDareGameScreen({super.key, this.online = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (online) {
      return const _OnlineTruthDareGame();
    } else {
      return const _LocalTruthDareGame();
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LOCAL OFFLINE GAMEPLAY
// ─────────────────────────────────────────────────────────────────────────────

class _LocalTruthDareGame extends ConsumerStatefulWidget {
  const _LocalTruthDareGame();

  @override
  ConsumerState<_LocalTruthDareGame> createState() => _LocalTruthDareGameState();
}

class _LocalTruthDareGameState extends ConsumerState<_LocalTruthDareGame>
    with TickerProviderStateMixin {
  late AnimationController _spinController;
  late Animation<double> _spinAnimation;
  double _currentRotation = 0.0;
  int _targetedIndex = 0;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _spinAnimation = CurvedAnimation(
      parent: _spinController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  void _triggerSpin(int playerCount) {
    final rand = Random();
    final nextTargetIndex = rand.nextInt(playerCount);
    
    // Each slice is 2 * pi / playerCount. 
    // We want the bottle pointing at the target. The bottle points UP (at index 0).
    // Angle to rotate: index * (2 * pi / playerCount)
    final double slice = 2 * pi / playerCount;
    final double targetAngle = nextTargetIndex * slice;
    
    // Add 4-5 full rotations
    final double targetRotation = _currentRotation + 8 * pi + targetAngle - (_currentRotation % (2 * pi));

    setState(() {
      _targetedIndex = nextTargetIndex;
    });

    _spinAnimation = Tween<double>(
      begin: _currentRotation,
      end: targetRotation,
    ).animate(CurvedAnimation(
      parent: _spinController,
      curve: Curves.easeOutCubic,
    ));

    _spinController.forward(from: 0.0).then((_) {
      _currentRotation = targetRotation;
      ref.read(truthDareProvider.notifier).stopSpinning(_targetedIndex);
    });

    ref.read(truthDareProvider.notifier).startSpinning();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(truthDareProvider);
    final notifier = ref.read(truthDareProvider.notifier);

    if (state.loading) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.success),
        ),
      );
    }

    final hasChosen = state.currentChoice != 'none';

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            GameTopBar(
              title: 'Truth or Dare',
              onExit: () => context.go(AppRoutes.home),
            ),
            const SizedBox(height: 12),

            // Top Status Bar: active player
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.bgSurface),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.success, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      "${state.activePlayer}'s Turn",
                      style: AppTextStyles.headingMedium.copyWith(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Main Gameplay Area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: state.isSpinning || (!hasChosen && state.selectedPrompt == null)
                    ? _buildBottleSpinnerArea(state)
                    : _buildCardPromptArea(state, notifier),
              ),
            ),
            const SizedBox(height: 20),

            // Footer controls
            if (hasChosen)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: _ActionResponseButton(
                        label: 'Completed! 🎉',
                        color: AppColors.success,
                        onTap: () => notifier.nextTurn(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionResponseButton(
                        label: 'Failed/Skip ❌',
                        color: AppColors.danger,
                        onTap: () => notifier.nextTurn(),
                      ),
                    ),
                  ],
                ),
              )
            else if (!state.isSpinning)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: GradientButton(
                  label: 'Spin Bottle 🍾',
                  gradient: AppColors.greenGradient,
                  onTap: () => _triggerSpin(state.players.length),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottleSpinnerArea(TruthDareState state) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = min(constraints.maxWidth, constraints.maxHeight) * 0.95;
              return Center(
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Players arranged in a circle
                      ...List.generate(state.players.length, (index) {
                        final double slice = 2 * pi / state.players.length;
                        final double angle = index * slice - (pi / 2); // Start from top
                        final double radius = size * 0.38;
                        final double x = cos(angle) * radius;
                        final double y = sin(angle) * radius;

                        final isTarget = index == state.currentPlayerIndex;

                        return Transform.translate(
                          offset: Offset(x, y),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isTarget ? AppColors.success.withOpacity(0.15) : AppColors.bgCard,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isTarget ? AppColors.success : AppColors.bgSurface,
                                width: isTarget ? 1.5 : 1.0,
                              ),
                              boxShadow: isTarget
                                  ? [
                                      BoxShadow(
                                        color: AppColors.success.withOpacity(0.2),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Text(
                              state.players[index],
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: isTarget ? FontWeight.bold : FontWeight.normal,
                                color: isTarget ? AppColors.success : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }),

                      // Center Spinning Bottle Image/Widget
                      AnimatedBuilder(
                        animation: _spinAnimation,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _spinAnimation.value,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.bgSurface,
                                border: Border.all(color: AppColors.success.withOpacity(0.5), width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.success.withOpacity(0.15),
                                    blurRadius: 14,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.navigation_rounded,
                                color: AppColors.success,
                                size: 44,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (!state.isSpinning) ...[
          const SizedBox(height: 12),
          Text(
            'Spin the bottle to pick the player, or pick directly below!',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ActionChoiceButton(
                label: 'TRUTH 😇',
                color: AppColors.success,
                onTap: () => notifier.chooseTruth(),
              ),
              const SizedBox(width: 16),
              _ActionChoiceButton(
                label: 'DARE 😈',
                color: AppColors.accent,
                onTap: () => notifier.chooseDare(),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCardPromptArea(TruthDareState state, TruthDareNotifier notifier) {
    final isTruth = state.currentChoice == 'truth';
    final accentColor = isTruth ? AppColors.success : AppColors.accent;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isTruth
              ? [AppColors.success.withOpacity(0.15), AppColors.success.withOpacity(0.04)]
              : [AppColors.accent.withOpacity(0.15), AppColors.accent.withOpacity(0.04)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: accentColor.withOpacity(0.35),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isTruth ? '😇' : '😈',
            style: const TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 24),
          Text(
            isTruth ? 'TRUTH' : 'DARE',
            style: AppTextStyles.headingMedium.copyWith(
              color: accentColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              state.selectedPrompt ?? '',
              style: AppTextStyles.questionText,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ONLINE MULTIPLAYER GAMEPLAY
// ─────────────────────────────────────────────────────────────────────────────

class _OnlineTruthDareGame extends ConsumerStatefulWidget {
  const _OnlineTruthDareGame();

  @override
  ConsumerState<_OnlineTruthDareGame> createState() => _OnlineTruthDareGameState();
}

class _OnlineTruthDareGameState extends ConsumerState<_OnlineTruthDareGame>
    with TickerProviderStateMixin {
  late AnimationController _spinController;
  late Animation<double> _spinAnimation;
  double _currentRotation = 0.0;
  int _targetedIndex = 0;
  bool _isSpinningLocally = false;
  final _answerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _spinAnimation = CurvedAnimation(
      parent: _spinController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  void _triggerOnlineSpin(List<OnlinePlayer> players) {
    final rand = Random();
    final nextTargetIndex = rand.nextInt(players.length);
    final targetId = players[nextTargetIndex].id;

    // Trigger local spin
    _playSpinAnimation(nextTargetIndex, players.length, () {
      // Once local spin is done, Host notifies all clients of selection
      ref.read(onlineLobbyProvider.notifier).sendGameAction('spin_complete', {
        'selectedPlayerId': targetId,
      });
    });
  }

  void _playSpinAnimation(int targetIndex, int totalPlayers, VoidCallback onDone) {
    final double slice = 2 * pi / totalPlayers;
    final double targetAngle = targetIndex * slice;
    final double targetRotation = _currentRotation + 8 * pi + targetAngle - (_currentRotation % (2 * pi));

    setState(() {
      _targetedIndex = targetIndex;
      _isSpinningLocally = true;
    });

    _spinAnimation = Tween<double>(
      begin: _currentRotation,
      end: targetRotation,
    ).animate(CurvedAnimation(
      parent: _spinController,
      curve: Curves.easeOutCubic,
    ));

    _spinController.forward(from: 0.0).then((_) {
      _currentRotation = targetRotation;
      if (mounted) {
        setState(() {
          _isSpinningLocally = false;
        });
      }
      onDone();
    });
  }

  @override
  Widget build(BuildContext context) {
    final lobby = ref.watch(onlineLobbyProvider);
    final notifier = ref.read(onlineLobbyProvider.notifier);

    // If lobby is empty or left, safety return
    if (lobby.roomId == null) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.success),
        ),
      );
    }

    final players = lobby.players;
    final myId = lobby.myId;
    final isHost = lobby.isHost;

    // Game states
    final gameState = lobby.gameState;
    final activePlayerId = gameState['activePlayerId'] as String?;
    final gameStatus = gameState['status'] as String? ?? 'spinning'; // spinning, choosing, answering
    final choice = gameState['choice'] as String? ?? 'none';
    final prompt = gameState['prompt'] as String? ?? '';

    // Active player object
    final activePlayer = players.firstWhere(
      (p) => p.id == activePlayerId,
      orElse: () => const OnlinePlayer(id: '', name: 'Player', isHost: false),
    );
    final isMyTurn = activePlayerId == myId;

    // Watch for spin events broadcast by host if I am a client
    ref.listen(onlineLobbyProvider, (previous, next) {
      final prevStatus = previous?.gameState['status'] as String?;
      final nextStatus = next.gameState['status'] as String?;
      
      // If Host triggered transition to 'choosing' from 'spinning', play local client spin
      if (prevStatus == 'spinning' && nextStatus == 'choosing' && !isHost && !_isSpinningLocally) {
        final targetIndex = players.indexWhere((p) => p.id == next.gameState['activePlayerId']);
        if (targetIndex != -1) {
          _playSpinAnimation(targetIndex, players.length, () {});
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      endDrawer: const ChatDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            GameTopBar(
              title: 'Truth or Dare (Online)',
              onExit: () {
                notifier.leaveRoom();
                context.go(AppRoutes.home);
              },
              actions: [
                Builder(
                  builder: (context) => GestureDetector(
                    onTap: () => Scaffold.of(context).openEndDrawer(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.bgSurface),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.forum_rounded, color: AppColors.success, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Chat',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Status bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.bgSurface),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_rounded, color: AppColors.success, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      isMyTurn ? "Your Turn!" : "${activePlayer.name}'s Turn",
                      style: AppTextStyles.headingMedium.copyWith(
                        color: isMyTurn ? AppColors.success : AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Main Viewport
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: (gameStatus == 'spinning' || _isSpinningLocally)
                    ? _buildOnlineBottleSpinnerArea(lobby, isMyTurn, isHost)
                    : _buildOnlineCardPromptArea(
                        choice,
                        prompt,
                        activePlayer.name,
                        isMyTurn,
                        gameState['answerText'] as String? ?? '',
                        notifier,
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // Footer controls
            if (gameStatus == 'answering' && isMyTurn)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: _ActionResponseButton(
                        label: 'Done! 🎉',
                        color: AppColors.success,
                        onTap: () => notifier.sendGameAction('complete', {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionResponseButton(
                        label: 'Failed ❌',
                        color: AppColors.danger,
                        onTap: () => notifier.sendGameAction('complete', {}),
                      ),
                    ),
                  ],
                ),
              )
            else if (gameStatus == 'spinning' && isHost && !_isSpinningLocally)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: GradientButton(
                  label: 'Spin Bottle 🍾',
                  gradient: AppColors.greenGradient,
                  onTap: () => _triggerOnlineSpin(players),
                ),
              )
            else if (gameStatus == 'choosing' && isMyTurn)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ActionChoiceButton(
                      label: 'TRUTH 😇',
                      color: AppColors.success,
                      onTap: () => _chooseOnlineTruth(ref),
                    ),
                    const SizedBox(width: 16),
                    _ActionChoiceButton(
                      label: 'DARE 😈',
                      color: AppColors.accent,
                      onTap: () => _chooseOnlineDare(ref),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.bgSurface),
                  ),
                  child: Center(
                    child: Text(
                      gameStatus == 'choosing'
                          ? 'Waiting for ${activePlayer.name} to choose...'
                          : 'Watching ${activePlayer.name} answer...',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _chooseOnlineTruth(WidgetRef ref) async {
    final truths = await ref.read(truthDareProvider.notifier).state.truths;
    // Fallback if local provider state is not loaded yet (since it's autodispose, we just load it)
    final list = truths.isNotEmpty 
        ? truths 
        : await ref.read(truthDareProvider.notifier)._load().then((_) => ref.read(truthDareProvider).truths);

    final selected = list[Random().nextInt(list.length)];
    ref.read(onlineLobbyProvider.notifier).sendGameAction('choose', {
      'choice': 'truth',
      'prompt': selected,
    });
  }

  void _chooseOnlineDare(WidgetRef ref) async {
    final dares = await ref.read(truthDareProvider.notifier).state.dares;
    final list = dares.isNotEmpty 
        ? dares 
        : await ref.read(truthDareProvider.notifier)._load().then((_) => ref.read(truthDareProvider).dares);

    final selected = list[Random().nextInt(list.length)];
    ref.read(onlineLobbyProvider.notifier).sendGameAction('choose', {
      'choice': 'dare',
      'prompt': selected,
    });
  }

  Widget _buildOnlineBottleSpinnerArea(OnlineLobbyState state, bool isMyTurn, bool isHost) {
    final activeIndex = state.players.indexWhere((p) => p.id == state.gameState['activePlayerId']);
    final activeIdx = activeIndex == -1 ? 0 : activeIndex;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = min(constraints.maxWidth, constraints.maxHeight) * 0.95;
              return Center(
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Players arranged in a circle
                      ...List.generate(state.players.length, (index) {
                        final double slice = 2 * pi / state.players.length;
                        final double angle = index * slice - (pi / 2); // Start from top
                        final double radius = size * 0.38;
                        final double x = cos(angle) * radius;
                        final double y = sin(angle) * radius;

                        final isTarget = index == activeIdx;
                        final player = state.players[index];

                        return Transform.translate(
                          offset: Offset(x, y),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isTarget ? AppColors.success.withOpacity(0.15) : AppColors.bgCard,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isTarget ? AppColors.success : AppColors.bgSurface,
                                width: isTarget ? 1.5 : 1.0,
                              ),
                              boxShadow: isTarget
                                  ? [
                                      BoxShadow(
                                        color: AppColors.success.withOpacity(0.2),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Text(
                              player.name,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: isTarget ? FontWeight.bold : FontWeight.normal,
                                color: isTarget ? AppColors.success : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }),

                      // Center Spinning Bottle Image/Widget
                      AnimatedBuilder(
                        animation: _spinAnimation,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _spinAnimation.value,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.bgSurface,
                                border: Border.all(color: AppColors.success.withOpacity(0.5), width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.success.withOpacity(0.15),
                                    blurRadius: 14,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.navigation_rounded,
                                color: AppColors.success,
                                size: 44,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(
          isHost
              ? 'Click the spin button to pick a random player!'
              : 'Waiting for Host to spin the bottle...',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildOnlineCardPromptArea(
    String choice,
    String prompt,
    String activePlayerName,
    bool isMyTurn,
    String answerText,
    OnlineLobbyNotifier notifier,
  ) {
    final isTruth = choice == 'truth';
    final accentColor = isTruth ? AppColors.success : AppColors.accent;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isTruth
              ? [AppColors.success.withOpacity(0.15), AppColors.success.withOpacity(0.04)]
              : [AppColors.accent.withOpacity(0.15), AppColors.accent.withOpacity(0.04)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: accentColor.withOpacity(0.35),
          width: 1.5,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isTruth ? '😇' : '😈',
              style: const TextStyle(fontSize: 64),
            ),
            const SizedBox(height: 16),
            Text(
              isTruth ? 'TRUTH' : 'DARE',
              style: AppTextStyles.headingMedium.copyWith(
                color: accentColor,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                prompt.isNotEmpty ? prompt : 'Choosing...',
                style: AppTextStyles.questionText,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            const Divider(color: AppColors.bgSurface, height: 1),
            const SizedBox(height: 20),

            // Written answer layout
            if (answerText.isNotEmpty) ...[
              Text(
                'RESPONSE:',
                style: AppTextStyles.caption.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.bgSurface),
                ),
                child: Text(
                  answerText,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ] else ...[
              if (isMyTurn) ...[
                Text(
                  'WRITE YOUR RESPONSE:',
                  style: AppTextStyles.caption.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _answerController,
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
                  maxLength: 80,
                  decoration: InputDecoration(
                    hintText: 'Type your answer/action result...',
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.bgDark,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    final text = _answerController.text.trim();
                    if (text.isNotEmpty) {
                      notifier.sendGameAction('answer', {'answerText': text});
                      _answerController.clear();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Submit Response',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textMuted),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Waiting for $activePlayerName to type response...',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ]
            ]
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// REUSABLE HELPER WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _ActionChoiceButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionChoiceButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.4), width: 1.5),
        ),
        child: Text(
          label,
          style: AppTextStyles.headingMedium.copyWith(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _ActionResponseButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionResponseButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionResponseButton> createState() => _ActionResponseButtonState();
}

class _ActionResponseButtonState extends State<_ActionResponseButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.reverse(),
      onTapUp: (_) {
        _controller.forward();
        widget.onTap();
      },
      onTapCancel: () => _controller.forward(),
      child: ScaleTransition(
        scale: _controller,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.14),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.color.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              widget.label,
              style: AppTextStyles.labelLarge.copyWith(color: widget.color, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
