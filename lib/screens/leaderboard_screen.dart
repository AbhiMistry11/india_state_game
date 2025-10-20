import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../firebase_service.dart';
import '../models/user_score.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final FirebaseService _service = FirebaseService();

  @override
  void initState() {
    super.initState();
    _service.init();
  }

  @override
  Widget build(BuildContext context) {
    final Query query = _service.leaderboardQuery();
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: StreamBuilder<DatabaseEvent>(
        stream: query.onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data?.snapshot.value;
          final List<UserScore> scores = [];
          if (data is Map) {
            data.forEach((key, value) {
              if (value is Map) {
                scores.add(UserScore.fromMap(key as String, value));
              }
            });
          }
          scores.sort((a, b) {
            final byScore = b.score.compareTo(a.score);
            if (byScore != 0) return byScore;
            return a.timeSec.compareTo(b.timeSec); // lower time is better
          });
          return ListView.separated(
            itemCount: scores.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (context, index) {
              final s = scores[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(s.name),
                subtitle: Text('Time: ${s.timeSec}s'),
                trailing: Text('${s.score}'),
              );
            },
          );
        },
      ),
    );
  }
}
