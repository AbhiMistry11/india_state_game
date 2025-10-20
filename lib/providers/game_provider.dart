import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class GameProvider extends ChangeNotifier {
  int score = 0;
  int lives = 3;
  int remainingSeconds = 120;
  bool isActive = false;
  String currentQuestion = '';
  List<String> questionPool = [];
  List<String> wrongAnswers = [];

  Timer? _timer;

  Future<void> loadDesc() async {
    // Expecting an array of objects with {state, info}; we only need state names here
    try {
      final jsonStr = await rootBundle.loadString('assets/desc.json');
      final dynamic data = json.decode(jsonStr);
      final List<String> states = <String>[];
      if (data is List) {
        for (final e in data) {
          final String s = e['state'] as String;
          states.add(s);
        }
      } else if (data is Map) {
        // Fallback: when provided as a map of state->info
        states.addAll(data.keys.map((e) => e.toString()));
      }
      questionPool = states.map((s) => _mapNameToId(s)).toList();
      questionPool.shuffle();
    } catch (_) {
      questionPool = [];
    }
  }

  void start() {
    isActive = true;
    score = 0;
    lives = 3;
    remainingSeconds = 120;
    wrongAnswers = [];
    _nextQuestion();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      remainingSeconds--;
      if (remainingSeconds <= 0 || lives <= 0 || questionPool.isEmpty) {
        end();
      } else {
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void end() {
    _timer?.cancel();
    isActive = false;
    notifyListeners();
  }

  void _nextQuestion() {
    if (questionPool.isEmpty) {
      end();
      return;
    }
    currentQuestion = questionPool.removeLast();
    notifyListeners();
  }

  void onTapState(String stateId) {
    if (!isActive) return;
    if (stateId == currentQuestion) {
      score += 10;
      _nextQuestion();
    } else {
      lives -= 1;
      wrongAnswers.add(currentQuestion);
      if (lives <= 0) {
        end();
      } else {
        _nextQuestion();
      }
    }
    notifyListeners();
  }

  String _mapNameToId(String name) {
    // Very simple mapping: convert spaces to '-', prefix 'IN-', title case words
    final id = name.trim().replaceAll(' ', '-');
    return 'IN-${id.toUpperCase()}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
