import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

class Pig extends SpriteAnimationComponent with HasGameReference {
  Pig({position, size}) : super(position: position, size: size);

  final double stepTime = 0.05;
  final textureSize = Vector2(36, 30);

  @override
  FutureOr<void> onLoad() async {
    animation = SpriteAnimation.fromFrameData(
      await game.images.load('enemy/Walk_36x30_.png'),
      SpriteAnimationData.sequenced(
        amount: 16,
        stepTime: stepTime,
        textureSize: textureSize,
      ),
    );
    add(RectangleHitbox());
    return super.onLoad();
  }
}
