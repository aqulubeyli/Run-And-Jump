import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:run_and_jump/components/coin.dart';
import 'package:run_and_jump/components/ground.dart';
import 'package:run_and_jump/components/pig.dart';
import 'package:run_and_jump/components/platforms.dart';
import 'package:run_and_jump/components/snake.dart';
import 'package:run_and_jump/player.dart';

class Level extends World {
  final String levelName;
  final Player player;
  Level({required this.levelName, required this.player});
  late TiledComponent level;
  Vector2 get mapSize => Vector2(level.width, level.height);

  @override
  FutureOr<void> onLoad() async {
    level = await TiledComponent.load('$levelName.tmx', Vector2.all(32));
    add(level);

    spawnobjects();

    gameobjects();

    return super.onLoad();
  }

  // Collision objects
  void gameobjects() {
    final ground = level.tileMap.getLayer<ObjectGroup>('ground');
    if (ground != null) {
      for (final obj in ground.objects) {
        add(Ground(obj));
      }
    } else {
      print("No ground layer found");
    }

    final platforms = level.tileMap.getLayer<ObjectGroup>('platforms');
    if (platforms != null) {
      for (final obj in platforms.objects) {
        add(Platforms(obj));
      }
    } else {
      print("No platorms layer found");
    }
  }

  void spawnobjects() {
    try {
      final spawnpoint = level.tileMap.getLayer<ObjectGroup>("spawnpoint");
      for (final point in spawnpoint!.objects) {
        switch (point.class_) {
          case 'Player':
            player.position = Vector2(point.x - 12, point.y - 12);
            add(player);
            break;
          case 'Coin':
            final coin = Coin(
              position: Vector2(point.x, point.y),
              size: Vector2(point.width, point.height),
            );
            add(coin);
            break;
          case 'Pig':
            final pig = Pig(
              position: Vector2(point.x, point.y),
              size: Vector2(point.width, point.height),
            );
            add(pig);
            break;
          case 'Snake':
            final snake = Snake(
              position: Vector2(point.x, point.y),
              size: Vector2(point.width, point.height),
            );
            add(snake);
            break;
          default:
            print("Unknown spawnpoint not handled");
        }
      }
    } catch (e) {
      print("Error loading spawnpoints: $e");
    }
  }
}
