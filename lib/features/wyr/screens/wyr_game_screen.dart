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
import '../providers/wyr_provider.dart';

class WyrGameScreen extends ConsumerWidget {
  final int playerCount;
  final bool online;

  const WyrGameScreen({
    super.key,
    required this.playerCount,
    this.online = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (online) {
      return _buildOnlineGame(context, ref);
    } else {
      return _buildLocalGame(context, ref);
    }
  }

  // --- LOCAL OFFLINE MODE ---
  Widget _buildLocalGame(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wyrProvider);

    if (state.loading) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.wyrColor),
        ),
      );
    }

    final question = state.current;
    if (question == null) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(child: Text('No questions loaded.', style: AppTextStyles.bodyLarge)),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            GameTopBar(title: 'Would You Rather'),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Would you rather…',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.wyrColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: Column(
                    key: ValueKey(state.currentIndex),
                    children: [
                      Expanded(
                        child: _OptionCard(
                          text: question.optionA,
                          label: 'A',
                          gradient: AppColors.wyrGradient,
                          onTap: () => ref.read(wyrProvider.notifier).next(),
                        ),
                      ),
                      _buildOrDivider(),
                      Expanded(
                        child: _OptionCard(
                          text: question.optionB,
                          label: 'B',
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9B72FF), Color(0xFF6C3AFF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          onTap: () => ref.read(wyrProvider.notifier).next(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: GestureDetector(
                onTap: () => ref.read(wyrProvider.notifier).next(),
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.bgSurface),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Skip  ',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- ONLINE MULTIPLAYER MODE ---
  Widget _buildOnlineGame(BuildContext context, WidgetRef ref) {
    final lobby = ref.watch(onlineLobbyProvider);
    final localState = ref.watch(wyrProvider);
    final notifier = ref.read(onlineLobbyProvider.notifier);

    if (lobby.roomId == null || localState.loading) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.wyrColor),
        ),
      );
    }

    final questionIndex = lobby.gameState['questionIndex'] as int? ?? 0;
    final question = localState.questions.isNotEmpty
        ? localState.questions[questionIndex % localState.questions.length]
        : null;

    if (question == null) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(child: Text('No questions loaded.', style: AppTextStyles.bodyLarge)),
      );
    }

    final votesA = List<String>.from(lobby.gameState['votesA'] ?? []);
    final votesB = List<String>.from(lobby.gameState['votesB'] ?? []);
    final myId = lobby.myId;

    final votedA = votesA.contains(myId);
    final votedB = votesB.contains(myId);
    final hasVoted = votedA || votedB;

    final totalVotes = votesA.length + votesB.length;
    final double percentA = totalVotes == 0 ? 0.0 : (votesA.length / totalVotes) * 100;
    final double percentB = totalVotes == 0 ? 0.0 : (votesB.length / totalVotes) * 100;
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      endDrawer: const ChatDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            GameTopBar(
              title: 'Would You Rather (Online)',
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

            // Top Status Bar: list online player counts
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.bgSurface),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Votes: $totalVotes / ${lobby.players.length}',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ),
                    Text(
                      'Room: ${lobby.roomId}',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.wyrColor, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: Column(
                    key: ValueKey(questionIndex),
                    children: [
                      Expanded(
                        child: _OptionCard(
                          text: question.optionA,
                          label: 'A',
                          gradient: AppColors.wyrGradient,
                          percentage: hasVoted ? percentA : null,
                          isVotedByMe: votedA,
                          onTap: () {
                            if (!hasVoted) {
                              notifier.sendGameAction('vote', {'vote': 'A'});
                            }
                          },
                        ),
                      ),
                      _buildOrDivider(),
                      Expanded(
                        child: _OptionCard(
                          text: question.optionB,
                          label: 'B',
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9B72FF), Color(0xFF6C3AFF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          percentage: hasVoted ? percentB : null,
                          isVotedByMe: votedB,
                          onTap: () {
                            if (!hasVoted) {
                              notifier.sendGameAction('vote', {'vote': 'B'});
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Advanced footer controls
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: lobby.isHost
                  ? GradientButton(
                      label: 'Next Question',
                      gradient: AppColors.wyrGradient,
                      onTap: () => notifier.sendGameAction('next', {}),
                    )
                  : Container(
                      height: 52,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.bgSurface),
                      ),
                      child: Center(
                        child: Text(
                          hasVoted
                              ? 'Waiting for host to proceed...'
                              : 'Select your choice to vote!',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textMuted,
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

  Widget _buildOrDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: AppColors.bgSurface)),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.bgSurface),
            ),
            child: Text(
              'OR',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Divider(color: AppColors.bgSurface)),
        ],
      ),
    );
  }
}

class _OptionCard extends StatefulWidget {
  final String text;
  final String label;
  final LinearGradient gradient;
  final double? percentage;
  final bool isVotedByMe;
  final VoidCallback onTap;

  const _OptionCard({
    required this.text,
    required this.label,
    required this.gradient,
    this.percentage,
    this.isVotedByMe = false,
    required this.onTap,
  });

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.97,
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
    final g = widget.gradient;
    final showPercentage = widget.percentage != null;

    return GestureDetector(
      onTapDown: (_) => showPercentage ? null : _controller.reverse(),
      onTapUp: (_) {
        if (!showPercentage) {
          _controller.forward();
          widget.onTap();
        }
      },
      onTapCancel: () => showPercentage ? null : _controller.forward(),
      child: ScaleTransition(
        scale: _controller,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  g.colors.first.withOpacity(widget.isVotedByMe ? 0.28 : 0.18),
                  g.colors.last.withOpacity(widget.isVotedByMe ? 0.20 : 0.12),
                ],
                begin: g.begin,
                end: g.end,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: widget.isVotedByMe 
                    ? g.colors.first 
                    : g.colors.first.withOpacity(showPercentage ? 0.2 : 0.45),
                width: widget.isVotedByMe ? 2.5 : 1.5,
              ),
            ),
            child: Stack(
              children: [
                // Vote Percentage Progress Background
                if (showPercentage)
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    widthFactor: widget.percentage! / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: g.colors.first.withOpacity(0.08),
                      ),
                    ),
                  ),

                // Label badge
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: g,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        widget.label,
                        style: AppTextStyles.labelLarge.copyWith(fontSize: 14),
                      ),
                    ),
                  ),
                ),

                // Percentage Indicator
                if (showPercentage)
                  Positioned(
                    top: 14,
                    right: 14,
                    child: Text(
                      '${widget.percentage!.toStringAsFixed(0)}%',
                      style: AppTextStyles.headingMedium.copyWith(
                        color: g.colors.first,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                // Tap hint
                if (!showPercentage)
                  Positioned(
                    bottom: 12,
                    right: 14,
                    child: Text(
                      'Tap to vote',
                      style: AppTextStyles.caption.copyWith(
                        color: g.colors.first.withOpacity(0.7),
                      ),
                    ),
                  ),

                // Question text
                Center(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 52, 20, 36),
                    child: Text(
                      widget.text,
                      style: AppTextStyles.questionText,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
