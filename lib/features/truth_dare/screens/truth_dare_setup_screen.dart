import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/game_setup_shell.dart';
import '../providers/truth_dare_provider.dart';

class TruthDareSetupScreen extends ConsumerStatefulWidget {
  const TruthDareSetupScreen({super.key});

  @override
  ConsumerState<TruthDareSetupScreen> createState() => _TruthDareSetupScreenState();
}

class _TruthDareSetupScreenState extends ConsumerState<TruthDareSetupScreen> {
  final List<String> _playerNames = ['Player 1', 'Player 2', 'Player 3'];
  final _nameController = TextEditingController();
  bool _isOnline = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addPlayer() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      if (_playerNames.contains(name)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Player name already exists!')),
        );
        return;
      }
      setState(() {
        _playerNames.add(name);
        _nameController.clear();
      });
    }
  }

  void _removePlayer(int index) {
    if (_playerNames.length <= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need at least 2 players to play!')),
      );
      return;
    }
    setState(() {
      _playerNames.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameSetupShell(
      gameName: AppStrings.truthDareName,
      gameDescription: AppStrings.truthDareDesc,
      emoji: AppStrings.truthDareEmoji,
      gradient: AppColors.greenGradient,
      onStart: _isOnline ? _startOnline : _startLocal,
      settings: [
        // Mode Selector Toggle
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isOnline = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: !_isOnline ? AppColors.bgSurface : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: !_isOnline ? AppColors.success.withOpacity(0.5) : Colors.transparent,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'Local Play',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: !_isOnline ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isOnline = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _isOnline ? AppColors.bgSurface : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isOnline ? AppColors.success.withOpacity(0.5) : Colors.transparent,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'Online Play 🔗',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _isOnline ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 16),

        if (_isOnline) ...[
          // Online Lobby Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.bgSurface),
            ),
            child: Column(
              children: [
                const Text('🌐', style: TextStyle(fontSize: 32)),
                const SizedBox(height: 10),
                Text(
                  'Play Online with Friends',
                  style: AppTextStyles.headingMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Share a room link so anyone can join on their own devices. You can sync selections and votes in real-time!',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ] else ...[
          // Local Play setup list
          Text(
            'ADD PLAYERS',
            style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          
          // Player Input Field
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  maxLength: 12,
                  style: AppTextStyles.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Enter name...',
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.bgCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.bgSurface),
                    ),
                  ),
                  onSubmitted: (_) => _addPlayer(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.success, size: 40),
                onPressed: _addPlayer,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Added Players List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _playerNames.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.bgSurface),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.bgSurface,
                      child: Text(
                        '${index + 1}',
                        style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(_playerNames[index], style: AppTextStyles.bodyMedium),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _removePlayer(index),
                      child: const Icon(Icons.close_rounded, color: AppColors.danger, size: 18),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  void _startLocal() {
    if (_playerNames.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least 2 players are required to start.')),
      );
      return;
    }
    
    // Setup local notifier with players
    ref.read(truthDareProvider.notifier).setupGame(_playerNames);
    context.push(AppRoutes.truthDareGame, extra: {'online': false});
  }

  void _startOnline() {
    // Navigate directly to the lobby pre-selected to Truth or Dare
    context.push('${AppRoutes.onlineLobby}?game=truth_dare');
  }
}
