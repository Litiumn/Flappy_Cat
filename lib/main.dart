import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game/flappy_bird_game.dart';
import 'screens/game_over_dialog.dart';
import 'screens/leaderboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flappy Bird Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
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
  late FlappyBirdGame game;
  String? pendingPlayerName;

  @override
  void initState() {
    super.initState();
    game = FlappyBirdGame();
    
    // Set up game over callback
    game.onGameOver = (int score) {
      _showGameOverDialog(score);
    };
  }

  void _showGameOverDialog(int score) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return GameOverDialog(
          score: score,
          onSubmit: () {
            // Dialog already closed, name submitted
          },
          onNameSubmitted: (String name) {
            pendingPlayerName = name;
            game.saveScoreAndRestart(name);
            
            // Navigate to leaderboard after a short delay
            Future.delayed(const Duration(milliseconds: 500), () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const LeaderboardScreen(),
                ),
              );
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: game),
          
          // Leaderboard button in top right
          Positioned(
            top: 40,
            right: 16,
            child: FloatingActionButton(
              mini: true,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const LeaderboardScreen(),
                  ),
                );
              },
              child: const Icon(Icons.leaderboard),
            ),
          ),
        ],
      ),
    );
  }
}
