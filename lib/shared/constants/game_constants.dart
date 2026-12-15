import 'package:flutter/material.dart';

/// O'yin dunyosi (mantiqiy koordinatalar) va balans sozlamalari.
class GameConstants {
  GameConstants._();

  static const double worldWidth = 800;
  static const double worldHeight = 600;

  static const double playerSpeed = 420;
  static const double playerRadius = 22;
  static const double playerY = worldHeight - 48;

  static const int startLives = 3;
  static const int pointsPerLevel = 150;
  static const int blueScore = 10;
  static const int goldScore = 25;

  /// Meteoritga teggandan keyin kema necha soniya "daxlsiz" bo'ladi.
  static const double invulnerableTime = 1.2;

  /// Maksimal dt (soniya). Oyna siljitilganda / lag bo'lganda sakrab ketmaslik uchun.
  static const double maxDt = 0.05;
}

class AppColors {
  AppColors._();

  static const Color space = Color(0xFF050818);
  static const Color cyan = Color(0xFF35D7FF);
  static const Color blue = Color(0xFF1E88E5);
  static const Color gold = Color(0xFFFFC53D);
  static const Color orange = Color(0xFFFF7A1A);
  static const Color danger = Color(0xFFFF4D3D);
  static const Color text = Color(0xFFE6F3FF);
  static const Color dim = Color(0xFF7FA3C7);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color teal = Color(0xFF14B8A6);
}
