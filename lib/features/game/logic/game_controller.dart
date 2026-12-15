import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/constants/game_constants.dart';
import '../models/game_entity.dart';
import '../models/game_result.dart';
import '../models/game_state.dart';
import '../models/user.dart';
import '../storage/auth_repository.dart';
import '../storage/score_repository.dart';

/// Barcha o'yin mantig'i shu yerda: Game Loop (delta-time), klaviatura,
/// to'qnashuv, ball, daraja. Vidjetlar faqat [state] ni o'qib chizadi.
///
/// Ikki xil xabar beriladi:
///  * [notifyListeners] — faqat HUD/ekran o'zgarganda (ball, jon, holat...).
///  * [frame] — har kadrda, faqat CustomPainter qayta chizishi uchun.
class GameController extends ChangeNotifier {
  GameController({
    required ScoreRepository repository,
    required AuthRepository auth,
  })  : _repo = repository,
        _auth = auth,
        state = GameState(
          hiScore: auth.currentUser == null
              ? 0
              : repository.hiScoreOf(auth.currentUser!.username),
          difficulty: repository.difficulty,
        ) {
    _initStars();
    // Avval kirgan foydalanuvchi eslab qolinadi: bo'lsa to'g'ri menyuga o'tamiz.
    state.status =
        auth.currentUser == null ? GameStatus.login : GameStatus.menu;
  }

  final ScoreRepository _repo;
  final AuthRepository _auth;
  final GameState state;
  final Random _rng = Random();

  final ValueNotifier<int> frame = ValueNotifier<int>(0);
  final List<Star> stars = [];
  final Set<LogicalKeyboardKey> _pressed = {};

  Duration? _lastElapsed;
  double _spawnAccumulator = 0;

  /// O'yin boshlanganidan beri o'tgan vaqt (animatsiyalar uchun).
  double time = 0;

  // ---------------------------------------------------------------- Holat

  /// Oyna o'lchami o'zgarganda GameScreen chaqiradi.
  void setWorldSize(double width, double height) {
    final oldW = state.worldWidth;
    final oldH = state.worldHeight;
    if ((width - oldW).abs() < 0.5 && (height - oldH).abs() < 0.5) return;

    state.worldWidth = width;
    state.worldHeight = height;
    state.playerX = (state.playerX * width / oldW)
        .clamp(GameConstants.playerRadius, width - GameConstants.playerRadius)
        .toDouble();
    for (final s in stars) {
      s.x = s.x * width / oldW;
      s.y = s.y * height / oldH;
    }
  }

  void startGame() {
    if (_auth.currentUser == null) return;
    state.reset();
    _spawnAccumulator = 0;
    state.status = GameStatus.playing;
    notifyListeners();
  }

  void goToMenu() {
    state.items.clear();
    state.particles.clear();
    _spawnAccumulator = 0;
    state.status = GameStatus.menu;
    notifyListeners();
  }

  void togglePause() {
    if (state.status == GameStatus.playing) {
      state.status = GameStatus.paused;
      notifyListeners();
    } else if (state.status == GameStatus.paused) {
      state.status = GameStatus.playing;
      notifyListeners();
    }
  }

  void pauseIfPlaying() {
    if (state.status == GameStatus.playing) togglePause();
  }

  void setDifficulty(Difficulty d) {
    if (state.difficulty == d) return;
    state.difficulty = d;
    unawaited(_repo.saveDifficulty(d));
    notifyListeners();
  }

  void releaseAllKeys() => _pressed.clear();

  // ------------------------------------------------- Login / natijalar jadvali

  AppUser? get user => _auth.currentUser;

  String get playerName => _auth.currentUser?.username ?? 'GUEST';

  List<GameResult> get topPlayers => _repo.topPlayers();

  List<GameResult> get myResults {
    final u = _auth.currentUser;
    return u == null ? const [] : _repo.resultsOf(u.username);
  }

  /// Xato bo'lsa xabar, muvaffaqiyatli bo'lsa null.
  Future<String?> login(String username, String password) async {
    final error = await _auth.login(username, password);
    if (error != null) return error;
    _onSignedIn();
    return null;
  }

  Future<String?> register(
    String username,
    String password,
    String confirm,
  ) async {
    final error = await _auth.register(username, password, confirm);
    if (error != null) return error;
    _onSignedIn();
    return null;
  }

  void _onSignedIn() {
    state.reset();
    state.hiScore = _repo.hiScoreOf(_auth.currentUser!.username);
    _pressed.clear();
    state.status = GameStatus.menu;
    notifyListeners();
  }

  Future<void> logout() async {
    await _auth.logout();
    state.reset();
    state.hiScore = 0;
    _pressed.clear();
    state.status = GameStatus.login;
    notifyListeners();
  }

  void showLeaderboard() {
    state.items.clear();
    state.particles.clear();
    state.status = GameStatus.leaderboard;
    notifyListeners();
  }

