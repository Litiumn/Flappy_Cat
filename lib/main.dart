import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'package:sqflite/sqflite.dart';
import 'game/flappy_bird_game.dart';
import 'screens/game_over_dialog.dart';
import 'screens/leaderboard_screen.dart';

void main() async {
  // CRITICAL: Initialize Flutter bindings first
  WidgetsFlutterBinding.ensureInitialized();
  
  print('🚀 Starting Flappy Bird Clone...');
  
  // Initialize sqflite for mobile
  try {
    // Test database initialization
    final databasesPath = await getDatabasesPath();
    print('✅ Database path initialized: $databasesPath');
  } catch (e) {
    print('❌ Error initializing database path: $e');
  }
  
  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  print('✅ App initialization complete');
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flappy Bird Clone',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: false,
      ),
      home: const GameScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final FlappyBirdGame _game;

  @override
  void initState() {
    super.initState();
    print('🎮 Initializing game screen...');
    _game = FlappyBirdGame();
    _game.onGameOver = _showGameOverDialog;
  }

  void _showGameOverDialog(int score) {
    print('💀 Showing game over dialog with score: $score');
    
    // Small delay to ensure the game state is properly set
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => GameOverDialog(
            score: score,
            onSubmit: () {
              print('✅ Dialog submitted');
            },
            onNameSubmitted: (name) {
              print('📝 Name submitted: $name');
              _game.saveScoreAndRestart(name);
            },
          ),
        );
      }
    });
  }

  void _showLeaderboard() {
    print('🏆 Opening leaderboard...');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LeaderboardScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: _game),
          // Leaderboard button
          Positioned(
            top: 50,
            right: 16,
            child: GestureDetector(
              onTap: _showLeaderboard,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFDEB887),
                  border: Border.all(color: Colors.black, width: 3),
                ),
                child: const Icon(
                  Icons.leaderboard,
                  size: 32,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    print('🛑 Disposing game screen...');
    super.dispose();
  }
}