import 'package:flame/components.dart';
import 'base_array_level.dart';
import '../components/array_cell.dart';
import '../../state/array_game_state.dart';

/// Level 6 — Bubble Sort
/// Player taps adjacent pairs to swap them, sorting the array.
class LevelSorting extends BaseArrayLevel {
  List<int> _values = [];
  int _passNumber = 0;
  bool _animating = false;
  int? _firstSelected;

  LevelSorting(super.gameState);

  @override
  void initLevel() {
    _values = generateRandomArray(6, min: 5, max: 50);
    while (_isSorted()) {
      _values = generateRandomArray(6, min: 5, max: 50);
    }
    createCells(_values);
    _passNumber = 1;
    _firstSelected = null;
    _animating = false;

    knight.say('Sort the array!\nSwap adjacent pairs.', duration: 3.0);

    gameState.updatePedagogy(
      'Bubble Sort! Tap two ADJACENT cells to swap.\n'
      'If left > right, swap them!\n'
      'Pass $_passNumber | Swaps: ${gameState.swaps}',
    );
  }

  bool _isSorted() {
    for (int i = 0; i < _values.length - 1; i++) {
      if (_values[i] > _values[i + 1]) return false;
    }
    return true;
  }

  @override
  void onCellTapped(int index) {
    if (gameState.phase != LevelPhase.playing) return;
    if (_animating) return;

    feedback.tapFeedback();

    if (_firstSelected == null) {
      _firstSelected = index;
      cells[index].state = CellState.selected;
      cells[index].label = '1st';
      knight.say('Now tap an\nadjacent cell!', duration: 2.0);
      gameState.updatePedagogy(
        'Selected arr[$index]=${_values[index]}.\n'
        'Now tap an ADJACENT cell to compare & swap.',
      );
    } else {
      final first = _firstSelected!;
      _firstSelected = null;

      // Must be adjacent
      if ((index - first).abs() != 1) {
        resetCellStates();
        gameState.incrementMistakes();
        final gameOver = gameState.loseHealth();
        knight.hurt();
        knight.say('Must be adjacent!\nTry neighbors.', duration: 2.0);
        feedback.wrongFeedback();
        gameState.updatePedagogy(
          'Cells must be ADJACENT! (next to each other)\n'
          'Tap two neighboring cells. Pass $_passNumber',
        );
        if (gameOver) {
          Future.delayed(const Duration(milliseconds: 600), () {
            gameState.levelFailed();
          });
        }
        return;
      }

      final leftIdx = first < index ? first : index;
      final rightIdx = first < index ? index : first;

      gameState.incrementMoves();

      if (_values[leftIdx] > _values[rightIdx]) {
        // Need to swap
        _animating = true;
        gameState.incrementSwaps();

        cells[leftIdx].state = CellState.shifting;
        cells[rightIdx].state = CellState.shifting;

        final temp = _values[leftIdx];
        _values[leftIdx] = _values[rightIdx];
        _values[rightIdx] = temp;

        knight.celebrate();
        knight.say('${_values[rightIdx]} > ${_values[leftIdx]}\nSwapped! ✓', duration: 1.5);
        feedback.swapFeedback();
        particles.spawnSparkles(
          cells[leftIdx].position + Vector2(cellWidth / 2, cellHeight / 2),
          count: 6,
        );

        gameState.updatePedagogy(
          '${_values[rightIdx]} > ${_values[leftIdx]} → SWAP! ✓\n'
          'Swaps: ${gameState.swaps} | Pass $_passNumber',
        );

        Future.delayed(const Duration(milliseconds: 600), () {
          createCells(_values);
          _animating = false;
          _passNumber++;

          if (_isSorted()) {
            knight.say('Array sorted! 🎉', duration: 3.0);
            gameState.updatePedagogy(
              'Array is SORTED! ✓\n'
              'Bubble Sort done in ${gameState.swaps} swaps.\n'
              'Time complexity: O(n²)',
            );
            for (final c in cells) {
              c.state = CellState.correct;
            }
            completeLevel();
          }
        });
      } else {
        // No swap needed
        cells[leftIdx].state = CellState.correct;
        cells[rightIdx].state = CellState.correct;
        gameState.addScore(5);

        knight.say('${_values[leftIdx]} ≤ ${_values[rightIdx]}\nAlready ordered!', duration: 2.0);
        feedback.correctFeedback();

        gameState.updatePedagogy(
          '${_values[leftIdx]} ≤ ${_values[rightIdx]} → No swap needed. ✓\n'
          'Already in order! Continue checking.',
        );

        Future.delayed(const Duration(milliseconds: 600), () {
          resetCellStates();
        });
      }
    }
  }
}
