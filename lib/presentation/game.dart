import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';
import '../data/models.dart';
import '../data/multiplayer_service.dart';

class Bullet extends PositionComponent
    with HasGameRef<BattleCityGame>, CollisionCallbacks {
  final TankDirection direction;
  final double speed = 400.0;
  bool _hit = false;

  Bullet({required Vector2 position, required this.direction})
      : super(position: position, size: Vector2(4, 8), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), Paint()..color = Colors.yellow);
  }

  @override
  void onCollision(Set<Vector2> points, PositionComponent other) {
    super.onCollision(points, other);
    if (_hit) return;
    if (other is BrickWall) {
      _hit = true;
      other.removeFromParent(); // Destruye el muro
      removeFromParent(); // Destruye la bala
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    switch (direction) {
      case TankDirection.up:
        position.y -= speed * dt;
        angle = 0;
        break;
      case TankDirection.down:
        position.y += speed * dt;
        angle = 3.14159;
        break;
      case TankDirection.left:
        position.x -= speed * dt;
        angle = -3.14159 / 2;
        break;
      case TankDirection.right:
        position.x += speed * dt;
        angle = 3.14159 / 2;
        break;
      case TankDirection.none:
        break;
    }

    if (position.x < 0 ||
        position.x > gameRef.size.x ||
        position.y < 0 ||
        position.y > gameRef.size.y) {
      removeFromParent();
    }
  }
}

class OtherPlayer extends PositionComponent {
  final String id;
  TankDirection direction = TankDirection.none;

  OtherPlayer({required this.id, required Vector2 position})
      : super(position: position, size: Vector2(40, 40), anchor: Anchor.center);

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = Colors.blue; // Oponente es azul
    canvas.drawRect(size.toRect(), paint);

    final cannonPaint = Paint()..color = Colors.black;
    final cannonRect = Rect.fromLTWH(size.x / 4, 0, size.x / 2, size.y / 4);
    canvas.drawRect(cannonRect, cannonPaint);
  }

  int _lastUpdate = 0;

  void updateState(PlayerState state) {
    if (state.lastUpdate < _lastUpdate) return; // Ignore older packets
    _lastUpdate = state.lastUpdate;

    position.setFrom(state.position);
    direction = state.direction;
    switch (direction) {
      case TankDirection.up:
        angle = 0;
        break;
      case TankDirection.down:
        angle = 3.14159;
        break;
      case TankDirection.left:
        angle = -3.14159 / 2;
        break;
      case TankDirection.right:
        angle = 3.14159 / 2;
        break;
      case TankDirection.none:
        break;
    }
  }
}

// ─── LADRILLO ───────────────────────────────────────────────
class BrickWall extends PositionComponent with CollisionCallbacks {
  BrickWall({required Vector2 position})
      : super(position: position, size: Vector2(32, 32));

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    // Fondo marrón
    canvas.drawRect(size.toRect(), Paint()..color = const Color(0xFFAA4400));
    // Líneas de ladrillo
    final linePaint = Paint()
      ..color = const Color(0xFF7A2E00)
      ..strokeWidth = 2;
    canvas.drawLine(
        Offset(0, size.y / 2), Offset(size.x, size.y / 2), linePaint);
    canvas.drawLine(
        Offset(size.x / 2, 0), Offset(size.x / 2, size.y / 2), linePaint);
    canvas.drawLine(
        Offset(size.x / 4, size.y / 2), Offset(size.x / 4, size.y), linePaint);
    canvas.drawLine(Offset(size.x * 3 / 4, size.y / 2),
        Offset(size.x * 3 / 4, size.y), linePaint);
  }
}

