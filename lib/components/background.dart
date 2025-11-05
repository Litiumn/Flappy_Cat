import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Background extends Component {
  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, 1000, 1000),
      Paint()..color = const Color(0xFF87CEEB),
    );
  }
}
