import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import '../components/bird.dart';
import '../components/pipe.dart';
import '../components/background.dart';
import '../database/leaderboard_db.dart';

class FlappyBirdGame extends FlameGame
    with TapCallbacks, HasCollisionDetection {
  late Bird bird;
  late TextComponent scoreText;
  late TextComponent instructionText;
  late Ground ground;
  int score = 0;
  bool isGameOver = false;
  bool hasStarted = false;
  List<Pipe> pipes = [];
  double pipeSpawnTimer = 0;
  final LeaderboardDB leaderboard = LeaderboardDB();

  // Callbacks for UI overlay
  Function(int)? onGameOver;
  String? pendingPlayerName;

  // === PIPE & GAME TUNING ===
  static const double baseGapSize = 180.0; // default gap
  static const double minGapSize = 110.0; // tightest possible
  static const double groundLevel = 112.0;

  // Dynamic pipe spawn interval — slightly shorter per score increase
  double get currentPipeSpawnInterval =>
      (2.2 - score * 0.05).clamp(1.2, 2.2);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // DEBUGMODE TO SHOW HITBOXES
    // debugMode = true; 
    print('🎮 Loading Flappy Bird game...');

    await add(Background());

    bird = Bird();
    await add(bird);

    ground = Ground();
    await add(ground);

    scoreText = TextComponent(
      text: '0',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 48,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
          shadows: [
            Shadow(blurRadius: 0, color: Colors.black, offset: Offset(3, 3)),
          ],
        ),
      ),
      position: Vector2(size.x / 2, 100),
      anchor: Anchor.center,
      priority: 200,
    );
    await add(scoreText);

    instructionText = TextComponent(
      text: 'TAP TO START',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
          letterSpacing: 2,
          shadows: [
            Shadow(blurRadius: 0, color: Colors.black, offset: Offset(2, 2)),
          ],
        ),
      ),
      position: Vector2(size.x / 2, size.y / 2 + 50),
      anchor: Anchor.center,
      priority: 200,
    );
    await add(instructionText);

    print('✅ Game loaded successfully');
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (hasStarted && !isGameOver) {
      // Pipe spawner
      pipeSpawnTimer += dt;
      if (pipeSpawnTimer >= currentPipeSpawnInterval) {
        spawnPipe();
        pipeSpawnTimer = 0;
      }

      // Remove off-screen pipes
      pipes.removeWhere((pipe) {
        if (pipe.position.x < -150) {
          pipe.removeFromParent();
          return true;
        }
        return false;
      });

      // Scoring
      for (final pipe in pipes) {
        if (!pipe.scored && !pipe.isTop && hasStarted) {
          // Only score pipes that are actually on-screen
          if (pipe.position.x + pipe.size.x / 2 > 0 &&
              pipe.position.x + pipe.size.x / 2 < bird.position.x - bird.size.x / 2) {
            pipe.scored = true;
            addScore();
            print('🏆 Score: $score');
          }
        }
      }

    }
  }
  
  void spawnPipe() {
    final random = Random();
    const double groundLevel = 112.0;

    // Gap size (adjusted for game feel)
    final double gapSize = (150.0 - score * 2.0).clamp(110.0, 150.0);

    // Vertical range for gap center
    final double minGapY = gapSize / 2 + 140;
    final double maxGapY = size.y - groundLevel - gapSize / 2 - 140;
    final double gapY = minGapY + random.nextDouble() * (maxGapY - minGapY);

    print('🎲 Spawning pipes at gapY: $gapY (gapSize: $gapSize)');

    // Create pipes
    final topPipe = Pipe(isTop: true, gapY: gapY, gapSize: gapSize);
    final bottomPipe = Pipe(isTop: false, gapY: gapY, gapSize: gapSize);

    // ✅ Add to game BEFORE adding to list
    add(topPipe);
    add(bottomPipe);

    // ✅ Only add to pipes list after they exist in the game
    pipes.add(topPipe);
    pipes.add(bottomPipe);
  }

  void addScore() {
    score++;
    scoreText.text = score.toString();
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!hasStarted && !isGameOver) {
      hasStarted = true;
      instructionText.scale = Vector2.zero();
      bird.flap();
      print('🎮 Game started!');
    } else if (!isGameOver) {
      bird.flap();
    }
  }

  void gameOver() {
    if (isGameOver) return;
    isGameOver = true;
    bird.velocity = 0;
    print('💀 Game Over! Final Score: $score');

    if (onGameOver != null) {
      onGameOver!(score);
    }
  }

  Future<void> saveScoreAndRestart(String playerName) async {
    try {
      print('💾 Saving score...');
      await leaderboard.insertScore(playerName, score);
      print('✅ Score saved successfully!');
      await Future.delayed(const Duration(milliseconds: 300));
      restart();
    } catch (e, stackTrace) {
      print('❌ Error saving score: $e');
      print(stackTrace);
      restart();
    }
  }

  void restart() {
    print('🔄 Restarting game...');
    score = 0;
    isGameOver = false;
    hasStarted = false;
    pipeSpawnTimer = 0;
    scoreText.text = '0';
    instructionText.scale = Vector2.all(1.0);

    bird.position = Vector2(100, size.y / 2);
    bird.velocity = 0;
    bird.angle = 0;

    for (var pipe in pipes) {
      pipe.removeFromParent();
    }
    pipes.clear();

    ground.position.x = 0;

    print('✅ Game restarted');
  }
}
