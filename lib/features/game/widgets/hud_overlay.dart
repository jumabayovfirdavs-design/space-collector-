import 'package:flutter/material.dart';

import '../../../shared/constants/game_constants.dart';
import '../logic/game_controller.dart';
import '../models/game_state.dart';
import 'neon_widgets.dart';

// ============================================================ HUD paneli

class HudBar extends StatelessWidget {
  const HudBar({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    return Positioned(
      left: 14,
      right: 14,
      top: 10,
      height: 66,
      child: Row(
        children: [
          Expanded(
            child: _HudPanel(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ScoreLine(
                  icon: Icons.emoji_events,
                  label: 'SCORE: ',
                  value: formatNumber(s.score),
                  big: true,
                ),
                _ScoreLine(
                  label: 'HI-SCORE: ',
                  value: formatNumber(s.hiScore),
                  valueColor: AppColors.text,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 220,
            child: _HudPanel(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const GoldTitle('SPACE COLLECTOR', fontSize: 19),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person,
                        size: 15,
                        color: AppColors.cyan,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        controller.playerName.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        '  •  LEVEL ${s.level}',
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _HudPanel(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'LIVES: ',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    for (int i = 0; i < GameConstants.startLives; i++)
                      Padding(
                        padding: const EdgeInsets.only(left: 2),
                        child: Icon(
                          i < s.lives ? Icons.favorite : Icons.heart_broken,
                          size: 22,
                          color: i < s.lives
                              ? const Color(0xFFFF4D5E)
                              : AppColors.dim.withAlpha(120),
                        ),
                      ),
                  ],
                ),
                Text(
                  'SPEED: ${s.speedMultiplier.toStringAsFixed(1)}x',
                  style: const TextStyle(
                    color: AppColors.dim,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HudPanel extends StatelessWidget {
  const _HudPanel({required this.children, required this.crossAxisAlignment});

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Color(0xCC0E1B45), Color(0xCC081030)],
        ),
        border: Border.all(color: AppColors.cyan.withAlpha(150), width: 1.5),
        boxShadow: [
          BoxShadow(color: AppColors.cyan.withAlpha(50), blurRadius: 10),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: crossAxisAlignment,
        children: children,
      ),
    );
  }
}

class _ScoreLine extends StatelessWidget {
  const _ScoreLine({
    required this.label,
    required this.value,
    this.icon,
    this.big = false,
    this.valueColor = AppColors.gold,
  });

  final String label;
  final String value;
  final IconData? icon;
  final bool big;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final size = big ? 18.0 : 14.0;
    final icon = this.icon;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.gold, size: size + 2),
          const SizedBox(width: 6),
        ],
        Text(
          label,
          style: TextStyle(
            color: big ? AppColors.text : AppColors.dim,
            fontSize: size,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: size,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

// ========================================================== Bosh menyu

class MenuPanel extends StatelessWidget {
  const MenuPanel({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    return Center(
      child: NeonPanel(
        width: 470,
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GoldTitle('SPACE\nCOLLECTOR', fontSize: 42),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person, color: AppColors.cyan, size: 18),
                const SizedBox(width: 6),
                Text(
                  controller.playerName,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 14),
                _TextLink(label: 'LOGOUT', onTap: controller.logout),
              ],
            ),
            const SizedBox(height: 10),
            _HiScoreChip(value: s.hiScore),
            const SizedBox(height: 12),
            NeonButton(
              label: 'START GAME',
              width: 290,
              height: 54,
              fontSize: 22,
              onTap: controller.startGame,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final d in Difficulty.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: _DifficultyChip(
                      label: d.label,
                      selected: d == s.difficulty,
                      onTap: () => controller.setDifficulty(d),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            NeonButton(
              label: 'LEADERBOARD',
              icon: Icons.leaderboard,
              width: 290,
              height: 40,
              fontSize: 15,
              color: AppColors.purple,
              onTap: controller.showLeaderboard,
            ),
            const SizedBox(height: 12),
            const Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                _KeyCap('A'),
                _KeyCap('D'),
                _Hint('/'),
                _KeyCap('←'),
                _KeyCap('→'),
                _Hint('MOVE SHIP'),
                SizedBox(width: 10),
                _KeyCap('P'),
                _Hint('PAUSE'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'PRESS ENTER TO START  •  FLUTTER DESKTOP v1.0.0',
              style: TextStyle(
                color: AppColors.dim.withAlpha(200),
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextLink extends StatelessWidget {
  const _TextLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.dim,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.dim,
          ),
        ),
      ),
    );
  }
}

class _HiScoreChip extends StatelessWidget {
  const _HiScoreChip({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.cyan.withAlpha(25),
        border: Border.all(color: AppColors.cyan.withAlpha(170)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events, color: AppColors.gold, size: 22),
          const SizedBox(width: 8),
          const Text(
            'HI-SCORE: ',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            formatNumber(value),
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 104,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: selected ? AppColors.cyan.withAlpha(60) : Colors.transparent,
            border: Border.all(
              color: selected ? AppColors.cyan : AppColors.dim.withAlpha(140),
              width: selected ? 2 : 1.2,
            ),
            boxShadow: selected
                ? [BoxShadow(color: AppColors.cyan.withAlpha(110), blurRadius: 12)]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.dim,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  const _KeyCap(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: AppColors.cyan.withAlpha(30),
        border: Border.all(color: AppColors.cyan.withAlpha(150)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.text,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.text,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }
}

// ================================================================ Pauza

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: NeonPanel(
        width: 340,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'PAUSED',
              style: TextStyle(
                color: AppColors.cyan,
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 18),
            NeonButton(
              label: 'RESUME',
              icon: Icons.play_arrow,
              width: 260,
              color: AppColors.gold,
              onTap: controller.togglePause,
            ),
            const SizedBox(height: 12),
            NeonButton(
              label: 'RESTART',
              icon: Icons.refresh,
              width: 260,
              onTap: controller.startGame,
            ),
            const SizedBox(height: 12),
            NeonButton(
              label: 'MAIN MENU',
              icon: Icons.home,
              width: 260,
              color: AppColors.danger,
              onTap: controller.goToMenu,
            ),
            const SizedBox(height: 12),
            Text(
              'P / ESC — RESUME',
              style: TextStyle(
                color: AppColors.dim.withAlpha(200),
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================ Game Over

class GameOverPanel extends StatelessWidget {
  const GameOverPanel({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    return Center(
      child: NeonPanel(
        width: 500,
        borderColor: AppColors.danger,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'GAME OVER',
              style: TextStyle(
                color: Color(0xFFFF5B45),
                fontSize: 40,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'PLAYER: ${controller.playerName}',
              style: const TextStyle(
                color: AppColors.cyan,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events, color: AppColors.gold, size: 32),
                const SizedBox(width: 10),
                const Text(
                  'FINAL SCORE: ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  formatNumber(s.score),
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (s.isNewHiScore) ...[
              const SizedBox(height: 8),
              const Text(
                '★ NEW HI-SCORE! ★',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              'LEVEL REACHED: ${s.level}   |   CRYSTALS COLLECTED: ${s.crystals}',
              style: const TextStyle(
                color: AppColors.dim,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NeonButton(
                  label: 'PLAY AGAIN',
                  icon: Icons.refresh,
                  width: 200,
                  color: AppColors.gold,
                  onTap: controller.startGame,
                ),
                const SizedBox(width: 16),
                NeonButton(
                  label: 'MAIN MENU',
                  icon: Icons.home,
                  width: 200,
                  onTap: controller.goToMenu,
                ),
              ],
            ),
            const SizedBox(height: 12),
            NeonButton(
              label: 'LEADERBOARD',
              icon: Icons.leaderboard,
              width: 416,
              height: 40,
              fontSize: 15,
              color: AppColors.purple,
              onTap: controller.showLeaderboard,
            ),
            const SizedBox(height: 10),
            Text(
              'PRESS ENTER TO PLAY AGAIN',
              style: TextStyle(
                color: AppColors.dim.withAlpha(200),
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
