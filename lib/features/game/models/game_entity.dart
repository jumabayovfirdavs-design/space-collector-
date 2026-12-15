import 'dart:ui';

enum ItemType { blueCrystal, goldCrystal, meteor }

/// Yuqoridan tushayotgan obyekt (kristal yoki meteorit).
class FallingItem {
  FallingItem({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.type,
    this.spin = 0,
    this.seed = 0,
  });

  double x;
  double y;
  final double radius;
  final double speed; // piksel / sekund
  final ItemType type;
  final double spin; // radian / sekund (meteorit aylanishi)
  final double seed; // olov "miltillashi" uchun tasodifiy faza
  double rotation = 0;
}

/// Orqa fon yulduzi.
class Star {
  Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.phase,
  });

  double x;
  double y;
  final double radius;
  final double speed;
  final double phase;
}

/// Portlash / yig'ish effektidagi zarracha.
class Particle {
  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required double life,
    required this.color,
    required this.size,
  })  : life = life,
        maxLife = life;

  double x;
  double y;
  final double vx;
  final double vy;
  double life;
  final double maxLife;
  final Color color;
  final double size;
}
