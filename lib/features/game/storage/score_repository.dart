import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_result.dart';
import '../models/game_state.dart';

/// Har bir foydalanuvchining HI-SCORE'i, barcha o'yin natijalari
/// va tanlangan qiyinlik darajasini kompyuter xotirasida saqlaydi.
class ScoreRepository {
  ScoreRepository._(this._prefs) {
    _loadResults();
  }

  static const String _difficultyKey = 'difficulty';
  static const String _resultsKey = 'results';
  static const int _maxResults = 1000;

  final SharedPreferences _prefs;
  final List<GameResult> _results = [];

  static Future<ScoreRepository> create() async {
    return ScoreRepository._(await SharedPreferences.getInstance());
  }

  void _loadResults() {
    final raw = _prefs.getString(_resultsKey);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      for (final e in list) {
        _results.add(GameResult.fromJson(e as Map<String, dynamic>));
      }
    } catch (_) {
      _results.clear();
    }
  }

  // -------------------------------------------------------------- HI-SCORE

  String _hiKey(String username) => 'hi:${username.toLowerCase()}';

  int hiScoreOf(String username) => _prefs.getInt(_hiKey(username)) ?? 0;

  Future<void> saveHiScore(String username, int score) async {
    await _prefs.setInt(_hiKey(username), score);
  }

  // --------------------------------------------------------------- Natijalar

  Future<void> addResult(GameResult result) async {
    _results.add(result);
    if (_results.length > _maxResults) {
      _results.removeRange(0, _results.length - _maxResults);
    }
    await _prefs.setString(
      _resultsKey,
      jsonEncode(_results.map((e) => e.toJson()).toList()),
    );
  }

  /// Har bir o'yinchining eng yaxshi natijasi, ball bo'yicha kamayish tartibida.
  List<GameResult> topPlayers({int limit = 10}) {
    final best = <String, GameResult>{};
    for (final r in _results) {
      final key = r.username.toLowerCase();
      final current = best[key];
      if (current == null || r.score > current.score) best[key] = r;
    }
    final list = best.values.toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return list.take(limit).toList();
  }

  /// Berilgan foydalanuvchining barcha natijalari, eng yangisi birinchi.
  List<GameResult> resultsOf(String username) {
    final key = username.toLowerCase();
    return _results
        .where((r) => r.username.toLowerCase() == key)
        .toList()
        .reversed
        .toList();
  }

  // ---------------------------------------------------------------- Qiyinlik

  Difficulty get difficulty {
    final i = _prefs.getInt(_difficultyKey);
    if (i == null || i < 0 || i >= Difficulty.values.length) {
      return Difficulty.normal;
    }
    return Difficulty.values[i];
  }

  Future<void> saveDifficulty(Difficulty d) async {
    await _prefs.setInt(_difficultyKey, d.index);
  }
}
