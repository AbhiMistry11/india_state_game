import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'providers/game_provider.dart';
import 'screens/login_screen.dart';
import 'screens/game_screen.dart';
import 'screens/leaderboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Manual Firebase initialization using default platform configuration.
  // Ensure android/app/google-services.json is present.
  try {
    await Firebase.initializeApp();
  } catch (e, st) {
    debugPrint('Firebase initialization failed: $e\n$st');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
      ],
      child: MaterialApp(
        title: 'State Track: India',
        theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
        debugShowCheckedModeBanner: false,
        routes: {
          '/': (_) => const _AuthGate(),
          '/game': (_) => const GameScreen(),
          '/leaderboard': (_) => const LeaderboardScreen(),
        },
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return const LoginScreen();
        }
        return const GameScreen();
      },
    );
  }
}
