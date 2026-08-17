import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────
// ADD NEW GAME: add one _GameEntry to the _games list below.
// That is the only change needed in this file.
// ─────────────────────────────────────────────────────────────────

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<_GameEntry> _games = [
    _GameEntry(
      name: AppStrings.spyName,
      description: AppStrings.spyDesc,
      emoji: AppStrings.spyEmoji,
      gradient: AppColors.spyGradient,
      route: AppRoutes.spySetup,
    ),
    _GameEntry(
      name: AppStrings.wyrName,
      description: AppStrings.wyrDesc,
      emoji: AppStrings.wyrEmoji,
      gradient: AppColors.wyrGradient,
      route: AppRoutes.wyrSetup,
    ),
    _GameEntry(
      name: AppStrings.nhieName,
      description: AppStrings.nhieDesc,
      emoji: AppStrings.nhieEmoji,
      gradient: AppColors.nhieGradient,
      route: AppRoutes.nhieSetup,
    ),
    _GameEntry(
      name: AppStrings.truthDareName,
      description: AppStrings.truthDareDesc,
      emoji: AppStrings.truthDareEmoji,
      gradient: AppColors.greenGradient,
      route: AppRoutes.truthDareSetup,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context)),
            SliverToBoxAdapter(child: _buildFeaturedBanner()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Text(
                  'ALL GAMES',
                  style: AppTextStyles.caption.copyWith(
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _GameCard(entry: _games[i]),
                  ),
                  childCount: _games.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.appName, style: AppTextStyles.displayMedium),
                const SizedBox(height: 4),
                Text(AppStrings.appTagline, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.push(AppRoutes.onlineLobby),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.bgSurface,
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.wifi_rounded,
                color: AppColors.success,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => context.push(AppRoutes.settings),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.bgSurface,
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.settings_outlined,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedBanner() {
    // This banner promotes the first game or a "featured" game.
    // Swap it to highlight seasonal packs, new games, etc.
    final featured = _games.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.2),
              AppColors.accent.withOpacity(0.12),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: featured.gradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  featured.emoji,
                  style: const TextStyle(fontSize: 26),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🔥 Most popular tonight',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(featured.name, style: AppTextStyles.headingMedium),
                  const SizedBox(height: 2),
                  Text(featured.description, style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Data model ──────────────────────────────────────────────────

class _GameEntry {
  final String name;
  final String description;
  final String emoji;
  final LinearGradient gradient;
  final String route;

  const _GameEntry({
    required this.name,
    required this.description,
    required this.emoji,
    required this.gradient,
    required this.route,
  });
}

// ── Game card widget ─────────────────────────────────────────────

class _GameCard extends StatefulWidget {
  final _GameEntry entry;
  const _GameCard({super.key, required this.entry});

  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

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
    _scale = _controller;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _controller.reverse();
  void _onTapUp(_) => _controller.forward();
  void _onTapCancel() => _controller.forward();

  @override
  Widget build(BuildContext context) {
    final g = widget.entry.gradient;
    return GestureDetector(
      onTap: () => context.push(widget.entry.route),
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                g.colors.first.withOpacity(0.14),
                g.colors.last.withOpacity(0.10),
              ],
              begin: g.begin,
              end: g.end,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: g.colors.first.withOpacity(0.35),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // Icon badge
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: g,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: g.colors.first.withOpacity(0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    widget.entry.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.entry.name, style: AppTextStyles.headingMedium),
                    const SizedBox(height: 3),
                    Text(
                      widget.entry.description,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: g.colors.first.withOpacity(0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
