import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseService {
  late final FirebaseDatabase _database;

  Future<void> init() async {
    // Ensure initialized from main(); calling again is safe if already initialized.
    try {
      Firebase.app();
    } catch (_) {
      await Firebase.initializeApp();
    }

    _database = FirebaseDatabase.instance;
  }

  Future<UserCredential> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) {
      throw Exception('Google sign-in aborted');
    }
    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
    await _saveUserProfile(userCred.user);
    return userCred;
  }

  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();
  }

  Future<void> _saveUserProfile(User? user) async {
    if (user == null) return;
    final ref = _database.ref('users/${user.uid}');
    await ref.update({
      'name': user.displayName ?? 'Player',
      'email': user.email,
      'photoUrl': user.photoURL,
    });
  }

  Future<void> saveScore({
    required String userId,
    required String name,
    required int score,
    required int timeSec,
  }) async {
    final ref = _database.ref('leaderboard/$userId');
    await ref.set({
      'name': name,
      'score': score,
      'time': timeSec,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Query leaderboardQuery() {
    // Order by score descending isn't directly supported; fetch and sort client-side
    return _database.ref('leaderboard');
  }
}
