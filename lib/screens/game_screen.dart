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
                'Find: ${gp.currentQuestion}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      bottomNavigationBar: gp.isActive || user == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.icon(
                  onPressed: () async {
                    await _service.saveScore(
                      userId: user.uid,
                      name: user.displayName ?? 'Player',
                      score: gp.score,
                      timeSec: 120 - gp.remainingSeconds,
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Score saved')),
                      );
                    }
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Save Score'),
                ),
              ),
            ),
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
