import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/game_setup_shell.dart';
import '../../../shared/widgets/player_count_stepper.dart';

class NhieSetupScreen extends StatefulWidget {
  const NhieSetupScreen({super.key});

  @override
  State<NhieSetupScreen> createState() => _NhieSetupScreenState();
}

class _NhieSetupScreenState extends State<NhieSetupScreen> {
  int _players = 4;

  @override
  Widget build(BuildContext context) {
    return GameSetupShell(
      gameName: AppStrings.nhieName,
      gameDescription: AppStrings.nhieDesc,
      emoji: AppStrings.nhieEmoji,
      gradient: AppColors.nhieGradient,
      onStart: () => context.push(AppRoutes.nhieGame,
          extra: {'playerCount': _players}),
      settings: [
        PlayerCountStepper(
          label: 'Players',
          subtitle: 'Everyone drinks together',
          value: _players,
          min: 2,
          max: 20,
          onChanged: (v) => setState(() => _players = v),
        ),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 16),
        // How to play hint inside settings card
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('💡', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'If you HAVE done it → take a sip.\nIf you haven\'t → stay strong.',
                style: AppTextStyles.bodyMedium,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
