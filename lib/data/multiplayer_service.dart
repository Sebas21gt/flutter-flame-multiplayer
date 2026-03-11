import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'models.dart';

class MultiplayerService {
  late final DatabaseReference _db;
  final String roomId;
  static const String _dbUrl =
      'https://flame-multiplayer-default-rtdb.firebaseio.com';

  MultiplayerService(this.roomId) {
    _db = FirebaseDatabase.instanceFor(
            app: FirebaseDatabase.instance.app, databaseURL: _dbUrl)
        .ref('rooms/$roomId/players');
    print('DATABASE INITIALIZED (Realtime DB): $_dbUrl');
  }

  // Streams for external components to listen to
  final StreamController<PlayerState> _otherPlayerController =
      StreamController<PlayerState>.broadcast();
  Stream<PlayerState> get otherPlayerStream => _otherPlayerController.stream;

  final StreamController<String> _playerRemovedController =
      StreamController<String>.broadcast();
  Stream<String> get playerRemovedStream => _playerRemovedController.stream;

  final List<StreamSubscription> _subscriptions = [];

  void joinRoom(String localPlayerId) {
    print('Joining RTDB room: $roomId with local ID: $localPlayerId');

    // Configurar limpieza automática al desconectar
    _db.child(localPlayerId).onDisconnect().remove().then((_) {
      print('onDisconnect set for player: $localPlayerId');
    });

    // Escuchar nuevos jugadores
    _subscriptions.add(_db.onChildAdded.listen((event) {
      final id = event.snapshot.key;
      if (id != null && id != localPlayerId) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data != null) {
          print('Other player joined: $id');
          _otherPlayerController.add(PlayerState.fromMap(id, data));
        }
      }
    }));

    // Escuchar actualizaciones de movimiento
    _subscriptions.add(_db.onChildChanged.listen((event) {
      final id = event.snapshot.key;
      if (id != null && id != localPlayerId) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data != null) {
          _otherPlayerController.add(PlayerState.fromMap(id, data));
        }
      }
    }));

    // Escuchar cuando alguien sale
    _subscriptions.add(_db.onChildRemoved.listen((event) {
      final id = event.snapshot.key;
      if (id != null && id != localPlayerId) {
        print('Player left: $id');
        _playerRemovedController.add(id);
      }
    }));
  }

  Future<void> updatePlayer(PlayerState state) async {
    try {
      await _db.child(state.id).set(state.toMap());
    } catch (e) {
      print('RTDB sync error: $e');
    }
  }

  Future<void> leaveRoom(String playerId) async {
    try {
      await _db.child(playerId).remove();
      print('Left room: $roomId');
    } catch (e) {
      print('Error leaving room: $e');
    }
  }

  void dispose() {
    for (var sub in _subscriptions) {
      sub.cancel();
    }
    _otherPlayerController.close();
    _playerRemovedController.close();
  }
}
