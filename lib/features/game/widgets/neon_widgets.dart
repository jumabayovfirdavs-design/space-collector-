import 'package:flutter/material.dart';

import '../../../shared/constants/game_constants.dart';

/// Neon ramkali panel (menyu, pauza, game over uchun).
class NeonPanel extends StatelessWidget {
  const NeonPanel({
    super.key,
    required this.child,
    this.width,
    this.borderColor = AppColors.cyan,
    this.padding = const EdgeInsets.all(22),
  });

  final Widget child;
  final double? width;
  final Color borderColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xEE0E1B45), Color(0xEE081030)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: borderColor.withAlpha(110),
            blurRadius: 22,
            spreadRadius: 1,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Sichqoncha ustiga olib borilganda yonadigan neon tugma.
/// GestureDetector ishlatilgan: klaviatura fokusini o'g'irlamaydi.
class NeonButton extends StatefulWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = AppColors.cyan,
    this.width = 220,
    this.height = 48,
    this.fontSize = 18,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color color;
  final double width;
  final double height;
  final double fontSize;

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    final icon = widget.icon;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: widget.width,
          height: widget.height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                c.withAlpha(_hover ? 110 : 60),
                c.withAlpha(_hover ? 70 : 28),
              ],
            ),
            border: Border.all(color: c, width: 2),
            boxShadow: [
              BoxShadow(
                color: c.withAlpha(_hover ? 160 : 80),
                blurRadius: _hover ? 20 : 12,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: widget.fontSize + 4),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 12345 -> 12,345
String formatNumber(int n) => n.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => ',',
    );

/// Oltin-olovrang gradientli sarlavha matni.
class GoldTitle extends StatelessWidget {
  const GoldTitle(this.text, {super.key, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFD25A), Color(0xFFFF7A1A)],
      ).createShader(bounds),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          height: 0.95,
        ),
      ),
    );
  }
}
