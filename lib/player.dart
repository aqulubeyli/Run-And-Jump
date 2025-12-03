import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:run_and_jump/components/ground.dart';
import 'package:run_and_jump/components/pig.dart';
import 'package:run_and_jump/components/platforms.dart';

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
  final double jumpForce = -630;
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

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    //Animaciya ucun spritlari oxuyuruq
    final runSprite = await game.images.load('player/Run_32_32.png');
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

    // add(RectangleHitbox());
    // add(
    //   RectangleHitbox(
    //     size: Vector2(30, size.y), // Ширина 20, высота 30
    //     // anchor: Anchor.center, // Якорь для позиционирования
    //   ),
    // );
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
    // Уменьшаем таймер hit
    if (hitTimer > 0) {
      hitTimer -= dt;
      if (hitTimer <= 0) {
        isPlayerHit = false; // Анимация завершена
      }
    }

    // Уменьшаем таймер буфера прыжка
    if (jumpBufferTimer > 0) {
      jumpBufferTimer -= dt;
    }

    // Если была нажата кнопка и есть буфер, пробуем прыгнуть
    if (jumpBufferTimer > 0 && isOnGround) {
      jump();
      jumpBufferTimer = 0; // Сбрасываем буфер после прыжка
    }

    // ИСПРАВЛЕНИЕ: Устанавливаем горизонтальную скорость всегда

    if (isOnGround) {
      velocity.x = speed;
    }

    // Применяем гравитацию
    velocity.y += gravity * dt;

    // ИСПРАВЛЕНИЕ: Движение по X и Y применяется всегда, не только на земле
    if (!isPlayerHit) {
      position.x += velocity.x * dt;
      position.y += velocity.y * dt;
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
    if (other is Ground) {
      if (velocity.y > 0) {
        velocity.y = 0;
        position.y = other.position.y - size.y;
        isOnGround = true;
      }
    }

    if (other is Platforms) {
      final playerBottom = position.y + size.y;
      final platformTop = other.position.y;
      // Игрок должен быть сверху платформы и падать вниз
      if (velocity.y > 0 &&
          playerBottom - velocity.y * lastDt <= platformTop + 5) {
        velocity.y = 0;
        position.y = platformTop - size.y;
        isOnGround = true;
      }
    }

    if (other is Pig) {
      if (velocity.x > 0) {
        print("*****BUMM");
        isPlayerHit = true;
        hitTimer = hitDuration; // Запускаем таймер анимации
        velocity.x = 0; // Останавливаем движение
        velocity.y = -300; // Небольшой отскок назад
      }
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is Ground) {
      isOnGround = false;
    }
    if (other is Platforms) {
      isOnGround = false;
      isPlayerHit = false;
    }
  }
}
