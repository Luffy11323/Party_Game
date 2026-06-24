import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/game_setup_shell.dart';
import '../../../shared/widgets/player_count_stepper.dart';
import '../providers/spy_provider.dart';

class SpySetupScreen extends ConsumerStatefulWidget {
  const SpySetupScreen({super.key});

  @override
  ConsumerState<SpySetupScreen> createState() => _SpySetupScreenState();
}

class _SpySetupScreenState extends ConsumerState<SpySetupScreen> {
  int _players = 4;
  int _spies = 1;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return GameSetupShell(
      gameName: AppStrings.spyName,
      gameDescription: AppStrings.spyDesc,
      emoji: AppStrings.spyEmoji,
      gradient: AppColors.spyGradient,
      isLoading: _loading,
      onStart: _startGame,
      settings: [
        PlayerCountStepper(
          label: 'Players',
          subtitle: 'Min 3, Max 12',
          value: _players,
          min: 3,
          max: 12,
          onChanged: (v) => setState(() {
            _players = v;
            if (_spies >= _players) _spies = _players - 1;
          }),
        ),
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 16),
        PlayerCountStepper(
          label: 'Spies',
          subtitle: 'Max half of players',
          value: _spies,
          min: 1,
          max: (_players / 2).floor().clamp(1, 6),
          onChanged: (v) => setState(() => _spies = v),
        ),
      ],
    );
  }

  Future<void> _startGame() async {
    setState(() => _loading = true);
    await ref.read(spyGameProvider.notifier).startGame(
          playerCount: _players,
          spyCount: _spies,
        );
    if (mounted) {
      setState(() => _loading = false);
      context.push(AppRoutes.spyGame,
          extra: {'playerCount': _players, 'spyCount': _spies});
    }
  }
}
