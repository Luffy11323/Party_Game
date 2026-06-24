import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/game_top_bar.dart';
import '../providers/wyr_provider.dart';

class WyrGameScreen extends ConsumerWidget {
  final int playerCount;
  const WyrGameScreen({super.key, required this.playerCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

            // Option cards
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.05, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey(state.currentIndex),
                    children: [
                      // Option A
                      Expanded(
                        child: _OptionCard(
                          text: question.optionA,
                          label: 'A',
                          gradient: AppColors.wyrGradient,
                          onTap: () => ref.read(wyrProvider.notifier).next(),
                        ),
                      ),

                      // OR divider
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Divider(color: AppColors.bgSurface),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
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
                            Expanded(
                              child: Divider(color: AppColors.bgSurface),
                            ),
                          ],
                        ),
                      ),

                      // Option B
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

            // Next button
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
}

class _OptionCard extends StatefulWidget {
  final String text;
  final String label;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _OptionCard({
    required this.text,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard>
    with SingleTickerProviderStateMixin {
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
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                g.colors.first.withOpacity(0.18),
                g.colors.last.withOpacity(0.12),
              ],
              begin: g.begin,
              end: g.end,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: g.colors.first.withOpacity(0.45),
              width: 1.5,
            ),
          ),
          child: Stack(
            children: [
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
              // Tap hint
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
    );
  }
}
