import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import 'gradient_button.dart';

/// Shared shell for every game's setup screen.
/// Handles the header (icon + name + description), a scrollable
/// settings section, and a sticky "Start Game" button at the bottom.
///
/// ADD NEW GAME: just use this widget — no changes needed here.
class GameSetupShell extends StatelessWidget {
  final String gameName;
  final String gameDescription;
  final String emoji;
  final LinearGradient gradient;
  final List<Widget> settings;
  final String buttonLabel;
  final VoidCallback onStart;
  final bool isLoading;

  const GameSetupShell({
    super.key,
    required this.gameName,
    required this.gameDescription,
    required this.emoji,
    required this.gradient,
    required this.settings,
    required this.onStart,
    this.buttonLabel = 'Start Game',
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            // ── App bar ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 18, color: AppColors.textSecondary),
                    onPressed: () => context.pop(),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            // ── Scrollable content ───────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon badge
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: gradient.colors.first.withOpacity(0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(emoji,
                            style: const TextStyle(fontSize: 34)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(gameName, style: AppTextStyles.displayMedium),
                    const SizedBox(height: 6),
                    Text(gameDescription, style: AppTextStyles.bodyMedium),
                    const SizedBox(height: 28),

                    // Settings card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.bgSurface,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'GAME SETTINGS',
                            style: AppTextStyles.caption.copyWith(
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ...settings,
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // ── Sticky start button ──────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: GradientButton(
                label: buttonLabel,
                gradient: gradient,
                icon: Icons.play_arrow_rounded,
                onTap: onStart,
                isLoading: isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
