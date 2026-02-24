import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

enum ProjectileOwner { player, enemy }

class Projectile extends PositionComponent with CollisionCallbacks {
  final ProjectileOwner owner;
  final Vector2 direction;
  final double speed;
  final double damage;
  final double range;
  double _distanceTraveled = 0;

  Projectile({
    required this.owner,
    required this.direction,
    required Vector2 position,
    this.speed = 400,
    this.damage = 10,
    this.range = 300,
  }) : super(position: position, size: Vector2.all(10), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void update(double dt) {
    super.update(dt);
    final displacement = direction * speed * dt;
    position.add(displacement);
    _distanceTraveled += displacement.length;

    if (_distanceTraveled >= range) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    // Collision logic handled by specific entities or here
    // For now simple removal on obstacle
    if (other is! Projectile) {
      // Don't collide with other projectiles
      // Logic tailored in specific collision sections
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      size.x,
      Paint()..color = Colors.white,
    );
  }
}
