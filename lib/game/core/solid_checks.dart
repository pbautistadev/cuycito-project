import 'package:flame/components.dart';

/// Mixin to handle solid collisions.
/// Resolution strategy: Minimum Translation Vector (MTV).
mixin SolidChecks on PositionComponent {
  void resolveCollision(
    PositionComponent other,
    Set<Vector2> intersectionPoints,
  ) {
    if (intersectionPoints.isEmpty) return;

    // Calculate overlap rectangle
    final otherRect = other.toAbsoluteRect();
    final myRect = toAbsoluteRect();
    final overlap = myRect.intersect(otherRect);

    if (overlap.width <= 0 || overlap.height <= 0) return;

    // Resolve along the axis of least penetration
    if (overlap.width < overlap.height) {
      // Horizontal collision
      if (center.x < other.center.x) {
        position.x -= overlap.width;
      } else {
        position.x += overlap.width;
      }
    } else {
      // Vertical collision
      if (center.y < other.center.y) {
        position.y -= overlap.height;
      } else {
        position.y += overlap.height;
      }
    }
  }
}
