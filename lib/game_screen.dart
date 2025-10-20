import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'svg_map_loader.dart';
import 'map_widget.dart';
import 'firebase_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late SvgMapData _mapData;
  Map<String, String> _descriptions = {};
  List<String> _questionPool = [];
  String _currentQuestion = '';
  int _score = 0;
  int _lives = 3;
  int _timerSeconds = 120;
  Timer? _timer;
  Map<String, Color> _stateColors = {};
  List<String> _wrongAnswers = [];
  bool _isGameActive = false;
  bool _isLoading = true;

  final FirebaseService _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
    _initializeGame();
  }

  Future<void> _initializeFirebase() async {
    try {
      await _firebaseService.init();
    } catch (e) {
      debugPrint('Firebase init error: $e');
    }
  }

  Future<void> _initializeGame() async {
    try {
      _mapData = await SvgMapLoader.loadMap();
      await _loadDescriptions();
      _initializeStateColors();
      _initializeQuestionPool();
    } catch (e) {
      debugPrint('Error initializing game: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadDescriptions() async {
    try {
      final jsonString =
      await DefaultAssetBundle.of(context).loadString('assets/desc.json');
      final Map<String, dynamic> data = json.decode(jsonString);
      _descriptions =
          data.map((key, value) => MapEntry(key, value.toString()));
    } catch (e) {
      debugPrint('Error loading descriptions: $e');
      _descriptions = {};
    }
  }

  void _initializeStateColors() {
    for (final state in _mapData.states) {
      _stateColors[state.id] = const Color(0xFFE0E0E0);
    }
  }

  void _initializeQuestionPool() {
    _questionPool = _mapData.states.map((state) => state.id).toList();
    _questionPool.shuffle();
  }

  void _startGame() {
    setState(() {
      _isGameActive = true;
      _score = 0;
      _lives = 3;
      _timerSeconds = 120;
      _wrongAnswers = [];
      _initializeStateColors();
      _initializeQuestionPool();
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timerSeconds--;
      });

      if (_timerSeconds <= 0 || _lives <= 0 || _questionPool.isEmpty) {
        _endGame();
      }
    });

    _nextQuestion();
  }

  void _nextQuestion() {
    if (_questionPool.isEmpty) {
      _endGame();
      return;
    }

    setState(() {
      _currentQuestion = _questionPool.removeLast();
    });
  }

  void _onStateTap(String stateId) {
    if (!_isGameActive) return;

    if (stateId == _currentQuestion) {
      setState(() {
        _score += 10;
        _stateColors[stateId] = Colors.green;
      });

      _showDescription(stateId);
      Future.delayed(const Duration(milliseconds: 1000), _nextQuestion);
    } else {
      setState(() {
        _lives--;
        _stateColors[stateId] = Colors.red;
        _wrongAnswers.add(_currentQuestion);
      });

      if (_lives > 0) {
        Future.delayed(const Duration(milliseconds: 1000), _nextQuestion);
      } else {
        _endGame();
      }
    }
  }

  String _getStateName(String stateId) {
    final state = _mapData.states.firstWhere(
          (s) => s.id == stateId,
      orElse: () => StateInfo(id: stateId, title: stateId, pathData: ''),
    );

    if (state.title.isNotEmpty) return state.title;

    final name = stateId.replaceAll('IN-', '').replaceAll('-', ' ');
    return name.split(' ').map((word) {
      if (word.length > 1) return word[0].toUpperCase() + word.substring(1).toLowerCase();
      return word.toUpperCase();
    }).join(' ');
  }

  void _showDescription(String stateId) {
    final description = _descriptions[stateId] ?? 'No description available';
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getStateName(stateId),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(child: SingleChildScrollView(child: Text(description))),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  void _endGame() {
    _timer?.cancel();
    setState(() => _isGameActive = false);
    _showGameOverDialog();
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameOverDialog(
        score: _score,
        timeSec: 120 - _timerSeconds,
        wrongAnswers: _wrongAnswers,
        onSaveScore: (name) async {
          await _firebaseService.saveScore(name, _score, 120 - _timerSeconds);
        },
        onPlayAgain: _startGame,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('State Track: India'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          if (_isGameActive) _buildGameStats(),
          Expanded(
            child: Center(
              child: SimpleInteractiveMap(
                mapData: _mapData,
                stateColors: _stateColors,
                onStateTap: _onStateTap,

              ),
            ),
          ),
          if (!_isGameActive) _buildStartButton(),
          if (_isGameActive) _buildCurrentQuestion(),
        ],
      ),
    );
  }

  Widget _buildGameStats() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Score', '$_score', Colors.blue),
          _buildStatItem('Lives', '$_lives', Colors.red),
          _buildStatItem(
            'Time',
            '${_timerSeconds ~/ 60}:${(_timerSeconds % 60).toString().padLeft(2, '0')}',
            _timerSeconds <= 30 ? Colors.red : Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(
          value,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildStartButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text('State Track: India', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Locate the states on the map!', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _startGame,
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
            child: const Text('Start Game', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentQuestion() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue[50],
      child: Text(
        'Find: ${_getStateName(_currentQuestion)}',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// Game Over Dialog
class GameOverDialog extends StatefulWidget {
  final int score;
  final int timeSec;
  final List<String> wrongAnswers;
  final Function(String) onSaveScore;
  final VoidCallback onPlayAgain;

  const GameOverDialog({
    super.key,
    required this.score,
    required this.timeSec,
    required this.wrongAnswers,
    required this.onSaveScore,
    required this.onPlayAgain,
  });

  @override
  State<GameOverDialog> createState() => _GameOverDialogState();
}

class _GameOverDialogState extends State<GameOverDialog> {
  final TextEditingController _nameController = TextEditingController();
  bool _scoreSaved = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Game Over!'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Final Score: ${widget.score}'),
            Text('Time: ${widget.timeSec} seconds'),
            const SizedBox(height: 16),
            if (widget.wrongAnswers.isNotEmpty) ...[
              const Text('States you missed:', style: TextStyle(fontWeight: FontWeight.bold)),
              ...widget.wrongAnswers.map((state) => Text('- $state')),
              const SizedBox(height: 16),
            ],
            if (!_scoreSaved)
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Your Name', hintText: 'Enter your name'),
              )
            else
              const Text('Score saved to leaderboard!'),
          ],
        ),
      ),
      actions: [
        if (!_scoreSaved) ...[
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onPlayAgain();
            },
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = _nameController.text.trim();
              if (name.isNotEmpty) {
                widget.onSaveScore(name);
                setState(() {
                  _scoreSaved = true;
                });
              }
            },
            child: const Text('Save Score'),
          ),
        ],
        if (_scoreSaved)
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onPlayAgain();
            },
            child: const Text('Play Again'),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
