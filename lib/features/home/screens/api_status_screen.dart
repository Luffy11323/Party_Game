import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_text_styles.dart';

class DiagnosticStep {
  final String key;
  final String label;
  DiagnosticStatus status;
  int? ms;
  dynamic detail;
  String? error;

  DiagnosticStep({
    required this.key,
    required this.label,
    this.status = DiagnosticStatus.idle,
    this.ms,
    this.detail,
    this.error,
  });
}

enum DiagnosticStatus { idle, running, pass, fail }

class ApiStatusScreen extends StatefulWidget {
  const ApiStatusScreen({super.key});

  @override
  State<ApiStatusScreen> createState() => _ApiStatusScreenState();
}

class _ApiStatusScreenState extends State<ApiStatusScreen> {
  // Styling variables matching the React panel styling
  static const Color diagBg = Color(0xFF170C22);
  static const Color diagPanel = Color(0xFF221331);
  static const Color diagPanel2 = Color(0xFF2B1840);
  static const Color diagLine = Color(0xFF3A2454);
  static const Color diagMagenta = Color(0xFFFF3D81);
  static const Color diagTeal = Color(0xFF2FE6C7);
  static const Color diagAmber = Color(0xFFFFC857);
  static const Color diagText = Color(0xFFF5EEFF);
  static const Color diagMuted = Color(0xFF9C87B5);

  final String _apiBase = 'https://party-game-drab.vercel.app/api/lobby';

  final List<DiagnosticStep> _steps = [
    DiagnosticStep(key: 'create', label: 'Create room'),
    DiagnosticStep(key: 'read', label: 'Read room state'),
    DiagnosticStep(key: 'join', label: 'Guest joins'),
    DiagnosticStep(key: 'chat', label: 'Send chat message'),
    DiagnosticStep(key: 'guest_action', label: 'Queue guest action'),
    DiagnosticStep(key: 'start_game', label: 'Host starts game'),
    DiagnosticStep(key: 'cleanup', label: 'Both players leave'),
    DiagnosticStep(key: 'gone', label: 'Confirm room cleared'),
  ];

  bool _running = false;
  String? _roomId;
  String? _openKey;

  // Context map for transient diagnostic data
  final Map<String, dynamic> _ctx = {};

  Future<Map<String, dynamic>> _call(String method, {Map<String, String>? params, Map<String, dynamic>? body}) async {
    String url = _apiBase;
    if (params != null && params.isNotEmpty) {
      final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
      url += '?$query';
    }

    final headers = body != null ? {'Content-Type': 'application/json'} : <String, String>{};

    http.Response response;
    if (method == 'POST') {
      response = await http.post(Uri.parse(url), headers: headers, body: body != null ? json.encode(body) : null);
    } else {
      response = await http.get(Uri.parse(url), headers: headers);
    }

    final Map<String, dynamic> responseJson = json.decode(response.body) as Map<String, dynamic>? ?? {};
    if (response.statusCode >= 400) {
      throw Exception(responseJson['error'] ?? 'HTTP ${response.statusCode}');
    }
    return responseJson;
  }

