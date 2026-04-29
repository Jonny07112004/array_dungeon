import 'package:flame/components.dart';
import 'base_array_level.dart';
import '../components/array_cell.dart';
import '../../state/array_game_state.dart';

/// Level 5 — Linear Search
class LevelSearch extends BaseArrayLevel {
  List<int> _values = [];
  int _targetValue = 0;
  int _currentRound = 0;
  final int _totalRounds = 3;
  List<bool> _revealed = [];

  LevelSearch(super.gameState);

  @override
  void initLevel() {
    _currentRound = 0;
    knight.say('Search for the\nhidden runes! 🔍', duration: 2.5);
    _startRound();
  }

  void _startRound() {
    if (_currentRound >= _totalRounds) {
      gameState.updatePedagogy(
        'Level Complete! Linear Search mastered! ✓\n'
        'Total comparisons: ${gameState.comparisons}',
      );
      completeLevel();
      return;
    }

    final length = 8 + _currentRound * 2;
    _values = generateRandomArray(length, min: 10, max: 99);
    final seen = <int>{};
    for (int i = 0; i < _values.length; i++) {
      while (seen.contains(_values[i])) {
        _values[i] = 10 + rng.nextInt(90);
      }
      seen.add(_values[i]);
    }

    _targetValue = _values[rng.nextInt(_values.length)];
    _revealed = List.filled(_values.length, false);

    if (length > 8) {
      cellWidth = 18;
      cellSpacing = 3;
    }
    createCells(_values, showValues: true, initialState: CellState.faceDown);

    knight.think();
    knight.say('Find $_targetValue!', duration: 5.0);

    gameState.updatePedagogy(
      'Round ${_currentRound + 1}/$_totalRounds: Find $_targetValue!\n'
      'Tap cells to reveal. Comparisons: ${gameState.comparisons}',
    );
  }

  @override
  void onCellTapped(int index) {
    if (gameState.phase != LevelPhase.playing) return;
    if (_revealed[index]) return;

    gameState.incrementMoves();
    gameState.incrementComparisons();
    _revealed[index] = true;
    cells[index].showValue = true;
    feedback.tapFeedback();

    if (_values[index] == _targetValue) {
      // Found it!
      cells[index].state = CellState.correct;
      cells[index].label = '✓';
      gameState.addScore(20);
      gameState.incrementCombo();
      knight.celebrate();
      knight.say('Found it at\nindex $index! 🎉', duration: 2.5);
      particles.spawnSparkles(
        cells[index].position + Vector2(cellWidth / 2, cellHeight / 2),
        count: 16,
      );
      feedback.correctFeedback();

      // Reveal remaining
      for (int i = 0; i < cells.length; i++) {
        if (!_revealed[i]) {
          cells[i].state = CellState.eliminated;
          cells[i].showValue = true;
        }
      }
      gameState.updatePedagogy(
        'Found $_targetValue at index $index! ✓\n'
        'Checks: ${_revealed.where((r) => r).length}/${_values.length}',
      );
      _currentRound++;
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (gameState.phase == LevelPhase.playing) _startRound();
      });
    } else {
      cells[index].state = CellState.highlighted;
      knight.say('${_values[index]} ≠ $_targetValue\nKeep looking...', duration: 2.0);
      gameState.updatePedagogy(
        'arr[$index]=${_values[index]} ≠ $_targetValue ✗ Keep searching!\n'
        'Comparisons: ${gameState.comparisons}',
      );
    }
  }
}
