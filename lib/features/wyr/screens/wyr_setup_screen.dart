import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/game_setup_shell.dart';
import '../../../shared/widgets/player_count_stepper.dart';

class WyrSetupScreen extends StatefulWidget {
  const WyrSetupScreen({super.key});

  @override
  State<WyrSetupScreen> createState() => _WyrSetupScreenState();
}

class _WyrSetupScreenState extends State<WyrSetupScreen> {
  int _players = 3;

  @override
  Widget build(BuildContext context) {
    return GameSetupShell(
      gameName: AppStrings.wyrName,
      gameDescription: AppStrings.wyrDesc,
      emoji: AppStrings.wyrEmoji,
      gradient: AppColors.wyrGradient,
      onStart: () => context.push(AppRoutes.wyrGame,
          extra: {'playerCount': _players}),
      settings: [
        PlayerCountStepper(
          label: 'Players',
          subtitle: 'Everyone votes on each question',
          value: _players,
          min: 2,
          max: 20,
          onChanged: (v) => setState(() => _players = v),
        ),
      ],
    );
  }
}
