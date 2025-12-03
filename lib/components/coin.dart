import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

class Coin extends SpriteAnimationComponent with HasGameReference {
  Coin({position, size}) : super(position: position, size: size);

  final double stepTime = 0.05;
  final textureSize = Vector2.all(32);
  @override
  FutureOr<void> onLoad() async {
    animation = SpriteAnimation.fromFrameData(
      await game.images.load('coin/Coin_32_32.png'),
      SpriteAnimationData.sequenced(
        amount: 23,
        stepTime: stepTime,
        textureSize: textureSize,
      ),
    );
    add(RectangleHitbox());
    return super.onLoad();
  }
}
