import 'package:flutter_test/flutter_test.dart';
import 'package:array_dungeon/state/array_game_state.dart';

void main() {
  test('ArrayGameState initializes correctly', () {
    final state = ArrayGameState();
    expect(state.currentLevel, 0);
    expect(state.totalLevels, 7);
    expect(state.unlockedLevels[0], true);
    expect(state.unlockedLevels[1], false);
    expect(state.phase, LevelPhase.teaching);
  });

  test('Selecting a level sets correct info', () {
    final state = ArrayGameState();
    state.selectLevel(0);
    expect(state.conceptTitle, 'The Index Scroll');
    expect(state.phase, LevelPhase.teaching);
  });

  test('Level completion unlocks next level', () {
    final state = ArrayGameState();
    state.selectLevel(0);
    state.startPlaying();
    state.levelComplete();
    expect(state.phase, LevelPhase.success);
    expect(state.unlockedLevels[1], true);
    expect(state.starsPerLevel[0], greaterThan(0));
  });
}
