import 'package:flame/components.dart';
import 'base_array_level.dart';
import '../components/array_cell.dart';
import '../../state/array_game_state.dart';

/// Level 3 — Array Insertion
/// Player inserts a value at the correct position in a sorted array.
class LevelInsertion extends BaseArrayLevel {
  List<int> _values = [];
  int _insertValue = 0;
  int _currentRound = 0;
  final int _totalRounds = 3;
  bool _animating = false;

  LevelInsertion(super.gameState);

  @override
  void initLevel() {
    _currentRound = 0;
    knight.say('Time to learn\ninsertion!', duration: 2.5);
    _startRound();
  }

  void _startRound() {
    if (_currentRound >= _totalRounds) {
      gameState.updatePedagogy(
        'Level Complete! You mastered array insertion! ✓\n'
        'Remember: inserting shifts elements RIGHT → O(n)',
      );
      completeLevel();
      return;
    }

    // Generate a sorted array of 6 elements
    _values = generateSortedArray(6, min: 5, max: 50);

    // Pick a value to insert that fits somewhere in the middle
    final insertIdx = 1 + rng.nextInt(_values.length - 1);
    _insertValue = _values[insertIdx] - 1;
    while (_values.contains(_insertValue)) {
      _insertValue--;
    }

    createCells(_values);
    _animating = false;

    knight.think();
    knight.say('Insert $_insertValue\nin sorted order!', duration: 4.0);

    gameState.updatePedagogy(
      'Round ${_currentRound + 1}/$_totalRounds: Insert value $_insertValue\n'
      'Tap WHERE to insert it (maintain sorted order).\n'
      'Elements will shift right to make room.',
    );
  }

  @override
  void onCellTapped(int index) {
    if (gameState.phase != LevelPhase.playing) return;
    if (_animating) return;

    gameState.incrementMoves();
    feedback.tapFeedback();

    // Find the correct insertion index
    int correctIndex = 0;
    for (int i = 0; i < _values.length; i++) {
      if (_values[i] < _insertValue) {
        correctIndex = i + 1;
      }
    }

    if (index == correctIndex) {
      final actualInsertIndex = correctIndex;
      _animating = true;
      gameState.addScore(15);

      knight.celebrate();
      knight.say('Shifting right →', duration: 2.0);

      gameState.updatePedagogy(
        'Correct! Inserting $_insertValue at index $actualInsertIndex.\n'
        'Watch elements shift RIGHT → to make room...',
      );

      // Animate: shift cells right, then insert
      for (int i = cells.length - 1; i >= actualInsertIndex; i--) {
        cells[i].state = CellState.shifting;
        cells[i].label = '→';
      }
      feedback.swapFeedback();

      Future.delayed(const Duration(milliseconds: 1000), () {
        _values.insert(actualInsertIndex, _insertValue);
        createCells(_values);
        cells[actualInsertIndex].state = CellState.inserting;
        cells[actualInsertIndex].label = 'NEW';
        cells[actualInsertIndex].growIn();
        particles.spawnSparkles(
          cells[actualInsertIndex].position + Vector2(cellWidth / 2, cellHeight / 2),
        );
        feedback.correctFeedback();

        gameState.updatePedagogy(
          'Inserted! arr = ${_values.toString()}\n'
          'Old length: ${_values.length - 1} → New length: ${_values.length}\n'
          '${_values.length - 1 - actualInsertIndex} elements shifted right.',
        );

        Future.delayed(const Duration(milliseconds: 2000), () {
          _currentRound++;
          _startRound();
        });
      });
    } else {
      onWrongAnswer(index,
        dialogue: '$_insertValue doesn\'t\ngo here!');
      gameState.updatePedagogy(
        'Not here! $_insertValue must go in sorted position.\n'
        'Hint: find where $_insertValue fits between values.\n'
        'arr[$index] = ${_values[index]}',
      );

      Future.delayed(const Duration(milliseconds: 800), () {
        if (index < cells.length && gameState.phase == LevelPhase.playing) {
          cells[index].state = CellState.normal;
        }
      });
    }
  }
}
