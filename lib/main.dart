import 'package:flutter/material.dart';

import 'app/app.dart';
import 'features/game/storage/auth_repository.dart';
import 'features/game/storage/score_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final scores = await ScoreRepository.create();
  final auth = await AuthRepository.create();
  runApp(SpaceCollectorApp(scores: scores, auth: auth));
}
