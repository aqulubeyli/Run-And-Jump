import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/experimental.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/material.dart';
import 'package:run_and_jump/components/level.dart';

import 'package:run_and_jump/player.dart';

class MainGame extends FlameGame
    with HasCollisionDetection, HasKeyboardHandlerComponents {
  Player player = Player(position: Vector2.zero());
  late ButtonComponent jumpButton;
  late CameraComponent cam;
  // late Level level;
  List<String> levelNames = ['level-1', 'level-1'];
  int currentLevelIndex = 0;

  // КРИТИЧЕСКОЕ ИСПРАВЛЕНИЕ: Фиксированное разрешение игры
  static const double gameWidth = 640;
  static const double gameHeight = 360;

  @override
  Future<void> onLoad() async {
    debugMode = false;

    _createJumpButton();
    _loadLevel();

    return super.onLoad();
  }

  void _createJumpButton() {
    // КРИТИЧЕСКОЕ ИСПРАВЛЕНИЕ: Используем фиксированное разрешение
    jumpButton = ButtonComponent(
      button: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.red.withOpacity(0.5),
      ),
      buttonDown: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.red.withOpacity(0.8),
      ),
      position: Vector2(gameWidth - 80, gameHeight - 80),
      anchor: Anchor.center,
      onPressed: () {
        player.onJumpButtonPressed();
      },
      onReleased: () {
        player.onJumpButtonReleased();
      },
    );
  }

  void loadNextLevel() {
    removeWhere((component) => component is Level);

    if (currentLevelIndex < levelNames.length - 1) {
      currentLevelIndex++;
      _loadLevel();
    } else {
      // no more levels
      currentLevelIndex = 0;
      _loadLevel();
    }
  }

  void _loadLevel() {
    Future.delayed(const Duration(seconds: 1), () async {
      Level world = Level(
        player: player,
        levelName: levelNames[currentLevelIndex],
      );

      cam = CameraComponent.withFixedResolution(
        world: world,
        width: gameWidth, //640,
        height: gameHeight, //360,
      );
      cam.viewfinder.anchor = Anchor.center;
      // Добавляем Parallax в backdrop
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
      cam.backdrop.add(parallaxBackground);

      // cam.backdrop.add(jumpButton);
      await addAll([cam, world]);
      await world.loaded;

      final mapSize = world.mapSize;
      cam.setBounds(Rectangle.fromLTWH(0, 0, mapSize.x, mapSize.y));
      cam.follow(player);
      cam.viewport.add(jumpButton);
    });
  }
}
