import 'package:flame/experimental.dart' as flame_experimental;
import 'package:cuycito_project/game/core/game_config.dart';
import 'package:cuycito_project/game/entities/door.dart';
import 'package:cuycito_project/game/entities/enemy.dart';
import 'package:cuycito_project/game/entities/obstacle.dart';
import 'package:cuycito_project/game/entities/player.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flame/palette.dart';
import 'package:flutter/material.dart' hide Draggable;

class CuyGame extends FlameGame with HasCollisionDetection {
  late final Player _player;
  late final JoystickComponent joystick;

  // World Bounds
  final double mapWidth = 2000;
  final double mapHeight = 2000;

  // Wave System
  final int totalWaveEnemies = 10;
  int enemiesSpawned = 0;
  int activeEnemies = 0;
  double spawnTimer = 0;
  final double spawnInterval = 2.0;
  final int maxActiveEnemies = 5;
  bool isWaveComplete = false;

  // Callback for game over / level complete
  final VoidCallback onGameOver;
  final VoidCallback onLevelComplete;

  CuyGame({required this.onGameOver, required this.onLevelComplete});

  @override
  Color backgroundColor() => const Color(GameConfig.bgColor);

  @override
  Future<void> onLoad() async {
    // Camera settings
    camera.viewfinder.anchor = Anchor.center;
    camera.setBounds(
      flame_experimental.Rectangle.fromCenter(
        center: Vector2.zero(),
        size: Vector2(mapWidth, mapHeight),
      ),
    );

    // Initialize Player
    _player = Player();
    _player.position = Vector2.zero();
    add(_player);

    camera.follow(_player);

    // --- LEVEL SETUP ---
    add(WorldBounds(width: mapWidth, height: mapHeight));

    // Obstacles
    add(Obstacle(position: Vector2(200, 100), size: Vector2(100, 100)));
    add(Obstacle(position: Vector2(-200, -100), size: Vector2(50, 200)));
    add(Obstacle(position: Vector2(300, -300), size: Vector2(150, 50)));

    // NO Enemies or Door initially. Spawner handles enemies. Door appears on win.

    // --- HUD ---
    final knobPaint = BasicPalette.blue.withAlpha(200).paint();
    final backgroundPaint = BasicPalette.blue.withAlpha(100).paint();

    joystick = JoystickComponent(
      knob: CircleComponent(radius: 20, paint: knobPaint),
      background: CircleComponent(radius: 60, paint: backgroundPaint),
      margin: const EdgeInsets.only(left: 40, bottom: 40),
    );

    final attackBtn = HudButtonComponent(
      button: CircleComponent(
        radius: 30,
        paint: BasicPalette.red.withAlpha(200).paint(),
      ),
      margin: const EdgeInsets.only(right: 40, bottom: 40),
      onPressed: () => _player.attack(),
    );

    final pauseBtn = HudButtonComponent(
      button: RectangleComponent(
        size: Vector2(40, 40),
        paint: BasicPalette.white.withAlpha(200).paint(),
      ),
      margin: const EdgeInsets.only(right: 40, top: 40),
      onPressed: () {
        pauseEngine();
        overlays.add('PauseMenu');
      },
    );

    camera.viewport.add(joystick);
    camera.viewport.add(attackBtn);
    camera.viewport.add(pauseBtn);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!joystick.delta.isZero()) {
      _player.move(joystick.relativeDelta);
    } else {
      _player.move(Vector2.zero());
    }

    _clampPlayer();
    _updateSpawner(dt);
  }

  void _clampPlayer() {
    final halfWidth = mapWidth / 2 - _player.size.x / 2;
    final halfHeight = mapHeight / 2 - _player.size.y / 2;

    _player.position.x = _player.position.x.clamp(-halfWidth, halfWidth);
    _player.position.y = _player.position.y.clamp(-halfHeight, halfHeight);
  }

  void _updateSpawner(double dt) {
    if (isWaveComplete) return;

    // Check Win Condition
    if (enemiesSpawned >= totalWaveEnemies && activeEnemies == 0) {
      _completeWave();
      return;
    }

    // Spawn Logic
    if (enemiesSpawned < totalWaveEnemies && activeEnemies < maxActiveEnemies) {
      spawnTimer += dt;
      if (spawnTimer >= spawnInterval) {
        spawnTimer = 0;
        _spawnEnemy();
      }
    }
  }

  void _spawnEnemy() {
    // Random position outside view (approx 500px away)
    // but inside map bounds
    final randomDir = Vector2.random() - Vector2(0.5, 0.5);
    if (randomDir.length == 0) return;

    final spawnDist = 600.0;
    final spawnPos = _player.position + (randomDir.normalized() * spawnDist);

    // Clamp to map bounds (minus margin)
    final margin = 50.0;
    spawnPos.x = spawnPos.x.clamp(
      -mapWidth / 2 + margin,
      mapWidth / 2 - margin,
    );
    spawnPos.y = spawnPos.y.clamp(
      -mapHeight / 2 + margin,
      mapHeight / 2 - margin,
    );

    // Random Type
    final isMelee = (enemiesSpawned % 2 == 0); // Alternate for balance

    Enemy enemy;
    if (isMelee) {
      enemy = MeleeEnemy(
        position: spawnPos,
        player: _player,
        onKilled: _onEnemyKilled,
      );
    } else {
      enemy = RangedEnemy(
        position: spawnPos,
        player: _player,
        onKilled: _onEnemyKilled,
      );
    }

    add(enemy);
    enemiesSpawned++;
    activeEnemies++;
    print(
      'Spawned Enemy ${enemiesSpawned}/$totalWaveEnemies (Active: $activeEnemies)',
    );
  }

  void _onEnemyKilled() {
    activeEnemies--;
    print('Enemy Defeated! Active: $activeEnemies');
  }

  void _completeWave() {
    isWaveComplete = true;
    print('Wave Complete! Door Appearing...');

    // Spawn Door
    add(
      Door(
        position: Vector2(0, -600), // Fixed position for now
        onPlayerEnter: () {
          print('Level Complete triggered!');
          pauseEngine();
          onLevelComplete();
        },
      ),
    );
  }
}

class WorldBounds extends PositionComponent {
  final double width;
  final double height;

  WorldBounds({required this.width, required this.height})
    : super(anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    // Create 4 walls
    final wallThickness = 100.0;
    final halfW = width / 2;
    final halfH = height / 2;

    // Top
    parent?.add(
      Obstacle(
        position: Vector2(-halfW, -halfH - wallThickness),
        size: Vector2(width, wallThickness),
      ),
    );
    // Bottom
    parent?.add(
      Obstacle(
        position: Vector2(-halfW, halfH),
        size: Vector2(width, wallThickness),
      ),
    );
    // Left
    parent?.add(
      Obstacle(
        position: Vector2(-halfW - wallThickness, -halfH),
        size: Vector2(wallThickness, height),
      ),
    );
    // Right
    parent?.add(
      Obstacle(
        position: Vector2(halfW, -halfH),
        size: Vector2(wallThickness, height),
      ),
    );
  }
}
