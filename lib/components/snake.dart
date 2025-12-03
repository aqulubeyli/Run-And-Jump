import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

class Snake extends SpriteAnimationComponent with HasGameReference {
  Snake({position, size}) : super(position: position, size: size);
  @override
  FutureOr<void> onLoad() async {
    double stepTime = 0.10;
    final textureSize = Vector2(23, 16);
    animation = SpriteAnimation.fromFrameData(
      await game.images.load('enemy/Snake.png'),
      SpriteAnimationData.sequenced(
        amount: 6,
        stepTime: stepTime,
        textureSize: textureSize,
      ),
    );
    add(RectangleHitbox());
    return super.onLoad();
  }
}
