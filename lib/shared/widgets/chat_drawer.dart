import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/file_saver.dart';
import '../../features/home/providers/online_lobby_provider.dart';

class ChatDrawer extends ConsumerStatefulWidget {
  const ChatDrawer({super.key});

  @override
  ConsumerState<ChatDrawer> createState() => _ChatDrawerState();
}

class _ChatDrawerState extends ConsumerState<ChatDrawer> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isNotEmpty) {
      ref.read(onlineLobbyProvider.notifier).sendChatMessage(text);
      _msgController.clear();
      // Scroll to bottom
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  void _downloadLogs(String roomId, String gameType, List<dynamic> players, List<dynamic> chats) async {
    final playerNames = players.map((p) => p.name).join(', ');
    final gameTitle = gameType == 'truth_dare'
        ? 'Truth or Dare'
        : gameType == 'spy'
            ? 'Spy'
            : gameType == 'wyr'
                ? 'Would You Rather'
                : 'Never Have I Ever';

    // Compile styled HTML chat logs
    final StringBuffer chatBuff = StringBuffer();
    if (chats.isEmpty) {
      chatBuff.write('<div class="message"><div class="text" style="font-style: italic; color: #6B6490;">No chat messages sent yet.</div></div>');
    } else {
      for (final chat in chats) {
        final sender = chat['senderName'] ?? 'Unknown';
        final message = chat['message'] ?? '';
        final timeStr = DateTime.fromMillisecondsSinceEpoch(chat['timestamp'] ?? DateTime.now().millisecondsSinceEpoch)
            .toLocal()
            .toString()
            .substring(11, 16);
        
        chatBuff.write('''
        <div class="message">
          <span class="time">$timeStr</span>
          <div class="sender">$sender</div>
          <div class="text">$message</div>
        </div>
        ''');
      }
    }

    final htmlContent = '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Party Games Log - Room $roomId</title>
  <style>
    body {
      background-color: #0E0B1E;
      color: #FFFFFF;
      font-family: system-ui, -apple-system, sans-serif;
      padding: 30px;
      margin: 0;
    }
    .container {
      max-width: 650px;
      margin: 0 auto;
      background: #1A1535;
      border: 1px solid #231E42;
      border-radius: 20px;
      padding: 30px;
      box-shadow: 0 10px 30px rgba(0,0,0,0.6);
    }
    h1 {
      font-size: 26px;
      margin: 0 0 10px 0;
      color: #9B72FF;
      background: linear-gradient(135deg, #6C3AFF, #FF5C8D);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
    }
    .meta {
      color: #B0A8D9;
      margin-bottom: 24px;
      font-size: 14px;
      border-bottom: 1.5px solid #231E42;
      padding-bottom: 12px;
    }
    .players {
      background: #231E42;
      border-radius: 12px;
      padding: 14px;
      margin-bottom: 28px;
      font-size: 14px;
      color: #FFFFFF;
    }
    .chat-box {
      padding-top: 10px;
    }
    h3 {
      font-size: 18px;
      color: #FFFFFF;
      margin-top: 0;
      margin-bottom: 16px;
    }
    .message {
      margin-bottom: 12px;
      padding: 12px 16px;
      background: rgba(255,255,255,0.03);
      border-radius: 12px;
      border-left: 4.5px solid #6C3AFF;
      position: relative;
    }
    .sender {
      font-weight: bold;
      color: #FF5C8D;
      font-size: 13px;
      margin-bottom: 4px;
    }
    .text {
      font-size: 14px;
      color: #E2DFEE;
      line-height: 1.4;
    }
    .time {
      font-size: 11px;
      color: #6B6490;
      position: absolute;
      top: 12px;
      right: 16px;
    }
  </style>
</head>
<body>
  <div class="container">
    <h1>🎈 Party Games Room Log</h1>
    <div class="meta">Room Code: <strong>$roomId</strong> | Active Game: $gameTitle</div>
    
    <div class="players">
      <strong>👥 Players List:</strong> $playerNames
    </div>
    
    <div class="chat-box">
      <h3>💬 Message Thread</h3>
      $chatBuff
    </div>
  </div>
</body>
</html>
''';

    await saveFile(htmlContent, 'party_games_room_${roomId}_log.html');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onlineLobbyProvider);
    final chats = state.chats;

    return Drawer(
      backgroundColor: AppColors.bgDark,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 44, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.bgCard,
              border: Border(bottom: BorderSide(color: AppColors.bgSurface)),
            ),
            child: Row(
              children: [
                const Icon(Icons.forum_rounded, color: AppColors.primaryLight, size: 22),
                const SizedBox(width: 10),
                Text('Room Chat', style: AppTextStyles.headingLarge),
                const Spacer(),
                
                // Download Logs Button
                IconButton(
                  tooltip: 'Download logs',
                  icon: const Icon(Icons.download_rounded, color: AppColors.success),
                  onPressed: () => _downloadLogs(
                    state.roomId ?? 'ABCD',
                    state.gameType,
                    state.players,
                    chats,
                  ),
                ),
              ],
            ),
          ),

          // Message Thread List
          Expanded(
            child: chats.isEmpty
                ? Center(
                    child: Text(
                      'No messages yet.\nType below to start chatting!',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: chats.length,
                    itemBuilder: (context, idx) {
                      final chat = chats[idx];
                      final sender = chat['senderName'] ?? 'Player';
                      final message = chat['message'] ?? '';
                      
                      // Format time String
                      String timeStr = '';
                      try {
                        final time = DateTime.fromMillisecondsSinceEpoch(chat['timestamp'] as int).toLocal();
                        timeStr = "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
                      } catch (_) {}

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  sender,
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.accent,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  timeStr,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.bgSurface.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.bgSurface.withOpacity(0.5)),
                              ),
                              child: Text(
                                message,
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // Message input bar
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            decoration: const BoxDecoration(
              color: AppColors.bgCard,
              border: Border(top: BorderSide(color: AppColors.bgSurface)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    style: AppTextStyles.bodyMedium,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Type message...',
                      filled: true,
                      fillColor: AppColors.bgDark,
                      counterText: '',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
