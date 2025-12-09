import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:run_and_jump/components/coin.dart';
import 'package:run_and_jump/components/ground.dart';
import 'package:run_and_jump/components/pig.dart';
import 'package:run_and_jump/components/platforms.dart';
import 'package:run_and_jump/components/snake.dart';

enum PlayerState { running, hit, jumping, falling }

class Player extends SpriteAnimationGroupComponent
    with HasGameReference, CollisionCallbacks {
  Player({required Vector2 position})
    : super(position: position, size: Vector2.all(50));

  late SpriteAnimation runAnimation;

  Vector2 velocity = Vector2.zero();
  double gravity = 2000;
  bool isOnGround = false;
  double speed = 150;
  final double jumpForce = -640;
  double lastDt = 0.016;

  // Button
  bool jumpButtonPressed = false;
  bool jumpButtonHeld = false;
  bool isJumping = false;

  // Jump buffer - allows pressing jump slightly before landing
  final double jumpBufferTime = 0.1;
  double jumpBufferTimer = 0.0;

  // HIT
  bool isPlayerHit = false;
  double hitTimer = 0.0; // Таймер для анимации hit
  final double hitDuration = 0.64; // 8 кадров * 0.08 = 0.64 секунды

  // coin
  int coins = 0;
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    //Animaciya ucun spritlari oxuyuruq
    final runSprite = await game.images.load(
      'player/Aydin/runnerCharacter.png',
    );
    final jumpSprite = await game.images.load('player/Jump_32_32.png');
    final hitSprite = await game.images.load('player/Hit_32_32.png');
    final fallSprite = await game.images.load('player/Fall_32_32.png');

    final stepTime = 0.08;
    final textureSize = Vector2.all(32);

    final runAnimation = SpriteAnimation.fromFrameData(
      runSprite,
      SpriteAnimationData.sequenced(
        amount: 12,
        stepTime: stepTime,
        textureSize: textureSize,
      ),
    );

    final jumpAnimation = SpriteAnimation.fromFrameData(
      jumpSprite,
      SpriteAnimationData.sequenced(
        amount: 1,
        stepTime: stepTime,
        textureSize: textureSize,
      ),
    );

    final fallAnimation = SpriteAnimation.fromFrameData(
      fallSprite,
      SpriteAnimationData.sequenced(
        amount: 1,
        stepTime: stepTime,
        textureSize: textureSize,
      ),
    );

    final hitAnimation = SpriteAnimation.fromFrameData(
      hitSprite,
      SpriteAnimationData.sequenced(
        amount: 8,
        stepTime: stepTime,
        textureSize: textureSize,
      ),
    );

    animations = {
      PlayerState.running: runAnimation,
      PlayerState.jumping: jumpAnimation,
      PlayerState.falling: fallAnimation,
      PlayerState.hit: hitAnimation,
    };
    current = PlayerState.running;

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
  }

  @override
  void update(double dt) {
    super.update(dt);

    lastDt = dt;

    if (hitTimer > 0) {
      hitTimer -= dt;
      if (hitTimer <= 0) {
        isPlayerHit = false;
        velocity.x = speed; // Восстанавливаем скорость после hit
      }
    }

    if (jumpBufferTimer > 0) {
      jumpBufferTimer -= dt;
    }

    if (jumpBufferTimer > 0 && isOnGround && !isPlayerHit) {
      jump();
      jumpBufferTimer = 0;
    }

    // ЧИСТАЯ ЛОГИКА: Разделяем нормальное состояние и hit
    if (!isPlayerHit) {
      // Нормальное движение
      velocity.x = speed;
      velocity.y += gravity * dt;

      position.x += velocity.x * dt;
      position.y += velocity.y * dt;
    } else {
      // Во время hit - только падение/отскок
      velocity.y += gravity * dt;

      // X движение от отката (velocity.x уже установлен в onCollision)
      position.x += velocity.x * dt;
      position.y += velocity.y * dt;

      // Постепенно замедляем откат назад
      velocity.x *= 0.95; // Трение
    }

    updatePlayerState();
  }

  void updatePlayerState() {
    if (isPlayerHit) {
      current = PlayerState.hit;
      return;
    }
    if (velocity.y < 0)
      current = PlayerState.jumping;
    else if (velocity.y > 0 && !isOnGround)
      current = PlayerState.falling;
    else
      current = PlayerState.running;
  }

  void jump() {
    if (isOnGround) {
      velocity.y = jumpForce;
      isOnGround = false;
    }
  }

  // Call this from your game when jump button is pressed
  void onJumpButtonPressed() {
    jumpButtonPressed = true;
    jumpButtonHeld = true;
    jumpBufferTimer = jumpBufferTime; // Store the jump intent
  }

  // Call this from your game when jump button is released
  void onJumpButtonReleased() {
    jumpButtonHeld = false;
    jumpButtonPressed = false;
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    // Ground обрабатываем ПЕРВЫМ и выходим
    if (other is Ground) {
      if (velocity.y > 0) {
        velocity.y = 0;
        position.y = other.position.y - size.y;
        isOnGround = true;
      }
      return; // ВАЖНО: Выходим, не проверяем других
    }

    if (other is Platforms) {
      final playerBottom = position.y + size.y;
      final platformTop = other.position.y;

      if (velocity.y > 0 &&
          playerBottom - velocity.y * lastDt <= platformTop + 5) {
        velocity.y = 0;
        position.y = platformTop - size.y;
        isOnGround = true;
      }
      return;
    }

    if ((other is Pig || other is Snake) && !isPlayerHit) {
      print("*****BUMM");
      isPlayerHit = true;
      hitTimer = hitDuration;

      velocity.x = -150; // Откат назад
      // velocity.y = -350; // Отскок вверх
    }

    if (other is Coin) {
      coins++;
      print("Coins: $coins");
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is Ground || other is Platforms) {
      isOnGround = false;
    }
    // НИКАКИХ других сбросов здесь!
  }
}
