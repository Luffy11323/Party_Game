import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/game_top_bar.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/chat_drawer.dart';
import '../../../core/constants/app_strings.dart';
import '../../home/providers/online_lobby_provider.dart';
import '../providers/nhie_provider.dart';

class NhieGameScreen extends ConsumerWidget {
  final int playerCount;
  final bool online;

  const NhieGameScreen({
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
    final state = ref.watch(nhieProvider);

    if (state.loading) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.nhieColor),
        ),
      );
    }

    final prompt = state.current ?? 'No prompts loaded.';
    final progress = state.prompts.isEmpty
        ? 0.0
        : (state.currentIndex % state.prompts.length) / state.prompts.length;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            GameTopBar(title: 'Never Have I Ever'),
            const SizedBox(height: 16),

            // Progress bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: AppColors.bgSurface,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.nhieColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: _PromptCard(
                    key: ValueKey(state.currentIndex),
                    prompt: prompt,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _VoteButton(
                      label: "I haven't 😇",
                      sublabel: 'Safe!',
                      color: AppColors.spyColor,
                      onTap: () => ref.read(nhieProvider.notifier).next(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _VoteButton(
                      label: 'I have 😈',
                      sublabel: 'Take a sip',
                      color: AppColors.nhieColor,
                      onTap: () => ref.read(nhieProvider.notifier).next(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: GestureDetector(
                onTap: () => ref.read(nhieProvider.notifier).next(),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.bgSurface),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Skip  ',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.textMuted,
                        size: 16,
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
    final localState = ref.watch(nhieProvider);
    final notifier = ref.read(onlineLobbyProvider.notifier);

    if (lobby.roomId == null || localState.loading) {
      return const Scaffold(
        backgroundColor: AppColors.bgDark,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.nhieColor),
        ),
      );
    }

    final promptIndex = lobby.gameState['promptIndex'] as int? ?? 0;
    final prompt = localState.prompts.isNotEmpty
        ? localState.prompts[promptIndex % localState.prompts.length]
        : 'Loading...';

    final havesIds = List<String>.from(lobby.gameState['haves'] ?? []);
    final haventsIds = List<String>.from(lobby.gameState['havents'] ?? []);
    final myId = lobby.myId;

    final hasVoted = havesIds.contains(myId) || haventsIds.contains(myId);

    // Get lists of players
    final havesNames = lobby.players
        .where((p) => havesIds.contains(p.id))
        .map((p) => p.name)
        .toList();
    final haventsNames = lobby.players
        .where((p) => haventsIds.contains(p.id))
        .map((p) => p.name)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      endDrawer: const ChatDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            GameTopBar(
              title: 'Never Have I Ever (Online)',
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

            // Prompt Card (shorter height to fit scoreboard)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 140,
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0x28FF5C8D), Color(0x209B72FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.nhieColor.withOpacity(0.35),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Never have I ever…',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.nhieColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      prompt,
                      style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Live Scoreboard
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Column 1: I Havent (Safe)
                    Expanded(
                      child: _buildVoteGroupCard(
                        title: '😇 SAFE',
                        names: haventsNames,
                        color: AppColors.spyColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Column 2: I Have (Drinker)
                    Expanded(
                      child: _buildVoteGroupCard(
                        title: '😈 DRINK!',
                        names: havesNames,
                        color: AppColors.nhieColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Vote Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _VoteButton(
                      label: "I haven't 😇",
                      sublabel: 'Safe!',
                      color: AppColors.spyColor,
                      onTap: () {
                        notifier.sendGameAction('vote', {'vote': 'havent'});
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _VoteButton(
                      label: 'I have 😈',
                      sublabel: 'Take a sip',
                      color: AppColors.nhieColor,
                      onTap: () {
                        notifier.sendGameAction('vote', {'vote': 'have'});
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Footer Advancement
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: lobby.isHost
                  ? GradientButton(
                      label: 'Next Prompt',
                      gradient: AppColors.nhieGradient,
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
                              : 'Select your vote above!',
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

  Widget _buildVoteGroupCard({
    required String title,
    required List<String> names,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.bgSurface),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              border: Border(bottom: BorderSide(color: color.withOpacity(0.4))),
            ),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            child: names.isEmpty
                ? Center(
                    child: Text(
                      'No votes',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: names.length,
                    itemBuilder: (context, idx) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(Icons.person_outline_rounded, size: 14, color: color.withOpacity(0.6)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                names[idx],
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// REUSABLE SUB-WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _PromptCard extends StatelessWidget {
  final String prompt;
  const _PromptCard({super.key, required this.prompt});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0x28FF5C8D), Color(0x209B72FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.nhieColor.withOpacity(0.35),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🍹', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 24),
          Text(
            'Never have I ever…',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.nhieColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              prompt,
              style: AppTextStyles.questionText,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _VoteButton extends StatefulWidget {
  final String label;
  final String sublabel;
  final Color color;
  final VoidCallback onTap;

  const _VoteButton({
    required this.label,
    required this.sublabel,
    required this.color,
    required this.onTap,
  });

  @override
  State<_VoteButton> createState() => _VoteButtonState();
}

class _VoteButtonState extends State<_VoteButton>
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
          height: 68,
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.color.withOpacity(0.4),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.label, style: AppTextStyles.labelLarge),
              const SizedBox(height: 2),
              Text(
                widget.sublabel,
                style: AppTextStyles.caption.copyWith(
                  color: widget.color.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
