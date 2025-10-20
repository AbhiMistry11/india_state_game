import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/game_provider.dart';
import '../widgets/map_widget.dart';
import '../firebase_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final FirebaseService _service = FirebaseService();
  bool _wasActive = false;

  @override
  void initState() {
    super.initState();
    final gp = context.read<GameProvider>();
    gp.loadDesc();
  }

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final user = FirebaseAuth.instance.currentUser;

    // Detect transition from active -> ended to show game over dialog
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_wasActive && !gp.isActive) {
        _showGameOverDialog(gp, user);
      }
      _wasActive = gp.isActive;
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('State Track: India'),
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events),
            onPressed: () => Navigator.pushNamed(context, '/leaderboard'),
          ),
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(child: Text(user.displayName ?? 'Player')),
            ),
        ],
      ),
      body: Column(
        children: [
          if (gp.isActive) _StatsBar(gp: gp),
          Expanded(
            child: MapWidget(
              onStateTap: gp.onTapState,
            ),
          ),
          if (!gp.isActive)
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: gp.questionPool.isEmpty ? gp.loadDesc : gp.start,
                child: const Text('Start Game'),
              ),
            ),
          if (gp.isActive)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.blue.withOpacity(0.08),
              child: Text(
                'Find: ${gp.toDisplayName(gp.currentQuestion)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      bottomNavigationBar: null,
    );
  }

  void _showGameOverDialog(GameProvider gp, User? user) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final elapsed = 120 - gp.remainingSeconds;
        return AlertDialog(
          title: const Text('Game Over!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Final Score: ${gp.score}')
            , Text('Time: ${elapsed}s'),
              if (gp.wrongAnswers.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('States you missed:'),
                const SizedBox(height: 6),
                SizedBox(
                  height: 120,
                  child: ListView(
                    children: gp.wrongAnswers
                        .map((id) => Text('- ${gp.toDisplayName(id)}'))
                        .toList(),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                gp.start();
              },
              child: const Text('Play Again'),
            ),
            if (user != null)
              FilledButton.icon(
                onPressed: () async {
                  await _service.saveScore(
                    userId: user.uid,
                    name: user.displayName ?? 'Player',
                    score: gp.score,
                    timeSec: elapsed,
                  );
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Score saved')),
                  );
                },
                icon: const Icon(Icons.save),
                label: const Text('Save Score'),
              ),
          ],
        );
      },
    );
  }
}

class _StatsBar extends StatelessWidget {
  final GameProvider gp;
  const _StatsBar({required this.gp});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.grey.shade100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _item('Score', gp.score.toString(), Colors.blue),
          _item('Lives', gp.lives.toString(), Colors.red),
          _item(
            'Time',
            '${gp.remainingSeconds ~/ 60}:${(gp.remainingSeconds % 60).toString().padLeft(2, '0')}',
            gp.remainingSeconds <= 30 ? Colors.red : Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _item(String label, String value, Color color) {
    return Column(
      children: [
        Text(label),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
