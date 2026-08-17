import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

/// Consistent top bar used inside all game screens.
class GameTopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onExit;
  final List<Widget>? actions;

  const GameTopBar({
    super.key,
    required this.title,
    this.onExit,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          Text(title, style: AppTextStyles.headingMedium),
          const Spacer(),
          if (actions != null) ...[
            ...actions!,
            const SizedBox(width: 8),
          ],
          GestureDetector(
            onTap: onExit ?? () => context.go('/home'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.bgSurface),
              ),
              child: Text(
                'Exit',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
