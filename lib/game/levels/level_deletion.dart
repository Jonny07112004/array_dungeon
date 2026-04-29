import 'package:flame/components.dart';
import 'base_array_level.dart';
import '../components/array_cell.dart';
import '../../state/array_game_state.dart';

/// Level 4 — Array Deletion
/// A "cursed" cell is marked. Player taps it to delete.
class LevelDeletion extends BaseArrayLevel {
  List<int> _values = [];
  int _cursedIndex = 0;
  int _currentRound = 0;
  final int _totalRounds = 3;
  bool _animating = false;
  int _oldLength = 0;

  LevelDeletion(super.gameState);

  @override
  void initLevel() {
    _currentRound = 0;
    knight.say('Delete the cursed\ntiles! ☠', duration: 2.5);
    _startRound();
  }

  void _startRound() {
    if (_currentRound >= _totalRounds) {
      gameState.updatePedagogy(
        'Level Complete! You mastered array deletion! ✓\n'
        'Remember: deleting shifts elements LEFT ← O(n)',
      );
      completeLevel();
      return;
    }

    _values = generateRandomArray(7 - _currentRound, min: 10, max: 99);
    createCells(_values);

    // Mark a random cell as cursed
    _cursedIndex = 1 + rng.nextInt(_values.length - 2);
    cells[_cursedIndex].state = CellState.wrong;
    cells[_cursedIndex].label = '☠';
    _animating = false;
    _oldLength = _values.length;

    knight.think();
    knight.say('Find the ☠ cell\nat index $_cursedIndex!', duration: 4.0);

    gameState.updatePedagogy(
      'Round ${_currentRound + 1}/$_totalRounds: '
      'Delete the CURSED cell!\n'
      'Tap the red cell at index $_cursedIndex to remove it.\n'
      'arr.length = ${_values.length}',
    );
  }

  @override
  void onCellTapped(int index) {
    if (gameState.phase != LevelPhase.playing) return;
    if (_animating) return;

    gameState.incrementMoves();
    feedback.tapFeedback();

    if (index == _cursedIndex) {
      // Correct!
      _animating = true;
      gameState.addScore(15);

      knight.celebrate();
      knight.say('Banished! ← Shifting', duration: 2.0);

      gameState.updatePedagogy(
        'Deleting arr[$_cursedIndex] = ${_values[_cursedIndex]}!\n'
        'Watch elements shift LEFT ← to fill the gap...',
      );

      // Mark cells that will shift
      for (int i = _cursedIndex + 1; i < cells.length; i++) {
        cells[i].state = CellState.shifting;
        cells[i].label = '←';
      }
      cells[_cursedIndex].state = CellState.eliminated;
      cells[_cursedIndex].destroyOut();
      feedback.swapFeedback();
      particles.spawnError(
        cells[_cursedIndex].position + Vector2(cellWidth / 2, cellHeight / 2),
        count: 12,
      );

      Future.delayed(const Duration(milliseconds: 1200), () {
        _values.removeAt(_cursedIndex);
        createCells(_values);

        knight.say('Length: $_oldLength → ${_values.length}', duration: 2.0);
        gameState.updatePedagogy(
          'Deleted! Elements shifted left.\n'
          'Old length: $_oldLength → New length: ${_values.length}\n'
          '${_oldLength - 1 - _cursedIndex} elements shifted.',
        );

        Future.delayed(const Duration(milliseconds: 2000), () {
          _currentRound++;
          _startRound();
        });
      });
    } else {
      onWrongAnswer(index,
        dialogue: 'Not this one!\nFind the ☠ cell!');
      gameState.updatePedagogy(
        'Wrong cell! The cursed cell is at index $_cursedIndex.\n'
        'Look for the red ☠ cell and tap it.',
      );
    }
  }
}
