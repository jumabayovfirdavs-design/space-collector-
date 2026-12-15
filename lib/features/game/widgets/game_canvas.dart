import 'dart:math';

import 'package:flutter/material.dart';

import '../../../shared/constants/game_constants.dart';
import '../logic/game_controller.dart';
import '../models/game_entity.dart';

/// 800x600 mantiqiy maydonni CustomPainter bilan chizadi.
/// Faqat controller.state ni o'qiydi, hech qanday mantiq yo'q.
class SpacePainter extends CustomPainter {
  SpacePainter(this.controller) : super(repaint: controller.frame);

  final GameController controller;

  @override
  void paint(Canvas canvas, Size size) {
    _drawBackground(canvas, size);
    _drawStars(canvas);
    for (final item in controller.state.items) {
      switch (item.type) {
        case ItemType.meteor:
          _drawMeteor(canvas, item);
        case ItemType.blueCrystal:
          _drawCrystal(canvas, item, AppColors.cyan, const Color(0xFF0B6FB8));
        case ItemType.goldCrystal:
          _drawCrystal(canvas, item, AppColors.gold, const Color(0xFFB36B00));
      }
    }
    _drawParticles(canvas);
    _drawShip(canvas);
  }

  @override
  bool shouldRepaint(covariant SpacePainter oldDelegate) =>
      oldDelegate.controller != controller;

  // ---------------------------------------------------------------- Fon