  Future<void> _runAll() async {
    setState(() {
      _running = true;
      _roomId = null;
      _openKey = null;
      _ctx.clear();
      for (var s in _steps) {
        s.status = DiagnosticStatus.idle;
        s.ms = null;
        s.detail = null;
        s.error = null;
      }
    });

    Future<bool> runStep(DiagnosticStep step, Future<dynamic> Function() action, {dynamic Function(dynamic)? note}) async {
      setState(() {
        step.status = DiagnosticStatus.running;
      });
      final stopwatch = Stopwatch()..start();
      try {
        final data = await action();
        stopwatch.stop();
        setState(() {
          step.status = DiagnosticStatus.pass;
          step.ms = stopwatch.elapsedMilliseconds;
          step.detail = note != null ? note(data) : data;
        });
        return true;
      } catch (e) {
        stopwatch.stop();
        setState(() {
          step.status = DiagnosticStatus.fail;
          step.ms = stopwatch.elapsedMilliseconds;
          step.error = e.toString().replaceAll('Exception: ', '');
        });
        return false;
      }
    }

    // 1. Create Room
    final createOk = await runStep(
      _steps[0],
      () => _call('POST', body: {
        'action': 'create',
        'data': {'playerName': 'Health Check Host', 'gameType': 'diagnostic'}
      }),
      note: (d) => {'roomId': d['state']['roomId'], 'myId': d['myId']},
    );
    if (!createOk) {
      setState(() => _running = false);
      return;
    }
    _ctx['roomId'] = _steps[0].detail['roomId'];
    _ctx['hostId'] = _steps[0].detail['myId'];
    setState(() {
      _roomId = _ctx['roomId'];
    });

    // 2. Read Room State
    final readOk = await runStep(
      _steps[1],
      () => _call('GET', params: {'room': _ctx['roomId']}),
      note: (d) => {'status': d['status'], 'players': (d['players'] as List).length},
    );
    if (!readOk) {
      setState(() => _running = false);
      return;
    }

    // 3. Join Room
    final joinOk = await runStep(
      _steps[2],
      () => _call('POST', params: {'room': _ctx['roomId']}, body: {
        'action': 'join',
        'data': {'playerName': 'Guest Bot'}
      }),
      note: (d) => {'myId': d['myId'], 'players': (d['state']['players'] as List).map((p) => p['name']).toList()},
    );
    if (!joinOk) {
      setState(() => _running = false);
      return;
    }
    _ctx['guestId'] = _steps[2].detail['myId'];

    // 4. Chat Message
    await runStep(
      _steps[3],
      () => _call('POST', params: {'room': _ctx['roomId']}, body: {
        'action': 'chat',
        'data': {'senderName': 'Guest Bot', 'message': 'ping'}
      }),
      note: (d) => {'chats': (d['state']['chats'] as List).length},
    );

    // 5. Guest Action
    await runStep(
      _steps[4],
      () => _call('POST', params: {'room': _ctx['roomId']}, body: {
        'action': 'guest_action',
        'senderId': _ctx['guestId'],
        'data': {'type': 'vote', 'value': 'truth'}
      }),
      note: (d) => {'queued': (d['state']['actions'] as List).length},
    );

    // 6. Start Game
    await runStep(
      _steps[5],
      () => _call('POST', params: {'room': _ctx['roomId']}, body: {
        'action': 'start_game',
        'data': {
          'gameState': {'round': 1, 'prompt': 'diagnostic prompt'}
        }
      }),
      note: (d) => {'status': d['state']['status']},
    );

    // 7. Cleanup (Leave)
    await runStep(
      _steps[6],
      () async {
        await _call('POST', params: {'room': _ctx['roomId']}, body: {
          'action': 'leave',
          'senderId': _ctx['guestId']
        });
        return _call('POST', params: {'room': _ctx['roomId']}, body: {
          'action': 'leave',
          'senderId': _ctx['hostId']
        });
      },
      note: (_) => {'note': 'room emptied'},
    );

    // 8. Gone (Verify Deleted)
    await runStep(
      _steps[7],
      () async {
        try {
          await _call('GET', params: {'room': _ctx['roomId']});
          throw Exception('room still exists after cleanup');
        } catch (e) {
          if (e.toString().toLowerCase().contains('not found')) {
            return {'note': 'confirmed deleted'};
          }
          rethrow;
        }
      },
      note: (d) => d,
    );

    setState(() {
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final allDone = _steps.every((s) => s.status == DiagnosticStatus.pass || s.status == DiagnosticStatus.fail);
    final anyFail = _steps.any((s) => s.status == DiagnosticStatus.fail);
    final overall = !allDone ? 'idle' : anyFail ? 'fail' : 'pass';

    return Scaffold(
      backgroundColor: diagBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: diagText),
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                  const SizedBox(width: 8),
                  Text('Lobby Diagnostics', style: AppTextStyles.headingLarge.copyWith(color: diagText)),
                  const Spacer(),
                  GestureDetector(
                    onTap: _running ? null : _runAll,
                    child: Opacity(
                      opacity: _running ? 0.6 : 1.0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: diagMagenta,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_running)
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2, color: diagBg),
                              )
                            else
                              const Icon(Icons.refresh_rounded, size: 14, color: diagBg),
                            const SizedBox(width: 6),
                            Text(
                              _running ? 'Running...' : 'Run Diagnostics',
                              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold, color: diagBg),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main Content List
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Api target subhead
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        'Live check target: $_apiBase',
                        style: AppTextStyles.caption.copyWith(color: diagMuted),
                      ),
                    ),

