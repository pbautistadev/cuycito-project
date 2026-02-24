import 'package:cuycito_project/ui/screens/game_screen.dart';
import 'package:cuycito_project/ui/screens/main_menu_screen.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static const String menu = '/';
  static const String game = '/game';

  static Map<String, WidgetBuilder> get routes => {
    menu: (context) => const MainMenuScreen(),
    game: (context) => const GameScreen(),
  };
}
