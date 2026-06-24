import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/game_top_bar.dart';
import '../providers/spy_provider.dart';

class SpyGameScreen extends ConsumerStatefulWidget {
  final int playerCount;
  final int spyCount;

  const SpyGameScreen({
    super.key,
    required this.playerCount,
    required this.spyCount,
  });

  @override
  ConsumerState<SpyGameScreen> createState() => _SpyGameScreenState();
}

class _SpyGameScreenState extends ConsumerState<SpyGameScreen>
    with SingleTickerProviderStateMixin {
  bool _cardVisible = false;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _reveal() {
    setState(() => _cardVisible = true);
    _flipController.forward();
  }

  void _nextPlayer() {
    _flipController.reset();
    setState(() => _cardVisible = false);
    ref.read(spyGameProvider.notifier).nextPlayer();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(spyGameProvider);

    if (state.allRevealed) {
      return _AllReadyScreen(
        spyCount: widget.spyCount,
        onPlayAgain: () {
          ref.read(spyGameProvider.notifier).startGame(
                playerCount: widget.playerCount,
                spyCount: widget.spyCount,
              );
          _flipController.reset();
          setState(() => _cardVisible = false);
        },
      );
    }

    final playerNum = state.currentRevealIndex + 1;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            GameTopBar(
              title: 'Spy',
              onExit: () {
                ref.read(spyGameProvider.notifier).resetGame();
                context.go('/home');
              },
            ),
            const SizedBox(height: 20),

            // Progress dots
            _ProgressDots(
              total: widget.playerCount,
              current: state.currentRevealIndex,
            ),
            const SizedBox(height: 28),

            // Player label
            Text('Player $playerNum', style: AppTextStyles.headingLarge),
            const SizedBox(height: 6),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                _cardVisible
                    ? 'Memorise your role, then cover the screen.'
                    : 'Pass the phone to Player $playerNum.',
                key: ValueKey(_cardVisible),
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),

            // Flip card
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: _cardVisible ? null : _reveal,
                  child: AnimatedBuilder(
                    animation: _flipAnimation,
                    builder: (context, child) {
                      final angle = _flipAnimation.value * 3.14159;
                      final isFront = _flipAnimation.value < 0.5;
                      return Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(angle),
                        alignment: Alignment.center,
                        child: isFront
                            ? _HiddenCard()
                            : Transform(
                                transform: Matrix4.identity()..rotateY(3.14159),
                                alignment: Alignment.center,
                                child: _RoleCard(
                                  isSpy: state.isSpy,
                                  location: state.currentLocation,
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: _cardVisible
                  ? GradientButton(
                      label: playerNum < widget.playerCount
                          ? 'Next Player →'
                          : 'Everyone is ready ✓',
                      gradient: AppColors.spyGradient,
                      onTap: _nextPlayer,
                    )
                  : GradientButton(
                      label: 'Tap card to reveal role',
                      gradient: AppColors.spyGradient,
                      onTap: _reveal,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HiddenCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1840), Color(0xFF0E0B1E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.spyColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.spyColor.withOpacity(0.3),
              ),
            ),
            child: const Center(
              child: Text('🔒', style: TextStyle(fontSize: 40)),
            ),
          ),
          const SizedBox(height: 20),
          Text('Your role is hidden', style: AppTextStyles.headingMedium),
          const SizedBox(height: 8),
          Text(
            'Tap to peek — keep it secret!',
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final bool isSpy;
  final String location;

  const _RoleCard({required this.isSpy, required this.location});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isSpy
              ? [const Color(0xFF3A1060), const Color(0xFF6C3AFF)]
              : [const Color(0xFF003D35), const Color(0xFF00D2A8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSpy
              ? AppColors.primary.withOpacity(0.5)
              : AppColors.spyColor.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(isSpy ? '🕵️' : '📍', style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 20),
          Text(
            isSpy ? 'YOU ARE THE SPY' : 'NOT THE SPY',
            style: AppTextStyles.caption.copyWith(
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
              color: isSpy ? AppColors.primaryLight : AppColors.spyColor,
            ),
          ),
          const SizedBox(height: 12),
          if (isSpy) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Figure out the location\nbefore they catch you!',
                style: AppTextStyles.headingMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ] else ...[
            Text('Location', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                location,
                style: AppTextStyles.questionText.copyWith(fontSize: 28),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AllReadyScreen extends StatelessWidget {
  final int spyCount;
  final VoidCallback onPlayAgain;

  const _AllReadyScreen({required this.spyCount, required this.onPlayAgain});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎭', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 24),
              Text(
                'Everyone has their role',
                style: AppTextStyles.displayMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'There ${spyCount == 1 ? 'is' : 'are'} $spyCount spy${spyCount > 1 ? 's' : ''} among you.\nDiscuss, ask questions, and vote.',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              GradientButton(
                label: 'Play Again',
                gradient: AppColors.spyGradient,
                onTap: onPlayAgain,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/home'),
                child: const Text(
                  'Back to Home',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  final int total;
  final int current;

  const _ProgressDots({required this.total, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final isDone = i < current;
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isDone
                ? AppColors.spyColor.withOpacity(0.5)
                : isActive
                    ? AppColors.spyColor
                    : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
