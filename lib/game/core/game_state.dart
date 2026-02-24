import 'package:flutter/foundation.dart';

/// Manages the global state of the game application.
///
/// Handles high-level states like whether we are in the menu or playing,
/// and tracks meta-data like the number of runs attempted.
class GameState extends ChangeNotifier {
  int _runCount = 0;
  bool _isPlaying = false;

  int get runCount => _runCount;
  bool get isPlaying => _isPlaying;

  /// Starts a new game run.
  void startRun() {
    _isPlaying = true;
    _runCount++;
    notifyListeners();
  }

  /// Ends the current run and returns to the menu (or game over screen).
  void endRun() {
    _isPlaying = false;
    notifyListeners();
  }

  /// Resets the global game progress (optional feature).
  void resetProgress() {
    _runCount = 0;
    notifyListeners();
  }
}