                    // Overall status banner
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: diagPanel,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: overall == 'pass'
                              ? diagTeal.withOpacity(0.5)
                              : overall == 'fail'
                                  ? diagMagenta.withOpacity(0.5)
                                  : diagLine,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: overall == 'pass'
                                  ? diagTeal
                                  : overall == 'fail'
                                      ? diagMagenta
                                      : diagMuted,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              overall == 'idle'
                                  ? 'Not run yet — tap Run Diagnostics above.'
                                  : overall == 'pass'
                                      ? 'All systems operational. Vercel KV read/write/cleanup loop verified.'
                                      : 'One or more steps failed — tap a step below for details.',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: overall == 'pass'
                                    ? diagTeal
                                    : overall == 'fail'
                                        ? diagMagenta
                                        : diagMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Room ticket
                    if (_roomId != null)
                      Container(
                        padding: const EdgeInsets.all(14),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: diagPanel2,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: diagLine, style: BorderStyle.solid),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('TEST ROOM CODE', style: AppTextStyles.caption.copyWith(color: diagMuted)),
                                const SizedBox(height: 2),
                                Text(_roomId!, style: AppTextStyles.displayMedium.copyWith(color: diagAmber, fontSize: 24)),
                              ],
                            ),
                            Text('KV-Backed · 2h TTL', style: AppTextStyles.caption.copyWith(color: diagMuted)),
                          ],
                        ),
                      ),

                    // Diagnostic Steps
                    ..._steps.map((step) {
                      final isOpen = _openKey == step.key;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _openKey = isOpen ? null : step.key;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: diagPanel,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: diagLine),
                                ),
                                child: Row(
                                  children: [
                                    // Status Indicator Bulb
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: step.status == DiagnosticStatus.pass
                                            ? diagTeal
                                            : step.status == DiagnosticStatus.fail
                                                ? diagMagenta
                                                : step.status == DiagnosticStatus.running
                                                    ? diagAmber
                                                    : diagLine,
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Label
                                    Expanded(
                                      child: Text(
                                        step.label,
                                        style: AppTextStyles.bodyMedium.copyWith(color: diagText, fontWeight: FontWeight.w600),
                                      ),
                                    ),

                                    // Latency ms
                                    if (step.ms != null)
                                      Text(
                                        '${step.ms}ms',
                                        style: AppTextStyles.caption.copyWith(color: diagMuted, fontFamily: 'monospace'),
                                      ),
                                    const SizedBox(width: 12),

                                    // Status Pill
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: step.status == DiagnosticStatus.pass
                                            ? diagTeal.withOpacity(0.12)
                                            : step.status == DiagnosticStatus.fail
                                                ? diagMagenta.withOpacity(0.12)
                                                : step.status == DiagnosticStatus.running
                                                    ? diagAmber.withOpacity(0.12)
                                                    : diagLine.withOpacity(0.4),
                                      ),
                                      child: Text(
                                        step.status.name.toUpperCase(),
                                        style: AppTextStyles.caption.copyWith(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: step.status == DiagnosticStatus.pass
                                              ? diagTeal
                                              : step.status == DiagnosticStatus.fail
                                                  ? diagMagenta
                                                  : step.status == DiagnosticStatus.running
                                                      ? diagAmber
                                                      : diagMuted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                                      color: diagMuted,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Detail log window
                            if (isOpen && (step.detail != null || step.error != null))
                              Container(
                                margin: const EdgeInsets.only(top: 4, left: 8, right: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10071C),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: diagLine),
                                ),
                                child: Text(
                                  step.error != null
                                      ? 'Error: ${step.error}'
                                      : const JsonEncoder.withIndent('  ').convert(step.detail),
                                  style: AppTextStyles.caption.copyWith(
                                    fontFamily: 'monospace',
                                    color: step.error != null ? diagMagenta : diagMuted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 24),

                    // Explanation text
                    Text(
                      'This runner issues throwaway requests against the production REST API. It checks the full lifecycle: creating a room, retrieving states, adding players, message threads, client sync queues, game transitions, and room deletion after disconnects. Safe to execute repeatedly.',
                      style: AppTextStyles.caption.copyWith(color: diagMuted, height: 1.4),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
