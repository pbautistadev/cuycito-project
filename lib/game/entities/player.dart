import 'dart:ui';
import 'package:cuycito_project/game/core/game_config.dart';
import 'package:cuycito_project/game/core/solid_checks.dart';
import 'package:cuycito_project/game/entities/enemy.dart';
import 'package:cuycito_project/game/entities/obstacle.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/palette.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent with CollisionCallbacks, SolidChecks {
  // Speed in logical pixels per second.
  double speed = GameConfig.playerSpeed;

  // Direction vector (normalized)
  Vector2 direction = Vector2.zero();

  // Last movement direction (for aiming static attacks)
  Vector2 lastDirection = Vector2(1, 0);

  // Basic paint for the placeholder shape
  final Paint _paint = BasicPalette.green.paint();

  // Cooldown
  double _attackCooldown = 0;
  static const double _cooldownDuration = 0.5;

  // Melee Hitbox
  late RectangleHitbox meleeHitbox;
  final double meleeRange = 60;
  bool isAttacking = false;
  double attackTimer = 0;

  Player()
    : super(size: Vector2.all(GameConfig.playerSize), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    // Body hitbox
    add(RectangleHitbox(isSolid: true));

    // Attack shape (initially removed or disabled, but for simplicity we'll add/remove it)
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), _paint);

    // Visual debug for attack
    if (isAttacking) {
      final attackPos = lastDirection * 40;
      canvas.drawCircle(
        Offset(size.x / 2 + attackPos.x, size.y / 2 + attackPos.y),
        20,
        BasicPalette.white.paint(),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Cooldown management
    if (_attackCooldown > 0) {
      _attackCooldown -= dt;
    }

    // Attack duration logic
    if (isAttacking) {
      attackTimer -= dt;
      if (attackTimer <= 0) {
        isAttacking = false;
        // Remove old hitboxes if any
        children.whereType<MeleeAttackHitbox>().forEach(
          (h) => h.removeFromParent(),
        );
      }
    }

    if (direction.length > 0) {
      lastDirection = direction.normalized();
      position.add(direction * speed * dt);
    }
  }

  void move(Vector2 delta) {
    direction = delta;
  }

  void attack() {
    if (_attackCooldown <= 0) {
      _attackCooldown = _cooldownDuration;
      isAttacking = true;
      attackTimer = 0.2; // Attack lasts 0.2s

      // Add hitbox in front of player
      final offset = lastDirection * 40;
      add(
        MeleeAttackHitbox(
          position: Vector2(
            size.x / 2 + offset.x - 20,
            size.y / 2 + offset.y - 20,
          ),
          size: Vector2.all(40),
        ),
      );
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is Obstacle) {
      resolveCollision(other, intersectionPoints);
    }
  }
}

class MeleeAttackHitbox extends PositionComponent with CollisionCallbacks {
  MeleeAttackHitbox({required Vector2 position, required Vector2 size})
    : super(position: position, size: size, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Enemy) {
      other.takeDamage(10);
    }
  }
}
