/// Bitta tugagan o'yin natijasi (natijalar jadvali uchun).
class GameResult {
  GameResult({
    required this.username,
    required this.score,
    required this.level,
    required this.crystals,
    required this.difficulty,
    required this.playedAt,
  });

  final String username;
  final int score;
  final int level;
  final int crystals;
  final String difficulty;
  final DateTime playedAt;

  Map<String, dynamic> toJson() => {
        'username': username,
        'score': score,
        'level': level,
        'crystals': crystals,
        'difficulty': difficulty,
        'playedAt': playedAt.millisecondsSinceEpoch,
      };

  factory GameResult.fromJson(Map<String, dynamic> json) => GameResult(
        username: json['username'] as String,
        score: json['score'] as int,
        level: json['level'] as int,
        crystals: json['crystals'] as int,
        difficulty: json['difficulty'] as String,
        playedAt:
            DateTime.fromMillisecondsSinceEpoch(json['playedAt'] as int),
      );
}
