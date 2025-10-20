class UserScore {
  final String userId;
  final String name;
  final int score;
  final int timeSec;

  UserScore({
    required this.userId,
    required this.name,
    required this.score,
    required this.timeSec,
  });

  factory UserScore.fromMap(String userId, Map<dynamic, dynamic> map) {
    return UserScore(
      userId: userId,
      name: (map['name'] ?? 'Player') as String,
      score: (map['score'] ?? 0) as int,
      timeSec: (map['time'] ?? 0) as int,
    );
  }
}
