import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../game/flappy_bird_game.dart';

class Pipe extends SpriteComponent
    with HasGameReference<FlappyBirdGame>, CollisionCallbacks {
  final bool isTop;
  final double gapY;
  final double gapSize;
  bool scored = false;

  Pipe({
    required this.isTop,
    required this.gapY,
    required this.gapSize,
  }) : super(anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    sprite = await game.loadSprite('paw_bot.png');

    size = Vector2(120, 480);

    final xPos = game.size.x + size.x / 2;
    final yPos = isTop
        ? gapY - (gapSize / 2) - (size.y / 2)
        : gapY + (gapSize / 2) + (size.y / 2);
    position = Vector2(xPos, yPos);

    if (isTop) {
      angle = 3.14159; // 180° rotation
    }

    add(
      RectangleHitbox.relative(
        Vector2(0.85, 0.95), 
        parentSize: size,
        position: Vector2(size.x * 0.075, size.y * 0.025), // center it inside
        collisionType: CollisionType.passive,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!game.isGameOver) {
      position.x -= 180 * dt; // pipe scroll speed

      if (position.x < -size.x) {
        removeFromParent();
      }
    }
  }
}
