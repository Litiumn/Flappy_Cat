import 'package:flame/components.dart';
import '../game/flappy_bird_game.dart';

class Background extends SpriteComponent with HasGameReference<FlappyBirdGame> {
  Background() : super(anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = await game.loadSprite('bg.png');
    size = game.size;
    position = Vector2.zero();
    priority = 0; // Behind everything
  }
}

class Ground extends SpriteComponent with HasGameReference<FlappyBirdGame> {
  final double scrollSpeed = 150;

  Ground() : super(anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = await game.loadSprite('ground.png');
    
    // Position at bottom of screen
    size = Vector2(game.size.x * 2, 112);
    position = Vector2(0, game.size.y - 112);
    priority = 100; // On top of pipes
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (game.hasStarted && !game.isGameOver) {
      position.x -= scrollSpeed * dt;
      
      // Reset position for infinite scroll
      if (position.x <= -game.size.x) {
        position.x = 0;
      }
    }
  }
}