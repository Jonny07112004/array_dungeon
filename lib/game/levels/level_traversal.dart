import 'package:flame/components.dart';
import 'base_array_level.dart';
import '../components/array_cell.dart';
import '../../state/array_game_state.dart';

/// Level 2 — Array Traversal & Sum
/// Knight walks through each cell, collecting values.
/// Player must tap cells in order left to right.
class LevelTraversal extends BaseArrayLevel {
  List<int> _values = [];
  int _currentIndex = -1;
  int _runningSum = 0;
  bool _waitingForTap = false;
  bool _traversalComplete = false;

  LevelTraversal(super.gameState);

  @override
  void initLevel() {
    _values = generateRandomArray(8, min: 1, max: 20);
    createCells(_values);
    _runningSum = 0;
    _currentIndex = -1;
    _waitingForTap = true;
    _traversalComplete = false;

    // Position knight before first cell
    knight.position = Vector2(cells[0].position.x - 30, cells[0].position.y - 6);
    knight.say('Collect all gems\nleft to right!', duration: 2.5);

    gameState.updatePedagogy(
      'Traverse the array! Tap cells left to right\n'
      'to collect gems. Watch the running sum grow.\n'
      'sum = 0',
    );
  }

  @override
  void onCellTapped(int index) {
    if (gameState.phase != LevelPhase.playing) return;
    if (!_waitingForTap) return;
    if (_traversalComplete) return;

    final expectedIndex = _currentIndex + 1;
    feedback.tapFeedback();

    if (index == expectedIndex) {
      // Correct! Walk to this cell
      _waitingForTap = false;
      gameState.incrementMoves();

      cells[index].state = CellState.highlighted;
      cells[index].label = 'i=$index';

      // Walk knight to cell
      moveKnightToCell(index, onArrive: () {
        _currentIndex = index;
        _runningSum += _values[index];
        cells[index].state = CellState.correct;
        gameState.addScore(5);
        gameState.incrementCombo();
        particles.spawnGemCollect(
          cells[index].position + Vector2(cellWidth / 2, cellHeight / 2),
        );
        feedback.collectFeedback();
        knight.celebrate();

        if (_currentIndex >= _values.length - 1) {
          // Traversal complete!
          _traversalComplete = true;
          knight.say('Sum = $_runningSum! 🎉', duration: 3.0);
          gameState.updatePedagogy(
            'Traversal complete! ✓\n'
            'sum = $_runningSum (visited all ${_values.length} elements)\n'
            'for(i=0; i<arr.length; i++) sum += arr[i]',
          );
          completeLevel();
        } else {
          knight.say('sum = $_runningSum\nNext: index ${_currentIndex + 1}', duration: 3.0);
          gameState.updatePedagogy(
            'Collected arr[$index] = ${_values[index]} ✓\n'
            'Running sum = $_runningSum\n'
            'Next: tap cell at index ${_currentIndex + 1}',
          );
          _waitingForTap = true;
        }
      });
    } else {
      // Wrong order!
      cells[index].shake();
      gameState.incrementMistakes();
      final gameOver = gameState.loseHealth();
      knight.hurt();
      knight.say('Go left → right!\nNext is index $expectedIndex', duration: 2.5);
      feedback.wrongFeedback();
      particles.spawnError(
        cells[index].position + Vector2(cellWidth / 2, cellHeight / 2),
      );
      gameState.updatePedagogy(
        'Wrong order! Traversal goes left → right.\n'
        'Next cell is index $expectedIndex, not $index.\n'
        'sum so far = $_runningSum',
      );
      if (gameOver) {
        Future.delayed(const Duration(milliseconds: 600), () {
          gameState.levelFailed();
        });
      }
    }
  }
}