  void _drawBackground(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF050818), Color(0xFF0E1440), Color(0xFF241046)],
        ).createShader(rect),
    );

    // Pozitsiyalar oyna o'lchamiga nisbatan (to'liq ekranda ham chiroyli turadi).
    final w = size.width;
    final h = size.height;
    _nebula(canvas, Offset(w * 0.82, h * 0.28), 280, AppColors.teal.withAlpha(60));
    _nebula(canvas, Offset(w * 0.15, h * 0.70), 260, AppColors.purple.withAlpha(60));
    _nebula(canvas, Offset(w * 0.52, h * 0.55), 200, AppColors.blue.withAlpha(35));

    _galaxy(canvas, Offset(w * 0.14, h * 0.38), 70, AppColors.purple, -0.45);
    _galaxy(canvas, Offset(w * 0.88, h * 0.77), 75, AppColors.cyan, -0.35);
  }

  void _nebula(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withAlpha(0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _galaxy(Canvas canvas, Offset pos, double r, Color col, double rot) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(rot);
    canvas.scale(1, 0.4);
    final rect = Rect.fromCircle(center: Offset.zero, radius: r);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withAlpha(230),
            col.withAlpha(170),
            col.withAlpha(0),
          ],
          stops: const [0, 0.18, 1],
        ).createShader(rect),
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = col.withAlpha(120);
    canvas.drawCircle(Offset.zero, r * 0.55, ring);
    ring.color = col.withAlpha(60);
    canvas.drawCircle(Offset.zero, r * 0.8, ring);
    canvas.restore();
  }

  void _drawStars(Canvas canvas) {
    final paint = Paint();
    final t = controller.time;
    for (final s in controller.stars) {
      final tw = 0.5 + 0.5 * sin(t * 2 + s.phase);
      paint.color = Colors.white.withAlpha((90 + 150 * tw).round());
      canvas.drawCircle(Offset(s.x, s.y), s.radius, paint);
    }
  }

  // ------------------------------------------------------------ Obyektlar

  void _drawCrystal(Canvas canvas, FallingItem it, Color main, Color dark) {
    final r = it.radius;

    // Yorug'lik izi (tepaga qarab so'nadi).
    final trail = Rect.fromLTWH(it.x - 3, it.y - r * 1.3 - 70, 6, 70);
    canvas.drawRect(
      trail,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [main.withAlpha(0), main.withAlpha(150)],
        ).createShader(trail),
    );

    // Yaltirash (glow).
    canvas.drawCircle(
      Offset(it.x, it.y),
      r * 1.7,
      Paint()
        ..color = main.withAlpha(70)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    final gem = Path()
      ..moveTo(it.x, it.y - r * 1.35)
      ..lineTo(it.x + r * 0.85, it.y - r * 0.45)
      ..lineTo(it.x + r * 0.85, it.y + r * 0.55)
      ..lineTo(it.x, it.y + r * 1.35)
      ..lineTo(it.x - r * 0.85, it.y + r * 0.55)
      ..lineTo(it.x - r * 0.85, it.y - r * 0.45)
      ..close();

    canvas.drawPath(
      gem,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, main, dark],
        ).createShader(
            Rect.fromCircle(center: Offset(it.x, it.y), radius: r * 1.4)),
    );
    canvas.drawPath(
      gem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withAlpha(200),
    );

    final facet = Path()
      ..moveTo(it.x - r * 0.85, it.y - r * 0.45)
      ..lineTo(it.x, it.y + r * 0.1)
      ..lineTo(it.x + r * 0.85, it.y - r * 0.45)
      ..moveTo(it.x, it.y + r * 0.1)
      ..lineTo(it.x, it.y + r * 1.35);
    canvas.drawPath(
      facet,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withAlpha(110),
    );
  }

  void _drawMeteor(Canvas canvas, FallingItem it) {
    final r = it.radius;
    final flicker = 1 + 0.12 * sin(controller.time * 18 + it.seed);
    final len = r * 3.4 * flicker;

    // Olov izi.
    final flameRect = Rect.fromLTRB(it.x - r, it.y - len, it.x + r, it.y);
    final flame = Path()
      ..moveTo(it.x - r * 0.9, it.y)
      ..quadraticBezierTo(it.x - r * 0.5, it.y - len * 0.6, it.x, it.y - len)
      ..quadraticBezierTo(it.x + r * 0.5, it.y - len * 0.6, it.x + r * 0.9, it.y)
      ..close();
    canvas.drawPath(
      flame,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00FF3B00), Color(0xAAFF7A1A), Color(0xFFFFD25A)],
        ).createShader(flameRect)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // Tosh tanasi.
    canvas.save();
    canvas.translate(it.x, it.y);
    canvas.rotate(it.rotation);

    final spike = Paint()..color = const Color(0xFFB8321A);
    for (int i = 0; i < 8; i++) {
      final a = i * pi / 4;
      final p = Path()
        ..moveTo(cos(a - 0.3) * r * 0.8, sin(a - 0.3) * r * 0.8)
        ..lineTo(cos(a) * r * 1.28, sin(a) * r * 1.28)
        ..lineTo(cos(a + 0.3) * r * 0.8, sin(a + 0.3) * r * 0.8)
        ..close();
      canvas.drawPath(p, spike);
    }

    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFFFF8A4C), Color(0xFFD8401F), Color(0xFF7A1D12)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );

    final crater = Paint()..color = const Color(0x55401008);
    canvas.drawCircle(Offset(-r * 0.3, -r * 0.2), r * 0.22, crater);
    canvas.drawCircle(Offset(r * 0.35, r * 0.1), r * 0.16, crater);
    canvas.drawCircle(Offset(-r * 0.05, r * 0.45), r * 0.14, crater);
    canvas.restore();
  }

  void _drawParticles(Canvas canvas) {
    final paint = Paint();
    for (final p in controller.state.particles) {
      final alpha = (p.life / p.maxLife * 255).round().clamp(0, 255).toInt();
      paint.color = p.color.withAlpha(alpha);
      canvas.drawCircle(Offset(p.x, p.y), p.size, paint);
    }
  }

  // ---------------------------------------------------------------- Kema

  void _drawShip(Canvas canvas) {
    final s = controller.state;

    // Daxlsizlik paytida miltillaydi.
    if (s.invulnerable > 0 && (controller.time * 14).floor().isEven) return;

    final flick = 0.8 + 0.2 * sin(controller.time * 40);

    canvas.save();
    canvas.translate(s.playerX, s.playerY);

    // Glow.
    canvas.drawCircle(
      const Offset(0, 4),
      34,
      Paint()
        ..color = AppColors.cyan.withAlpha(35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Dvigatel alangasi.
    for (final dx in const [-9.0, 9.0]) {
      final len = 24 * flick;
      final rect = Rect.fromLTWH(dx - 5, 20, 10, len);
      final path = Path()
        ..moveTo(dx - 5, 20)
        ..lineTo(dx, 20 + len)
        ..lineTo(dx + 5, 20)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBFF3FF), Color(0xAA35D7FF), Color(0x0035D7FF)],
          ).createShader(rect),
      );
    }

    // Qanotlar.
    final wings = Path()
      ..moveTo(0, -8)
      ..lineTo(30, 18)
      ..lineTo(30, 27)
      ..lineTo(10, 17)
      ..lineTo(-10, 17)
      ..lineTo(-30, 27)
      ..lineTo(-30, 18)
      ..close();
    final wingRect = const Rect.fromLTRB(-30, -8, 30, 27);
    canvas.drawPath(
      wings,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFF7FB3E6)],
        ).createShader(wingRect),
    );
    canvas.drawPath(
      wings,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF2A6FB5),
    );

    // Korpus.
    final body = Path()
      ..moveTo(0, -36)
      ..cubicTo(9, -22, 10, 0, 8, 22)
      ..lineTo(-8, 22)
      ..cubicTo(-10, 0, -9, -22, 0, -36)
      ..close();
    final bodyRect = const Rect.fromLTRB(-10, -36, 10, 22);
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF8FC4F0), Color(0xFFFFFFFF), Color(0xFF8FC4F0)],
        ).createShader(bodyRect),
    );
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF2A6FB5),
    );

    // Kabina.
    final cockpit = Rect.fromCenter(
      center: const Offset(0, -8),
      width: 12,
      height: 22,
    );
    canvas.drawOval(cockpit, Paint()..color = const Color(0xFF1E6FD0));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-1.5, -12), width: 4, height: 9),
      Paint()..color = Colors.white.withAlpha(140),
    );

    canvas.restore();
  }
}

/// 800x600 o'lchamli CustomPaint.
class GameCanvas extends StatelessWidget {
  const GameCanvas({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: const Size(GameConstants.worldWidth, GameConstants.worldHeight),
        painter: SpacePainter(controller),
      ),
    );
  }
}
