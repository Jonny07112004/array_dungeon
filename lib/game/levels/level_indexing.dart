import 'base_array_level.dart';
import '../components/array_cell.dart';
import '../../state/array_game_state.dart';

/// Level 1 — Array Indexing & Access
/// Player answers questions like "What value is at index 3?"
/// and "Which index holds value 42?"
class LevelIndexing extends BaseArrayLevel {
  List<int> _values = [];
  int _currentRound = 0;
  final int _totalRounds = 5;
  bool _askingForIndex = false;
  int _questionTarget = 0;
  int _correctAnswer = 0;

  LevelIndexing(super.gameState);

  @override
  void initLevel() {
    _values = generateRandomArray(8, min: 10, max: 99);
    createCells(_values);
    _currentRound = 0;

    // Position knight at the start
    knight.say("Let's learn about\narray indices!", duration: 2.5);
    knight.think();
    _generateQuestion();
  }

  void _generateQuestion() {
    if (_currentRound >= _totalRounds) {
      gameState.updatePedagogy(
        'Level Complete! You mastered array indexing! '
        'Score: ${gameState.score} | Mistakes: ${gameState.mistakes}',
      );
      completeLevel();
      return;
    }

    resetCellStates();

    if (_currentRound < 3) {
      _askingForIndex = false;
      _questionTarget = rng.nextInt(_values.length);
      _correctAnswer = _questionTarget;

      knight.think();
      knight.say('Tap index $_questionTarget', duration: 5.0);

      gameState.updatePedagogy(
        'Round ${_currentRound + 1}/$_totalRounds: '
        'Tap the cell at index $_questionTarget\n'
        'Remember: indexing starts at 0!',
      );
    } else {
      _askingForIndex = true;
      final targetIdx = rng.nextInt(_values.length);
      _questionTarget = _values[targetIdx];
      _correctAnswer = targetIdx;

      knight.think();
      knight.say('Find value $_questionTarget', duration: 5.0);

      gameState.updatePedagogy(
        'Round ${_currentRound + 1}/$_totalRounds: '
        'Find the cell with value $_questionTarget\n'
        'Which index holds this value?',
      );
    }
  }

  @override
  void onCellTapped(int index) {
    if (gameState.phase != LevelPhase.playing) return;

    gameState.incrementMoves();
    feedback.tapFeedback();

    if (index == _correctAnswer) {
      // Correct!
      gameState.addScore(10);
      _currentRound++;

      if (_askingForIndex) {
        onCorrectAnswer(index,
          dialogue: 'arr[$index] = ${_values[index]} ✓');
        gameState.updatePedagogy(
          'Correct! arr[$index] = ${_values[index]} ✓\n'
          'The value $_questionTarget is at index $index.',
        );
      } else {
        onCorrectAnswer(index,
          dialogue: 'Index $_questionTarget! ✓');
        gameState.updatePedagogy(
          'Correct! arr[$_questionTarget] = ${_values[_questionTarget]} ✓\n'
          'Index $_questionTarget holds value ${_values[_questionTarget]}.',
        );
      }

      Future.delayed(const Duration(milliseconds: 1500), () {
        if (gameState.phase == LevelPhase.playing) {
          _generateQuestion();
        }
      });
    } else {
      // Wrong!
      if (_askingForIndex) {
        onWrongAnswer(index,
          dialogue: 'That\'s ${_values[index]},\nnot $_questionTarget!');
        gameState.updatePedagogy(
          'Wrong! arr[$index] = ${_values[index]}, not $_questionTarget.\n'
          'Try again! Find where $_questionTarget is stored.',
        );
      } else {
        onWrongAnswer(index,
          dialogue: 'That\'s index $index,\nnot $_questionTarget!');
        gameState.updatePedagogy(
          'Wrong! That\'s index $index, not index $_questionTarget.\n'
          'Try again! Tap the cell at index $_questionTarget.',
        );
      }

      Future.delayed(const Duration(milliseconds: 800), () {
        if (index < cells.length && gameState.phase == LevelPhase.playing) {
          cells[index].state = CellState.normal;
        }
      });
    }
  }
}
