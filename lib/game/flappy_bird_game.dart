import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import '../components/bird.dart';
import '../components/pipe.dart';
import '../components/background.dart';
import '../database/leaderboard_db.dart';

class FlappyBirdGame extends FlameGame with TapCallbacks, HasCollisionDetection {
  late Bird bird;
  late TextComponent scoreText;
  late TextComponent instructionText;
  int score = 0;
  bool isGameOver = false;
  bool hasStarted = false;
  List<Pipe> pipes = [];
  double pipeSpawnTimer = 0;
  final double pipeSpawnInterval = 2.0;
  final LeaderboardDB leaderboard = LeaderboardDB(); // Use singleton instance
  
  // Callback to show game over dialog
  Function(int)? onGameOver;
  String? pendingPlayerName;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Database is automatically initialized via singleton

    // Add background
    final background = Background();
    await add(background);

    // Add bird
    bird = Bird();
    await add(bird);

    // Add score text
    scoreText = TextComponent(
      text: '0',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 48,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(blurRadius: 4, color: Colors.black)],
        ),
      ),
      position: Vector2(size.x / 2, 100),
      anchor: Anchor.center,
    );
    await add(scoreText);

    // Add instruction text
    instructionText = TextComponent(
      text: 'Tap to Start',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 32,
          shadows: [Shadow(blurRadius: 4, color: Colors.black)],
        ),
      ),
      position: Vector2(size.x / 2, size.y / 2),
      anchor: Anchor.center,
    );
    await add(instructionText);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (hasStarted && !isGameOver) {
      // Spawn pipes
      pipeSpawnTimer += dt;
      if (pipeSpawnTimer >= pipeSpawnInterval) {
        spawnPipe();
        pipeSpawnTimer = 0;
      }

      // Check if bird passed pipes
      for (var pipe in pipes) {
        if (!pipe.scored && pipe.position.x + pipe.width < bird.position.x) {
          pipe.scored = true;
          score++;
          scoreText.text = score.toString();
        }
      }

      // Remove off-screen pipes
      pipes.removeWhere((pipe) {
        if (pipe.position.x < -100) {
          pipe.removeFromParent();
          return true;
        }
        return false;
      });
    }
  }

  void spawnPipe() {
    final random = Random();
    final gapY = random.nextDouble() * 300 + 200;
    const gapSize = 140.0;

    final topPipe = Pipe(isTop: true, gapY: gapY, gapSize: gapSize);
    final bottomPipe = Pipe(isTop: false, gapY: gapY, gapSize: gapSize);

    pipes.add(topPipe);
    pipes.add(bottomPipe);
    add(topPipe);
    add(bottomPipe);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!hasStarted && !isGameOver) {
      hasStarted = true;
      instructionText.scale = Vector2.zero();
      bird.flap();
    } else if (!isGameOver) {
      bird.flap();
    }
  }

  void gameOver() {
    isGameOver = true;
    bird.velocity = 0;
    
    // Trigger the game over dialog
    if (onGameOver != null) {
      onGameOver!(score);
    }
  }

  Future<void> saveScoreAndRestart(String playerName) async {
    print('Saving score: $playerName - $score'); // Debug log
    await leaderboard.insertScore(playerName, score);
    restart();
  }

  void restart() {
    score = 0;
    isGameOver = false;
    hasStarted = false;
    pipeSpawnTimer = 0;
    scoreText.text = '0';
    instructionText.scale = Vector2.all(1.0);

    bird.position = Vector2(100, size.y / 2);
    bird.velocity = 0;

    for (var pipe in pipes) {
      pipe.removeFromParent();
    }
    pipes.clear();
  }
}
