import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/experimental.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/material.dart';
import 'package:run_and_jump/components/level.dart';

import 'package:run_and_jump/player.dart';

class MainGame extends FlameGame
    with HasCollisionDetection, HasKeyboardHandlerComponents {
  late Player player;
  late Level level;
  late ButtonComponent jumpButton;

  @override
  Future<void> onLoad() async {
    debugMode = true;

    // Создаём игрока
    player = Player(position: Vector2.zero());

    // Создаём уровень и передаём в него игрока
    level = Level(levelName: 'level-1.tmx', player: player);

    // Устанавливаем level как world
    world = level;

    // Настраиваем камеру после загрузки уровня
    await level.loaded;

    camera.viewfinder.anchor = Anchor.center;
    camera.follow(player);

    // Границы камеры устанавливаем после загрузки уровня
    camera.setBounds(
      Rectangle.fromLTWH(500, -220, level.mapSize.x - 400, level.mapSize.y),
    );

    final parallaxBackground = await loadParallaxComponent(
      [
        ParallaxImageData('parallax/plx-1.png'),
        ParallaxImageData('parallax/plx-2.png'),
        ParallaxImageData('parallax/plx-3.png'),
        ParallaxImageData('parallax/plx-4.png'),
        ParallaxImageData('parallax/plx-5.png'),
        ParallaxImageData('parallax/plx-6.png'),
      ],
      baseVelocity: Vector2(10, 0),
      velocityMultiplierDelta: Vector2(1.4, 0),
    );

    // Add the parallax as the backdrop.
    camera.backdrop.add(parallaxBackground);

    _addJumpButton();

    return super.onLoad();
  }

  void _addJumpButton() {
    // Jump button (positioned on the right side)
    jumpButton = ButtonComponent(
      button: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.red.withOpacity(0.5),
      ),
      buttonDown: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.red.withOpacity(0.8),
      ),
      position: Vector2(size.x - 80, size.y - 80), // Позиция кнопки
      anchor: Anchor.center,
      onPressed: () {
        player.onJumpButtonPressed();
      },
      onReleased: () {
        player.onJumpButtonReleased();
      },
    );

    camera.viewport.add(jumpButton);
  }
}
