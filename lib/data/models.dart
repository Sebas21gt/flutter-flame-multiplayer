import 'package:flame/extensions.dart';

enum TankDirection { up, down, left, right, none }

class PlayerState {
  final String id;
  final Vector2 position;
  final TankDirection direction;
  final int lastUpdate;

  PlayerState({
    required this.id,
    required this.position,
    required this.direction,
    required this.lastUpdate,
  });

  PlayerState copyWith({
    Vector2? position,
    TankDirection? direction,
    int? lastUpdate,
  }) {
    return PlayerState(
      id: id,
      position: position ?? this.position,
      direction: direction ?? this.direction,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'x': position.x,
      'y': position.y,
      'direction': direction.name,
      'lastUpdate': lastUpdate,
    };
  }

  factory PlayerState.fromMap(String id, Map<dynamic, dynamic> map) {
    return PlayerState(
      id: id,
      position:
          Vector2((map['x'] as num).toDouble(), (map['y'] as num).toDouble()),
      direction: TankDirection.values.byName(map['direction'] as String),
      lastUpdate: map['lastUpdate'] as int? ?? 0,
    );
  }
}
