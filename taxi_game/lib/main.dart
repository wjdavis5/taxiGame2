import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game/taxi_game.dart';
import 'game/ui/hud.dart';
import 'game/ui/game_over_menu.dart';

void main() {
  runApp(const TaxiGameApp());
}

class TaxiGameApp extends StatelessWidget {
  const TaxiGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taxi Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.yellow),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final TaxiGame game;

  @override
  void initState() {
    super.initState();
    game = TaxiGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget(
        game: game,
        overlayBuilderMap: {
          'hud': (context, game) {
            return GameHud(game: game as TaxiGame);
          },
          'gameOver': (context, game) {
            return GameOverMenu(game: game as TaxiGame);
          },
        },
        initialActiveOverlays: const ['hud'],
      ),
    );
  }
}
