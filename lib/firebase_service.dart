import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';
import 'dart:io' show Platform;

class FirebaseService {
  FirebaseDatabase? _database;

  Future<void> init() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Sign in anonymously if not signed in
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }

    // Initialize database differently for web
    try {
      _database = FirebaseDatabase.instance;
    } catch (_) {
      // fallback for web
      _database = FirebaseDatabase.instanceFor(app: Firebase.app());
    }
  }

  Future<void> saveScore(String name, int score, int timeSec) async {
    final ref = _database!.ref('leaderboard').push();
    await ref.set({
      'name': name,
      'score': score,
      'time': timeSec,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
}
