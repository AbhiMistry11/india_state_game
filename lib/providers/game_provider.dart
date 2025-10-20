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
  String? lastTappedId;
  bool? lastTapCorrect;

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
    lastTappedId = null;
    lastTapCorrect = null;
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
      lastTappedId = stateId;
      lastTapCorrect = true;
      _nextQuestion();
    } else {
      lives -= 1;
      wrongAnswers.add(currentQuestion);
      lastTappedId = stateId;
      lastTapCorrect = false;
      if (lives <= 0) {
        end();
      } else {
        _nextQuestion();
      }
    }
    notifyListeners();
  }

  String toDisplayName(String stateId) {
    if (stateId.startsWith('IN-')) {
      final raw = stateId.substring(3).replaceAll('-', ' ');
      final words = raw.split(' ');
      return words
          .map((w) => w.isEmpty
              ? w
              : (w[0].toUpperCase() + (w.length > 1 ? w.substring(1).toLowerCase() : '')))
          .join(' ');
    }
    return stateId;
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
