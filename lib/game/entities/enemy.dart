import 'package:cuycito_project/game/core/game_config.dart';
import 'package:cuycito_project/game/core/solid_checks.dart';
import 'package:cuycito_project/game/entities/obstacle.dart';
import 'package:cuycito_project/game/entities/player.dart';
import 'package:cuycito_project/game/entities/projectile.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/palette.dart';
import 'package:flutter/material.dart';

abstract class Enemy extends PositionComponent
    with CollisionCallbacks, SolidChecks {
  double health;
  double speed;
  double damage;

  final VoidCallback? onKilled;

  Enemy({
    required Vector2 position,
    required Vector2 size,
    this.health = 50,
    this.speed = 100,
    this.damage = 10,
    this.onKilled,
  }) : super(position: position, size: size, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  void takeDamage(double amount) {
    health -= amount;
    if (health <= 0) {
      onKilled?.call();
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    // Projectiles logic handled by Projectile class usually, but if needed:
    if (other is Projectile && other.owner == ProjectileOwner.player) {
      // Should be handled by MeleeHitbox now for Player, but kept if we add player projectiles back
      takeDamage(other.damage);
      other.removeFromParent();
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

class MeleeEnemy extends Enemy {
  final Player player;
  double _attackTimer = 0;

  MeleeEnemy({
    required Vector2 position,
    required this.player,
    VoidCallback? onKilled,
  }) : super(
         position: position,
         size: Vector2.all(40),
         health: 50,
         speed: 150, // Slightly faster to be threatening
         onKilled: onKilled,
       );

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      size.toRect(),
      Paint()..color = const Color(GameConfig.enemyMeleeColor),
    );

    // Debug visual for attack range
    if (_attackTimer > 0) {
      // Cooldown visual
      canvas.drawCircle(
        Offset(size.x / 2, size.y / 2),
        10,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_attackTimer > 0) _attackTimer -= dt;

    final dist = position.distanceTo(player.position);

    // Chase if far
    if (dist > 50) {
      final direction = (player.position - position).normalized();
      position.add(direction * speed * dt);
    }
    // Attack if close and ready
    else if (_attackTimer <= 0) {
      _attackTimer = 2.0; // Cooldown
      // Perform Attack (Instant hit check for MVP or spawn hitbox)
      // Visual feedback:
      final attackBox = MeleeAttackHitbox(
        position: position.clone(),
        size: Vector2.all(60),
      );
      parent?.add(attackBox);

      // Simple logic: if still close, hurt player directly (reliable for MVP)
      if (position.distanceTo(player.position) < 60) {
        // player.takeDamage(10); // TODO: Link to RunState
        print("Player hit by Melee!");
      }

      Future.delayed(
        const Duration(milliseconds: 200),
        () => attackBox.removeFromParent(),
      );
    }
  }
}

class RangedEnemy extends Enemy {
  final Player player;
  double _shootTimer = 0;

  RangedEnemy({
    required Vector2 position,
    required this.player,
    VoidCallback? onKilled,
  }) : super(
         position: position,
         size: Vector2.all(40),
         health: 30,
         speed: 50,
         onKilled: onKilled,
       );

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      size.toRect(),
      Paint()..color = const Color(GameConfig.enemyRangedColor),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    const double engageDistance = 400;
    final dist = position.distanceTo(player.position);

    if (dist < engageDistance) {
      _shootTimer += dt;
      if (_shootTimer > 2.0) {
        _shootTimer = 0;
        final direction = (player.position - position).normalized();

        // Spawn projectile centered
        parent?.add(
          Projectile(
            owner: ProjectileOwner.enemy,
            direction: direction,
            position: position.clone(),
            damage: 5,
          ),
        );
      }
    }
  }
}

// Temporary Hitbox for visual/logic
class MeleeAttackHitbox extends PositionComponent {
  MeleeAttackHitbox({required Vector2 position, required Vector2 size})
    : super(position: position, size: size, anchor: Anchor.center);
  @override
  void render(Canvas canvas) =>
      canvas.drawRect(size.toRect(), BasicPalette.red.withAlpha(100).paint());
}
