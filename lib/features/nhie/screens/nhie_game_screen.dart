import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/game_top_bar.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../providers/nhie_provider.dart';

class NhieGameScreen extends ConsumerWidget {
  final int playerCount;
  const NhieGameScreen({super.key, required this.playerCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

            // Prompt card with slide animation
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) => SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(1.0, 0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    )),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: _PromptCard(
                    key: ValueKey(state.currentIndex),
                    prompt: prompt,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Action buttons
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
}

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