  // ----------------------------------------------------------- Klaviatura

  static bool _isMoveKey(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.arrowLeft ||
      k == LogicalKeyboardKey.arrowRight ||
      k == LogicalKeyboardKey.keyA ||
      k == LogicalKeyboardKey.keyD;

  /// `true` qaytarsa — hodisa ishlatildi (Focus uni "handled" deb belgilaydi).
  bool handleKeyEvent(KeyEvent event) {
    final key = event.logicalKey;

    if (event is KeyUpEvent) {
      _pressed.remove(key);
      return false;
    }

    // Login ekranida klaviatura TextField'larga tegishli: aralashmaymiz.
    if (state.status == GameStatus.login) return false;

    if (state.status == GameStatus.leaderboard) {
      if (event is KeyDownEvent &&
          (key == LogicalKeyboardKey.escape ||
              key == LogicalKeyboardKey.enter ||
              key == LogicalKeyboardKey.numpadEnter)) {
        goToMenu();
        return true;
      }
      return false;
    }

    if (event is KeyDownEvent) {
      _pressed.add(key);

      if (key == LogicalKeyboardKey.keyP || key == LogicalKeyboardKey.escape) {
        if (state.status == GameStatus.playing ||
            state.status == GameStatus.paused) {
          togglePause();
          return true;
        }
        return false;
      }

      if (key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.numpadEnter) {
        switch (state.status) {
          case GameStatus.menu:
          case GameStatus.gameOver:
            startGame();
          case GameStatus.paused:
            togglePause();
          case GameStatus.playing:
          case GameStatus.login:
          case GameStatus.leaderboard:
            break;
        }
        return true;
      }

      // Menyuda chap/o'ng bilan qiyinlik darajasini almashtirish.
      if (state.status == GameStatus.menu) {
        final i = state.difficulty.index;
        if (key == LogicalKeyboardKey.arrowLeft && i > 0) {
          setDifficulty(Difficulty.values[i - 1]);
          return true;
        }
        if (key == LogicalKeyboardKey.arrowRight &&
            i < Difficulty.values.length - 1) {
          setDifficulty(Difficulty.values[i + 1]);
          return true;
        }
      }
    }

    return _isMoveKey(key);
  }

  // ------------------------------------------------------------ Game Loop

  /// Ticker har kadrda chaqiradi. [elapsed] — ticker boshlanganidan beri vaqt.
  void onFrame(Duration elapsed) {
    final previous = _lastElapsed;
    _lastElapsed = elapsed;
    if (previous == null) return;

    // dt (soniya). Monitor 60 Hz yoki 144 Hz bo'lishidan qat'i nazar
    // harakat position += velocity * dt formulasi bilan hisoblanadi.
    final rawDt = (elapsed - previous).inMicroseconds / 1e6;
    final dt = rawDt.clamp(0.0, GameConstants.maxDt).toDouble();

    time += dt;

    if (state.status != GameStatus.paused) {
      _updateStars(dt);
      _updateParticles(dt);
    }

    switch (state.status) {
      case GameStatus.playing:
        _updatePlayer(dt);
        _updateSpawning(dt, ambient: false);
        _updateItems(dt, collide: true);
        if (state.invulnerable > 0) {
          state.invulnerable = max(0.0, state.invulnerable - dt);
        }
      case GameStatus.menu:
      case GameStatus.login:
      case GameStatus.leaderboard:
        // Menyu orqasida bezak uchun sekin tushuvchi obyektlar.
        _updateSpawning(dt, ambient: true);
        _updateItems(dt, collide: false);
      case GameStatus.paused:
      case GameStatus.gameOver:
        break;
    }

    frame.value++;
  }

  void _updatePlayer(double dt) {
    double dir = 0;
    if (_pressed.contains(LogicalKeyboardKey.arrowLeft) ||
        _pressed.contains(LogicalKeyboardKey.keyA)) {
      dir -= 1;
    }
    if (_pressed.contains(LogicalKeyboardKey.arrowRight) ||
        _pressed.contains(LogicalKeyboardKey.keyD)) {
      dir += 1;
    }
    state.playerX = (state.playerX + dir * GameConstants.playerSpeed * dt)
        .clamp(GameConstants.playerRadius,
            state.worldWidth - GameConstants.playerRadius)
        .toDouble();
  }

  void _updateSpawning(double dt, {required bool ambient}) {
    _spawnAccumulator += dt;
    final interval = ambient
        ? 0.9
        : max(0.35, state.difficulty.spawnBase - state.level * 0.08);
    if (_spawnAccumulator >= interval) {
      _spawnAccumulator = 0;
      _spawn(ambient: ambient);
    }
  }

  void _spawn({required bool ambient}) {
    final d = state.difficulty;
    final roll = _rng.nextDouble();
    final ItemType type;
    if (roll < d.meteorChance) {
      type = ItemType.meteor;
    } else if (roll < d.meteorChance + 0.17) {
      type = ItemType.goldCrystal; // noyob
    } else {
      type = ItemType.blueCrystal;
    }

    final isMeteor = type == ItemType.meteor;
    final base = isMeteor ? 220.0 : 175.0;
    final mult = ambient ? 0.35 : state.speedMultiplier;

    state.items.add(
      FallingItem(
        x: 24 + _rng.nextDouble() * (state.worldWidth - 48),
        y: -40,
        radius: isMeteor ? 19 : 14,
        speed: base * mult,
        type: type,
        spin: isMeteor ? (_rng.nextDouble() - 0.5) * 3 : 0,
        seed: _rng.nextDouble() * pi * 2,
      ),
    );
  }

  void _updateItems(double dt, {required bool collide}) {
    final items = state.items;
    for (int i = items.length - 1; i >= 0; i--) {
      final item = items[i];
      item.y += item.speed * dt;
      item.rotation += item.spin * dt;

      if (collide) {
        final dx = item.x - state.playerX;
        final dy = item.y - state.playerY;
        final hit = item.radius + GameConstants.playerRadius;
        final touching = dx * dx + dy * dy <= hit * hit;
        final ignored =
            item.type == ItemType.meteor && state.invulnerable > 0;

        if (touching && !ignored) {
          items.removeAt(i);
          _onCollision(item);
          if (state.status == GameStatus.gameOver) return;
          continue;
        }
      }

      if (item.y - item.radius > state.worldHeight + 40) {
        items.removeAt(i);
      }
    }
  }

  void _onCollision(FallingItem item) {
    switch (item.type) {
      case ItemType.meteor:
        state.lives -= 1;
        state.invulnerable = GameConstants.invulnerableTime;
        _burst(item.x, item.y, AppColors.orange, 22);
        if (state.lives <= 0) {
          state.lives = 0;
          _gameOver();
          return;
        }
      case ItemType.blueCrystal:
        state.score += GameConstants.blueScore;
        state.crystals += 1;
        _burst(item.x, item.y, AppColors.cyan, 12);
      case ItemType.goldCrystal:
        state.score += GameConstants.goldScore;
        state.crystals += 1;
        _burst(item.x, item.y, AppColors.gold, 16);
    }

    final newLevel = state.score ~/ GameConstants.pointsPerLevel + 1;
    if (newLevel > state.level) state.level = newLevel;
    notifyListeners();
  }

  void _gameOver() {
    state.status = GameStatus.gameOver;
    final user = _auth.currentUser;
    if (user != null) {
      unawaited(
        _repo.addResult(
          GameResult(
            username: user.username,
            score: state.score,
            level: state.level,
            crystals: state.crystals,
            difficulty: state.difficulty.label,
            playedAt: DateTime.now(),
          ),
        ),
      );
    }
    if (state.score > state.hiScore) {
      state.hiScore = state.score;
      state.isNewHiScore = true;
      if (user != null) {
        unawaited(_repo.saveHiScore(user.username, state.score));
      }
    }
    notifyListeners();
  }

  // ------------------------------------------------------ Effektlar / fon

  void _initStars() {
    for (int i = 0; i < 90; i++) {
      stars.add(
        Star(
          x: _rng.nextDouble() * state.worldWidth,
          y: _rng.nextDouble() * state.worldHeight,
          radius: 0.4 + _rng.nextDouble() * 1.4,
          speed: 10 + _rng.nextDouble() * 35,
          phase: _rng.nextDouble() * pi * 2,
        ),
      );
    }
  }

  void _updateStars(double dt) {
    for (final s in stars) {
      s.y += s.speed * dt;
      if (s.y > state.worldHeight) {
        s.y = 0;
        s.x = _rng.nextDouble() * state.worldWidth;
      }
    }
  }

  void _burst(double x, double y, Color color, int count) {
    for (int i = 0; i < count; i++) {
      final a = _rng.nextDouble() * pi * 2;
      final sp = 60 + _rng.nextDouble() * 160;
      state.particles.add(
        Particle(
          x: x,
          y: y,
          vx: cos(a) * sp,
          vy: sin(a) * sp,
          life: 0.4 + _rng.nextDouble() * 0.4,
          color: color,
          size: 1.5 + _rng.nextDouble() * 2.5,
        ),
      );
    }
    if (state.particles.length > 300) {
      state.particles.removeRange(0, state.particles.length - 300);
    }
  }

  void _updateParticles(double dt) {
    final list = state.particles;
    for (int i = list.length - 1; i >= 0; i--) {
      final p = list[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.life -= dt;
      if (p.life <= 0) list.removeAt(i);
    }
  }

  @override
  void dispose() {
    frame.dispose();
    super.dispose();
  }
}
