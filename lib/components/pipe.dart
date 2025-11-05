import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../game/flappy_bird_game.dart';

class Pipe extends SpriteComponent with HasGameReference<FlappyBirdGame> {
  final bool isTop;
  final double gapY;
  final double gapSize;
  bool scored = false;

  Pipe({
    required this.isTop,
    required this.gapY,
    required this.gapSize,
  }) : super(size: Vector2(70, 500), anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    if (isTop) {
      sprite = await game.loadSprite('paw_bot.png');
      position = Vector2(game.size.x, gapY - gapSize - 500);
    } else {
      sprite = await game.loadSprite('paw_top.png');
      position = Vector2(game.size.x, gapY + gapSize);
    }

    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (game.hasStarted && !game.isGameOver) {
      position.x -= 150 * dt;
    }
  }
}