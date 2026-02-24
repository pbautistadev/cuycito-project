import 'package:flutter/foundation.dart';

/// Manages the state of the current active run.
///
/// Reset this when a new run starts.
class RunState extends ChangeNotifier {
  int _playerHp = 100;
  int _score = 0;

  int get playerHp => _playerHp;
  int get score => _score;

  void reset() {
    _playerHp = 100;
    _score = 0;
    notifyListeners();
  }

  void takeDamage(int amount) {
    _playerHp -= amount;
    if (_playerHp < 0) _playerHp = 0;
    notifyListeners();
  }

  void addScore(int value) {
    _score += value;
    notifyListeners();
  }

  bool get isGameOver => _playerHp <= 0;
}
