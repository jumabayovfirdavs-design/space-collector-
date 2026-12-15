import '../../../shared/constants/game_constants.dart';
import 'game_entity.dart';

enum GameStatus { login, menu, playing, paused, gameOver, leaderboard }

enum Difficulty {
  easy('EASY', speed: 0.8, meteorChance: 0.28, spawnBase: 1.25),
  normal('NORMAL', speed: 1.0, meteorChance: 0.38, spawnBase: 1.10),
  hard('HARD', speed: 1.25, meteorChance: 0.48, spawnBase: 0.90);

  const Difficulty(
    this.label, {
    required this.speed,
    required this.meteorChance,
    required this.spawnBase,
  });

  final String label;

  /// Boshlang'ich tezlik koeffitsienti.
  final double speed;

  /// Tushayotgan obyekt meteorit bo'lish ehtimoli.
  final double meteorChance;

  /// Obyektlar orasidagi boshlang'ich interval (soniya).
  final double spawnBase;
}

/// O'yinning joriy holati: faqat ma'lumot, mantiq GameController'da.
class GameState {
  GameState({required this.hiScore, required this.difficulty});

  GameStatus status = GameStatus.menu;
  Difficulty difficulty;

  int score = 0;
  int hiScore;
  int lives = GameConstants.startLives;
  int level = 1;
  int crystals = 0;
  bool isNewHiScore = false;

  /// Mantiqiy dunya o'lchami. Kamida 800x600; oyna proporsiyasiga qarab
  /// bir tomoni kengayadi, shunda oyna to'liq to'ladi (qora chiziqlarsiz).
  double worldWidth = GameConstants.worldWidth;
  double worldHeight = GameConstants.worldHeight;

  double get playerY => worldHeight - 48;

  double playerX = GameConstants.worldWidth / 2;
  double invulnerable = 0;

  final List<FallingItem> items = [];
  final List<Particle> particles = [];

  /// HUD'dagi SPEED ko'rsatkichi. Har darajada +0.2.
  double get speedMultiplier => difficulty.speed + (level - 1) * 0.2;

  void reset() {
    score = 0;
    lives = GameConstants.startLives;
    level = 1;
    crystals = 0;
    isNewHiScore = false;
    playerX = worldWidth / 2;
    invulnerable = 0;
    items.clear();
    particles.clear();
  }
}