class TankPlayer extends PositionComponent
    with HasGameRef<BattleCityGame>, CollisionCallbacks {
  final String id;
  TankDirection direction = TankDirection.none;
  TankDirection lastActiveDirection = TankDirection.up;
  double speed = 200.0;
  double _syncTimer = 0;

  TankPlayer({required this.id});

  Vector2 _lastSafePosition = Vector2.zero();

  @override
  Future<void> onLoad() async {
    size = Vector2(40, 40);
    position = Vector2(100, 100);
    anchor = Anchor.center;
    add(RectangleHitbox());
    _lastSafePosition = position.clone();
  }

  @override
  void onCollision(Set<Vector2> points, PositionComponent other) {
    super.onCollision(points, other);
    if (other is BrickWall) {
      // Volvemos a la última posición válida para bloquear el movimiento
      position.setFrom(_lastSafePosition);
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = Colors.green;
    canvas.drawRect(size.toRect(), paint);

    final cannonPaint = Paint()..color = Colors.black;
    final cannonRect = Rect.fromLTWH(size.x / 4, 0, size.x / 2, size.y / 4);
    canvas.drawRect(cannonRect, cannonPaint);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Sync with Firebase every 0.2s (5Hz)
    _syncTimer += dt;
    if (_syncTimer > 0.2) {
      gameRef.multiplayer.updatePlayer(PlayerState(
        id: id,
        position: position,
        direction:
            direction == TankDirection.none ? lastActiveDirection : direction,
        lastUpdate: DateTime.now().millisecondsSinceEpoch,
      ));
      _syncTimer = 0;
    }

    if (direction == TankDirection.none) return;
    _lastSafePosition = position.clone();

    lastActiveDirection = direction;

    switch (direction) {
      case TankDirection.up:
        position.y -= speed * dt;
        angle = 0;
        break;
      case TankDirection.down:
        position.y += speed * dt;
        angle = 3.14159;
        break;
      case TankDirection.left:
        position.x -= speed * dt;
        angle = -3.14159 / 2;
        break;
      case TankDirection.right:
        position.x += speed * dt;
        angle = 3.14159 / 2;
        break;
      case TankDirection.none:
        break;
    }
  }

  void fire() {
    final bullet = Bullet(
      position: position.clone(),
      direction: lastActiveDirection,
    );
    gameRef.add(bullet);
  }
}

class BattleCityGame extends FlameGame with HasCollisionDetection {
  late final TankPlayer player;
  final String roomId;
  final String playerId;
  late final MultiplayerService multiplayer;
  final Map<String, OtherPlayer> _otherPlayers = {};

  BattleCityGame({required this.roomId, required this.playerId}) {
    multiplayer = MultiplayerService(roomId);
  }

  @override
  Future<void> onLoad() async {
    player = TankPlayer(id: playerId);

    // Join room and listen for others
    multiplayer.joinRoom(player.id);

    multiplayer.otherPlayerStream.listen((otherState) {
      print('Remote update: ${otherState.id}');
      if (_otherPlayers.containsKey(otherState.id)) {
        _otherPlayers[otherState.id]!.updateState(otherState);
      } else {
        print('Adding new player: ${otherState.id}');
        final newPlayer = OtherPlayer(
          id: otherState.id,
          position: otherState.position,
        );
        _otherPlayers[otherState.id] = newPlayer;
        add(newPlayer);
      }
    });

    multiplayer.playerRemovedStream.listen((id) {
      print('Removing player: $id');
      if (_otherPlayers.containsKey(id)) {
        _otherPlayers[id]!.removeFromParent();
        _otherPlayers.remove(id);
      }
    });

    // Estilos de los botones
    final buttonPaint = Paint()..color = Colors.grey;
    const margin = 20.0;
    const buttonSize = 60.0;

    // Botón Arriba
    final upButton = HudButtonComponent(
      button: CircleComponent(radius: buttonSize / 2, paint: buttonPaint),
      onPressed: () => player.direction = TankDirection.up,
      onReleased: () => player.direction = TankDirection.none,
      position:
          Vector2(margin + buttonSize, size.y - margin - (buttonSize * 3)),
    );

    // Botón Abajo
    final downButton = HudButtonComponent(
      button: CircleComponent(radius: buttonSize / 2, paint: buttonPaint),
      onPressed: () => player.direction = TankDirection.down,
      onReleased: () => player.direction = TankDirection.none,
      position: Vector2(margin + buttonSize, size.y - margin - buttonSize),
    );

    // Botón Izquierda
    final leftButton = HudButtonComponent(
      button: CircleComponent(radius: buttonSize / 2, paint: buttonPaint),
      onPressed: () => player.direction = TankDirection.left,
      onReleased: () => player.direction = TankDirection.none,
      position: Vector2(margin, size.y - margin - (buttonSize * 2)),
    );

    // Botón Derecha
    final rightButton = HudButtonComponent(
      button: CircleComponent(radius: buttonSize / 2, paint: buttonPaint),
      onPressed: () => player.direction = TankDirection.right,
      onReleased: () => player.direction = TankDirection.none,
      position: Vector2(
          margin + (buttonSize * 2), size.y - margin - (buttonSize * 2)),
    );

    // Botón Disparo (Lado derecho)
    final fireButton = HudButtonComponent(
      button: CircleComponent(
          radius: buttonSize,
          paint: Paint()..color = Colors.red.withOpacity(0.5)),
      onPressed: () => player.fire(),
      position: Vector2(size.x - margin - (buttonSize * 2),
          size.y - margin - (buttonSize * 2)),
    );

    _spawnWalls();

    add(player);
    add(upButton);
    add(downButton);
    add(leftButton);
    add(rightButton);
    add(fireButton);
  }

  void _spawnWalls() {
    // Mapa fijo de paredes (posiciones en la pantalla)
    final wallPositions = [
      Vector2(150, 150),
      Vector2(182, 150),
      Vector2(214, 150),
      Vector2(150, 182),
      Vector2(214, 182),
      Vector2(300, 100),
      Vector2(332, 100),
      Vector2(364, 100),
      Vector2(300, 200),
      Vector2(332, 200),
      Vector2(364, 200),
      Vector2(100, 300),
      Vector2(132, 300),
      Vector2(250, 350),
      Vector2(282, 350),
      Vector2(314, 350),
    ];
    for (final pos in wallPositions) {
      add(BrickWall(position: pos));
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    // Reposicionar botones si el tamaño cambia
    if (isLoaded) {
      final buttonSize = 60.0;
      const margin = 20.0;

      // Buscar los componentes de botón y actualizarlos
      children.whereType<HudButtonComponent>().forEach((button) {
        if (button.position.x < size.x / 2) {
          // Controles de movimiento (Izquierda)
          if (button.position.y < size.y - margin - buttonSize * 2) {
            // Arriba
            button.position.setValues(
                margin + buttonSize, size.y - margin - (buttonSize * 3));
          } else if (button.position.y > size.y - margin - buttonSize * 1.5) {
            // Abajo
            button.position
                .setValues(margin + buttonSize, size.y - margin - buttonSize);
          } else if (button.position.x < margin + buttonSize / 2) {
            // Izquierda
            button.position
                .setValues(margin, size.y - margin - (buttonSize * 2));
          } else {
            // Derecha
            button.position.setValues(
                margin + (buttonSize * 2), size.y - margin - (buttonSize * 2));
          }
        } else {
          // Botón Disparo (Derecha)
          button.position.setValues(size.x - margin - (buttonSize * 2),
              size.y - margin - (buttonSize * 2));
        }
      });
    }
  }

  @override
  void onRemove() {
    multiplayer.leaveRoom(playerId);
    multiplayer.dispose();
    super.onRemove();
  }
}
