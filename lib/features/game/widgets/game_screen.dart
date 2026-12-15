import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../shared/constants/game_constants.dart';
import '../logic/game_controller.dart';
import '../models/game_state.dart';
import 'auth_panel.dart';
import 'game_canvas.dart';
import 'hud_overlay.dart';
import 'leaderboard_panel.dart';

/// Ticker (game loop) + klaviatura fokusi + Stack joylashuvi.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.controller});

  final GameController controller;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  final FocusNode _focus = FocusNode(debugLabel: 'GameFocus');

  GameController get _c => widget.controller;
  late GameStatus _lastStatus;

  /// Login ekranidan chiqqanda TextField yo'qoladi va fokus yo'qoladi;
  /// o'yin klaviaturasi ishlashi uchun fokusni qaytarib olamiz.
  void _onControllerChanged() {
    final status = _c.state.status;
    if (status == _lastStatus) return;
    _lastStatus = status;
    if (status != GameStatus.login) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lastStatus = _c.state.status;
    _c.addListener(_onControllerChanged);
    _ticker = createTicker(_c.onFrame)..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_c.state.status != GameStatus.login) _focus.requestFocus();
    } else {
      // Oyna fokusni yo'qotsa: tugmalar "yopishib qolmasin" va o'yin pauzaga tushsin.
      _c.releaseAllKeys();
      _c.pauseIfPlaying();
    }
  }

  @override
  void dispose() {
    _c.removeListener(_onControllerChanged);
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.space,
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: (node, event) =>
            _c.handleKeyEvent(event) ? KeyEventResult.handled : KeyEventResult.ignored,
        onFocusChange: (hasFocus) {
          if (!hasFocus) _c.releaseAllKeys();
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          // Sichqoncha bilan bosilganda fokus qaytib o'yin oynasiga tushadi.
          onTapDown: (_) {
            // Login ekranida fokus TextField'larda qolishi kerak.
            if (_c.state.status != GameStatus.login) _focus.requestFocus();
          },
          // Responsive: dunya kamida 800x600, oyna proporsiyasiga qarab bir tomoni
          // kengayadi va butun oynani to'ldiradi (qora chiziqlar yo'q).
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) {
                return const SizedBox.shrink();
              }
              final scale = min(
                w / GameConstants.worldWidth,
                h / GameConstants.worldHeight,
              );
              final worldW = w / scale;
              final worldH = h / scale;
              _c.setWorldSize(worldW, worldH);

              return SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.fill, // worldW/worldH = w/h, shuning uchun bir xil masshtab
                  child: SizedBox(
                    width: worldW,
                    height: worldH,
                    child: ClipRect(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          GameCanvas(controller: _c),
                          ListenableBuilder(
                            listenable: _c,
                            builder: (context, _) => _buildOverlay(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay() {
    final status = _c.state.status;
    final inGame = status == GameStatus.playing ||
        status == GameStatus.paused ||
        status == GameStatus.gameOver;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (inGame) HudBar(key: const ValueKey('hud'), controller: _c),
        if (status == GameStatus.paused || status == GameStatus.gameOver)
          const Positioned.fill(
            key: ValueKey('scrim'),
            child: ColoredBox(color: Color(0x99000000)),
          ),
        if (status == GameStatus.login)
          AuthPanel(key: const ValueKey('auth'), controller: _c),
        if (status == GameStatus.menu)
          MenuPanel(key: const ValueKey('menu'), controller: _c),
        if (status == GameStatus.leaderboard)
          LeaderboardPanel(key: const ValueKey('board'), controller: _c),
        if (status == GameStatus.paused)
          PauseOverlay(key: const ValueKey('pause'), controller: _c),
        if (status == GameStatus.gameOver)
          GameOverPanel(key: const ValueKey('over'), controller: _c),
      ],
    );
  }
}
