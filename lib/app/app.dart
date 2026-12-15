import 'package:flutter/material.dart';

import '../features/game/logic/game_controller.dart';
import '../features/game/storage/auth_repository.dart';
import '../features/game/storage/score_repository.dart';
import '../features/game/widgets/game_screen.dart';
import '../shared/constants/game_constants.dart';

class SpaceCollectorApp extends StatefulWidget {
  const SpaceCollectorApp({super.key, required this.scores, required this.auth});

  final ScoreRepository scores;
  final AuthRepository auth;

  @override
  State<SpaceCollectorApp> createState() => _SpaceCollectorAppState();
}

class _SpaceCollectorAppState extends State<SpaceCollectorApp> {
  late final GameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      repository: widget.scores,
      auth: widget.auth,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Space Collector - Flutter Desktop Edition',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.space,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.cyan,
          brightness: Brightness.dark,
        ),
      ),
      home: GameScreen(controller: _controller),
    );
  }
}
