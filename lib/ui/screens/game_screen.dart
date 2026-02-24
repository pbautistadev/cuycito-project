import 'package:cuycito_project/game/cuy_game.dart';
import 'package:cuycito_project/game/core/game_state.dart';
import 'package:cuycito_project/ui/widgets/primary_button.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget(
        game: CuyGame(
          onGameOver: () {
            // Placeholder: Reset run and go back
            Navigator.of(context).pushReplacementNamed('/');
          },
          onLevelComplete: () {
            // For now, just go back to menu as a "Win"
            Navigator.of(context).pushReplacementNamed('/');
          },
        ),
        loadingBuilder: (context) =>
            const Center(child: CircularProgressIndicator()),
        overlayBuilderMap: {
          'PauseMenu': (context, CuyGame game) {
            return Center(
              child: Container(
                width: 300,
                height: 300,
                color: Colors.black87,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'PAUSE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                    PrimaryButton(
                      label: 'RESUME',
                      onPressed: () {
                        game.resumeEngine();
                        game.overlays.remove('PauseMenu');
                      },
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'QUIT',
                      onPressed: () {
                        game.resumeEngine(); // Clean up status just in case
                        context.read<GameState>().endRun();
                        Navigator.of(context).pushReplacementNamed('/');
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        },
      ),
    );
  }
}
