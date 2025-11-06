import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../game/flappy_bird_game.dart';
import 'pipe.dart';

class Bird extends SpriteAnimationComponent with HasGameReference<FlappyBirdGame>, CollisionCallbacks {
  double velocity = 0;
  final double gravity = 900.0;
  final double flapStrength = -330.0;
  final double groundLevel = 112;

  // Bird size (kept as your provided baseline)
  Bird() : super(size: Vector2(60, 54), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final sprite1 = await game.loadSprite('sprite001.png');
    final sprite2 = await game.loadSprite('sprite002.png');

    animation = SpriteAnimation.spriteList(
      [sprite1, sprite2],
      stepTime: 0.3,
    );

    position = Vector2(100, game.size.y / 2);
    size = Vector2(60, 54); // your bird size
    anchor = Anchor.center;
    priority = 50;

    // ✅ Correct hitbox matching visible sprite
    add(RectangleHitbox(
      size: size * 0.8,
      position: Vector2(size.x * 0.10, size.y * 0.10),
      collisionType: CollisionType.active,
    ));

    print('✅ Bird loaded successfully');
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (game.hasStarted && !game.isGameOver) {
      // apply gravity & integrate velocity -> position
      velocity += gravity * dt;
      position.y += velocity * dt;

      // rotate by velocity for smoother feel
      if (velocity < 0) {
        angle = -0.3;
      } else {
        angle = (velocity / 1000).clamp(-0.3, 1.2);
      }

      // ground collision
      if (position.y > game.size.y - groundLevel - size.y / 2) {
        position.y = game.size.y - groundLevel - size.y / 2;
        game.gameOver();
      }

      // ceiling collision
      if (position.y < size.y / 2) {
        position.y = size.y / 2;
        game.gameOver();
      }
    } else {
      angle = 0;
      // idle bob when waiting
      if (!game.hasStarted && !game.isGameOver) {
        position.y = game.size.y / 2 + (DateTime.now().millisecondsSinceEpoch % 1000 - 500) / 100;
      }
    }
  }

  void flap() {
    if (!game.isGameOver) {
      velocity = flapStrength;
      print('🦅 Flap! velocity: $velocity');
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Pipe && !game.isGameOver) {
      print('💥 Collision with pipe!');
      game.gameOver();
    }
  }
}