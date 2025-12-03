import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Pig extends SpriteAnimationComponent with HasGameReference {
  Pig({position, size}) : super(position: position, size: size);

  final double stepTime = 0.05;
  final textureSize = Vector2(36, 30);

  @override
  FutureOr<void> onLoad() async {
    animation = SpriteAnimation.fromFrameData(
      await game.images.load('enemy/Pig_36x30_.png'),
      SpriteAnimationData.sequenced(
        amount: 16,
        stepTime: stepTime,
        textureSize: textureSize,
      ),
    );
    // ИСПРАВЛЕНИЕ: Создаём hitbox по центру игрока
    final hitboxWidth = 25.0; // Уменьшенная ширина hitbox
    final hitboxHeight = size.y; // Высота остаётся той же

    // Вычисляем смещение чтобы центрировать hitbox
    final offsetX = (size.x - hitboxWidth) / 2; // (50 - 30) / 2 = 10

    final hitBox = RectangleHitbox(
      position: Vector2(offsetX, 0), // Смещаем на 10 пикселей вправо
      size: Vector2(hitboxWidth, hitboxHeight), // 30 ширина вместо 40
    );

    // Настраиваем цвет и видимость
    hitBox.paint.color = Colors.green;
    hitBox.paint.style = PaintingStyle.stroke;
    hitBox.paint.strokeWidth = 2.0;
    hitBox.renderShape = true;

    add(hitBox);
    return super.onLoad();
  }
}
