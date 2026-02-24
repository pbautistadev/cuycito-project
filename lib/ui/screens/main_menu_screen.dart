import 'package:cuycito_project/game/core/game_state.dart';
import 'package:cuycito_project/ui/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'CUYCITO',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
                letterSpacing: 4.0,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Escaparás o serás comido',
              style: TextStyle(
                fontSize: 20,
                color: Colors.white70,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 60),
            PrimaryButton(
              label: 'INICIAR JUEGO',
              onPressed: () {
                // Initialize game state
                context.read<GameState>().startRun();
                // Navigate to game screen
                Navigator.of(context).pushReplacementNamed('/game');
              },
            ),
            const SizedBox(height: 20),
            Consumer<GameState>(
              builder: (context, state, child) {
                return Text(
                  'Runs attempted: ${state.runCount}',
                  style: const TextStyle(color: Colors.white38),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
