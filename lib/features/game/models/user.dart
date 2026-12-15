/// Ro'yxatdan o'tgan foydalanuvchi. Parol hech qachon ochiq saqlanmaydi:
/// faqat tuzlangan (salt) SHA-256 hash.
class AppUser {
  AppUser({
    required this.username,
    required this.salt,
    required this.passwordHash,
    required this.createdAt,
  });

  final String username;
  final String salt;
  final String passwordHash;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'username': username,
        'salt': salt,
        'hash': passwordHash,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        username: json['username'] as String,
        salt: json['salt'] as String,
        passwordHash: json['hash'] as String,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      );
}
