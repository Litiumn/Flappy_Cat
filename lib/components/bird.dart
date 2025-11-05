import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../game/flappy_bird_game.dart';
import 'pipe.dart';

class Bird extends SpriteComponent with HasGameReference<FlappyBirdGame>, CollisionCallbacks {
  double velocity = 0;
  final double gravity = 980;
  final double flapStrength = -350;

  Bird() : super(size: Vector2(50, 50), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = await game.loadSprite('sprite001.png');
    position = Vector2(100, game.size.y / 2);
    
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (game.hasStarted && !game.isGameOver) {
      velocity += gravity * dt;
      position.y += velocity * dt;

      // Rotate bird based on velocity
      angle = (velocity / 500).clamp(-0.5, 0.5);

      // Check bounds
      if (position.y > game.size.y - 25 || position.y < 25) {
        game.gameOver();
      }
    } else {
      angle = 0;
    }
  }

  void flap() {
    if (!game.isGameOver) {
      velocity = flapStrength;
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Pipe && !game.isGameOver) {
      game.gameOver();
    }
  }
}