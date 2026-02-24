import 'package:cuycito_project/game/core/game_state.dart';
import 'package:cuycito_project/game/core/run_state.dart';
import 'package:cuycito_project/ui/screens/game_screen.dart';
import 'package:cuycito_project/ui/screens/main_menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CuycitoApp extends StatelessWidget {
  const CuycitoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameState()),
        ChangeNotifierProvider(create: (_) => RunState()),
      ],
      child: MaterialApp(
        title: 'Cuycito Roguelite',
        theme: ThemeData.dark().copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.amber,
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF202020),
        ),
        home: const MainMenuScreen(),
        routes: {'/game': (context) => const GameScreen()},
      ),
    );
  }
}
