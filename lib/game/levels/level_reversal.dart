import 'package:flame/components.dart';
import 'base_array_level.dart';
import '../components/array_cell.dart';
import '../../state/array_game_state.dart';

/// Level 7 — Array Reversal
/// Player swaps first↔last pairs using two-pointer technique.
class LevelReversal extends BaseArrayLevel {
  List<int> _values = [];
  int _leftPointer = 0;
  int _rightPointer = 0;
  bool _animating = false;
  int? _firstSelected;

  LevelReversal(super.gameState);

  @override
  void initLevel() {
    _values = generateRandomArray(8, min: 10, max: 99);
    createCells(_values);
    _leftPointer = 0;
    _rightPointer = _values.length - 1;
    _animating = false;
    _firstSelected = null;

    _highlightCurrentPair();

    knight.say('Reverse the array!\nUse two pointers.', duration: 3.0);

    gameState.updatePedagogy(
      'Reverse the array using two pointers!\n'
      'Tap left pointer (L) then right pointer (R) to swap.\n'
      'L=$_leftPointer, R=$_rightPointer',
    );
  }

  void _highlightCurrentPair() {
    resetCellStates();
    if (_leftPointer < _rightPointer) {
      cells[_leftPointer].state = CellState.highlighted;
      cells[_leftPointer].label = 'L';
      cells[_rightPointer].state = CellState.highlighted;
      cells[_rightPointer].label = 'R';
    }
    // Grey out already-swapped cells
    for (int i = 0; i < _leftPointer; i++) {
      cells[i].state = CellState.correct;
    }
    for (int i = _rightPointer + 1; i < cells.length; i++) {
      cells[i].state = CellState.correct;
    }
  }

  @override
  void onCellTapped(int index) {
    if (gameState.phase != LevelPhase.playing) return;
    if (_animating) return;
    if (_leftPointer >= _rightPointer) return;

    feedback.tapFeedback();

    if (_firstSelected == null) {
      // First selection — must be L or R pointer
      if (index == _leftPointer || index == _rightPointer) {
        _firstSelected = index;
        cells[index].state = CellState.selected;
        final which = index == _leftPointer ? 'L' : 'R';
        knight.say('Selected $which!\nNow tap the other.', duration: 2.0);
        gameState.updatePedagogy(
          'Selected $which pointer (index $index).\n'
          'Now tap the other pointer to swap!',
        );
      } else {
        cells[index].shake();
        gameState.incrementMistakes();
        final gameOver = gameState.loseHealth();
        knight.hurt();
        knight.say('Tap L or R\npointer only!', duration: 2.0);
        feedback.wrongFeedback();
        particles.spawnError(
          cells[index].position + Vector2(cellWidth / 2, cellHeight / 2),
        );
        gameState.updatePedagogy(
          'Tap the L or R pointer!\n'
          'L=$_leftPointer, R=$_rightPointer',
        );
        if (gameOver) {
          Future.delayed(const Duration(milliseconds: 600), () {
            gameState.levelFailed();
          });
        }
      }
    } else {
      // Second selection
      final other = _firstSelected == _leftPointer ? _rightPointer : _leftPointer;

      if (index == other) {
        // Correct swap pair!
        _animating = true;
        gameState.incrementMoves();
        gameState.incrementSwaps();

        // Swap values
        final temp = _values[_leftPointer];
        _values[_leftPointer] = _values[_rightPointer];
        _values[_rightPointer] = temp;

        cells[_leftPointer].state = CellState.shifting;
        cells[_rightPointer].state = CellState.shifting;

        knight.celebrate();
        knight.say('Swapped!\n${_values[_leftPointer]}↔${_values[_rightPointer]}', duration: 1.5);
        feedback.swapFeedback();
        particles.spawnSparkles(
          cells[_leftPointer].position + Vector2(cellWidth / 2, cellHeight / 2),
          count: 8,
        );
        particles.spawnSparkles(
          cells[_rightPointer].position + Vector2(cellWidth / 2, cellHeight / 2),
          count: 8,
        );

        gameState.updatePedagogy(
          'Swap arr[$_leftPointer]↔arr[$_rightPointer] ✓\n'
          '${_values[_rightPointer]}↔${_values[_leftPointer]}',
        );

        Future.delayed(const Duration(milliseconds: 700), () {
          _leftPointer++;
          _rightPointer--;

          createCells(_values);
          _firstSelected = null;
          _animating = false;

          if (_leftPointer >= _rightPointer) {
            // Done!
            for (final c in cells) {
              c.state = CellState.correct;
            }
            knight.say('Reversed! 🪞', duration: 3.0);
            gameState.updatePedagogy(
              'Array REVERSED! ✓\n'
              'arr = ${_values.toString()}\n'
              'Swaps: ${gameState.swaps} | O(n/2) ≈ O(n)',
            );
            completeLevel();
          } else {
            _highlightCurrentPair();
            knight.say('L=$_leftPointer, R=$_rightPointer\nSwap next!', duration: 2.5);
            gameState.updatePedagogy(
              'Pointers moved inward!\n'
              'L=$_leftPointer, R=$_rightPointer\n'
              'Swap these next. Swaps: ${gameState.swaps}',
            );
          }
        });
      } else {
        // Wrong second selection
        _firstSelected = null;
        _highlightCurrentPair();
        gameState.incrementMistakes();
        final gameOver = gameState.loseHealth();
        knight.hurt();
        knight.say('Must swap L↔R!', duration: 2.0);
        feedback.wrongFeedback();
        gameState.updatePedagogy(
          'Must swap L↔R! Tap the other pointer.\n'
          'L=$_leftPointer, R=$_rightPointer',
        );
        if (gameOver) {
          Future.delayed(const Duration(milliseconds: 600), () {
            gameState.levelFailed();
          });
        }
      }
    }
  }
}
