import 'package:cuycito_project/game/core/game_config.dart';
import 'package:cuycito_project/game/entities/player.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Door extends PositionComponent with CollisionCallbacks {
  final VoidCallback onPlayerEnter;

  Door({required Vector2 position, required this.onPlayerEnter})
    : super(position: position, size: Vector2(60, 80), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      size.toRect(),
      Paint()..color = const Color(GameConfig.doorColor),
    );
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Player) {
      onPlayerEnter();
    }
  }
}
