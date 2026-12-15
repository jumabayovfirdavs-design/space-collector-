import 'package:flutter/material.dart';

import '../../../shared/constants/game_constants.dart';
import '../logic/game_controller.dart';
import '../models/game_result.dart';
import 'neon_widgets.dart';

/// Natijalar jadvali: eng yaxshi o'yinchilar va mening natijalarim.
class LeaderboardPanel extends StatefulWidget {
  const LeaderboardPanel({super.key, required this.controller});

  final GameController controller;

  @override
  State<LeaderboardPanel> createState() => _LeaderboardPanelState();
}

class _LeaderboardPanelState extends State<LeaderboardPanel> {
  static const int _maxRows = 10;
  static const double _rowHeight = 28;

  bool _mine = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final rows = _mine ? c.myResults : c.topPlayers;
    final shown = rows.take(_maxRows).toList();
    final me = c.playerName.toLowerCase();

    final subtitle = _mine
        ? 'PLAYER: ${c.playerName}   |   GAMES: ${rows.length}   |   BEST: ${formatNumber(c.state.hiScore)}'
        : 'BEST RESULT OF EACH PLAYER';

    return Center(
      child: NeonPanel(
        width: 620,
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GoldTitle('LEADERBOARD', fontSize: 34),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _TabChip(
                  label: 'TOP PLAYERS',
                  selected: !_mine,
                  onTap: () => setState(() => _mine = false),
                ),
                const SizedBox(width: 10),
                _TabChip(
                  label: 'MY RESULTS',
                  selected: _mine,
                  onTap: () => setState(() => _mine = true),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 18,
              child: Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.dim,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 6),
            const _HeaderRow(),
            SizedBox(
              height: _rowHeight * _maxRows,
              child: shown.isEmpty
                  ? const Center(
                      child: Text(
                        'NO RESULTS YET — PLAY A GAME!',
                        style: TextStyle(
                          color: AppColors.dim,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        for (int i = 0; i < shown.length; i++)
                          _ResultRow(
                            rank: i + 1,
                            result: shown[i],
                            highlight: shown[i].username.toLowerCase() == me,
                            height: _rowHeight,
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 12),
            NeonButton(
              label: 'BACK',
              icon: Icons.arrow_back,
              width: 200,
              onTap: c.goToMenu,
            ),
          ],
        ),
      ),
    );
  }
}

// Ustun kengliklari (Header va qatorlarda bir xil bo'lishi kerak).
const double _wRank = 40;
const double _wScore = 84;
const double _wLevel = 58;
const double _wMode = 82;
const double _wDate = 92;

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppColors.cyan,
      fontSize: 11.5,
      fontWeight: FontWeight.w800,
      letterSpacing: 1,
    );
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.cyan.withAlpha(120)),
        ),
      ),
      child: const Row(
        children: [
          SizedBox(width: _wRank, child: Text('#', style: style)),
          Expanded(child: Text('PLAYER', style: style)),
          SizedBox(width: _wScore, child: Text('SCORE', style: style)),
          SizedBox(width: _wLevel, child: Text('LEVEL', style: style)),
          SizedBox(width: _wMode, child: Text('MODE', style: style)),
          SizedBox(width: _wDate, child: Text('DATE', style: style)),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.rank,
    required this.result,
    required this.highlight,
    required this.height,
  });

  final int rank;
  final GameResult result;
  final bool highlight;
  final double height;

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final rankColor = switch (rank) {
      1 => AppColors.gold,
      2 => const Color(0xFFC9D6E2),
      3 => const Color(0xFFD98E55),
      _ => AppColors.dim,
    };
    final d = result.playedAt;
    final date = '${_two(d.day)}.${_two(d.month)}.${d.year}';

    TextStyle cell(Color color, {FontWeight w = FontWeight.w600}) =>
        TextStyle(color: color, fontSize: 13.5, fontWeight: w);

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.gold.withAlpha(36)
            : (rank.isEven ? AppColors.cyan.withAlpha(14) : null),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _wRank,
            child: Text('$rank', style: cell(rankColor, w: FontWeight.w900)),
          ),
          Expanded(
            child: Text(
              result.username,
              overflow: TextOverflow.ellipsis,
              style: cell(
                highlight ? AppColors.gold : AppColors.text,
                w: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(
            width: _wScore,
            child: Text(
              formatNumber(result.score),
              style: cell(AppColors.gold, w: FontWeight.w800),
            ),
          ),
          SizedBox(
            width: _wLevel,
            child: Text('${result.level}', style: cell(AppColors.text)),
          ),
          SizedBox(
            width: _wMode,
            child: Text(result.difficulty, style: cell(AppColors.dim)),
          ),
          SizedBox(
            width: _wDate,
            child: Text(date, style: cell(AppColors.dim)),
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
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
          width: 150,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            color: selected ? AppColors.cyan.withAlpha(60) : Colors.transparent,
            border: Border.all(
              color: selected ? AppColors.cyan : AppColors.dim.withAlpha(140),
              width: selected ? 2 : 1.2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.dim,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
