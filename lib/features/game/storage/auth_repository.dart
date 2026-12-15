import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

/// Lokal ro'yxatdan o'tish / kirish. Ma'lumotlar shu kompyuterda saqlanadi
/// (server yo'q). Parollar tuzlangan SHA-256 hash ko'rinishida.
class AuthRepository {
  AuthRepository._(this._prefs) {
    _load();
  }

  static const String _usersKey = 'users';
  static const String _currentKey = 'current_user';
  static final RegExp _nameRe = RegExp(r'^[A-Za-z0-9_]{3,12}$');

  final SharedPreferences _prefs;
  final Map<String, AppUser> _users = {};

  /// Hozir tizimga kirgan foydalanuvchi (null — kirilmagan).
  AppUser? currentUser;

  static Future<AuthRepository> create() async {
    return AuthRepository._(await SharedPreferences.getInstance());
  }

  void _load() {
    final raw = _prefs.getString(_usersKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        map.forEach((key, value) {
          _users[key] = AppUser.fromJson(value as Map<String, dynamic>);
        });
      } catch (_) {
        _users.clear();
      }
    }
    final current = _prefs.getString(_currentKey);
    if (current != null) currentUser = _users[current];
  }

  Future<void> _saveUsers() async {
    final data = _users.map((k, v) => MapEntry(k, v.toJson()));
    await _prefs.setString(_usersKey, jsonEncode(data));
  }

  String _newSalt() {
    final rng = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => rng.nextInt(256)));
  }

  String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  /// Xato bo'lsa xabar qaytaradi, muvaffaqiyatli bo'lsa null.
  Future<String?> register(
    String username,
    String password,
    String confirm,
  ) async {
    final name = username.trim();
    if (!_nameRe.hasMatch(name)) {
      return 'Username: 3-12 letters, digits or _';
    }
    if (password.length < 4) {
      return 'Password must be at least 4 characters';
    }
    if (password != confirm) {
      return 'Passwords do not match';
    }
    final key = name.toLowerCase();
    if (_users.containsKey(key)) {
      return 'This username is already taken';
    }

    final salt = _newSalt();
    final user = AppUser(
      username: name,
      salt: salt,
      passwordHash: _hash(salt, password),
      createdAt: DateTime.now(),
    );
    _users[key] = user;
    currentUser = user;
    await _saveUsers();
    await _prefs.setString(_currentKey, key);
    return null;
  }

  Future<String?> login(String username, String password) async {
    final key = username.trim().toLowerCase();
    if (key.isEmpty || password.isEmpty) {
      return 'Enter username and password';
    }
    final user = _users[key];
    if (user == null || user.passwordHash != _hash(user.salt, password)) {
      return 'Wrong username or password';
    }
    currentUser = user;
    await _prefs.setString(_currentKey, key);
    return null;
  }

  Future<void> logout() async {
    currentUser = null;
    await _prefs.remove(_currentKey);
  }
}
