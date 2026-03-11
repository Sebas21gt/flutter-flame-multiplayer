import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'presentation/game.dart';
import 'firebase_options.dart';
import 'package:uuid/uuid.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Si ya está inicializado (ej. en un Hot Restart), lo ignoramos.
  }

  // Generar un ID único para esta sesión (sin persistencia para el taller)
  final String playerId = const Uuid().v4();

  runApp(BattleCityApp(playerId: playerId));
}

class BattleCityApp extends StatelessWidget {
  final String playerId;
  const BattleCityApp({super.key, required this.playerId});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: RoomSelectionScreen(playerId: playerId),
    );
  }
}

class RoomSelectionScreen extends StatefulWidget {
  final String playerId;
  const RoomSelectionScreen({super.key, required this.playerId});

  @override
  State<RoomSelectionScreen> createState() => _RoomSelectionScreenState();
}

class _RoomSelectionScreenState extends State<RoomSelectionScreen> {
  final _controller = TextEditingController();

  void _joinRoom() {
    final roomId = _controller.text.trim();
    if (roomId.isNotEmpty) {
      SystemChannels.textInput.invokeMethod('TextInput.hide');
      FocusScope.of(context).unfocus();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => GameScreen(
            roomId: roomId,
            playerId: widget.playerId,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'BATTLE CITY MULTIPLAYER',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Código de Sala',
                  border: OutlineInputBorder(),
                  hintText: 'ej. sala123',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _joinRoom,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('ENTRAR'),
              ),
              const SizedBox(height: 16),
              Text('Tu ID: ${widget.playerId.substring(0, 8)}...',
                  style: const TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }
}

class GameScreen extends StatelessWidget {
  final String roomId;
  final String playerId;

  const GameScreen({super.key, required this.roomId, required this.playerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: GameWidget(
        game: BattleCityGame(
          roomId: roomId,
          playerId: playerId,
        ),
      ),
    );
  }
}
