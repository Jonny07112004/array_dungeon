import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../components/array_cell.dart';
import '../components/dungeon_background.dart';
import '../components/pixel_knight.dart';
import '../components/particle_system.dart';
import '../../state/array_game_state.dart';
import '../../utils/feedback_manager.dart';
import '../array_dungeon_game.dart';

/// Base class for all array levels with shared logic
abstract class BaseArrayLevel extends Component with HasGameReference {
  final ArrayGameState gameState;
  final List<ArrayCell> cells = [];
  final Random rng = Random();

  // Layout constants
  double cellWidth = 22;
  double cellHeight = 28;
  double cellSpacing = 4;

  // Shared components
  late PixelKnight knight;
  late ParticleSystem particles;
  final FeedbackManager feedback = FeedbackManager();

  // Proximity interaction
  int? _nearestCellIndex;
  static const double interactRadius = 30.0; // how close knight must be
  int? _lastHighlightedProximity;

  BaseArrayLevel(this.gameState);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Add dungeon background
    add(DungeonBackground());

    // Add particle system
    particles = ParticleSystem();
    add(particles);

    // Add knight — player controlled
    knight = PixelKnight(position: Vector2(-180, 40));
    knight.playerControlled = true;
    add(knight);

    // Initialize level
    initLevel();
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update proximity detection when playing
    if (gameState.phase == LevelPhase.playing && knight.playerControlled) {
      _updateProximity();

      // Spawn dust when walking
      if (knight.isWalking && knight.inputDirection.length > 0.1) {
        particles.spawnDust(
          knight.position + Vector2(knight.width / 2, knight.height),
          count: 1,
        );
      }
    }
  }

  /// Find nearest cell to knight and highlight it
  void _updateProximity() {
    final knightCenter = knight.center;
    double minDist = double.infinity;
    int? nearest;

    for (int i = 0; i < cells.length; i++) {
      final cellCenter = cells[i].position + Vector2(cellWidth / 2, cellHeight / 2);
      final dist = (knightCenter - cellCenter).length;
      if (dist < minDist) {
        minDist = dist;
        nearest = i;
      }
    }

    if (minDist <= interactRadius && nearest != null) {
      _nearestCellIndex = nearest;
    } else {
      _nearestCellIndex = null;
    }

    // Update proximity highlight
    if (_lastHighlightedProximity != _nearestCellIndex) {
      // Remove old proximity glow (only if it was a normal cell)
      if (_lastHighlightedProximity != null &&
          _lastHighlightedProximity! < cells.length) {
        final oldCell = cells[_lastHighlightedProximity!];
        if (oldCell.state == CellState.highlighted && oldCell.label == '▶') {
          oldCell.state = CellState.normal;
          oldCell.label = null;
        }
      }
      // Add new proximity glow
      if (_nearestCellIndex != null) {
        final newCell = cells[_nearestCellIndex!];
        if (newCell.state == CellState.normal) {
          newCell.state = CellState.highlighted;
          newCell.label = '▶';
        }
      }
      _lastHighlightedProximity = _nearestCellIndex;
    }
  }

  /// Called when player presses interact (Space / action button)
  void interactWithNearestCell() {
    if (gameState.phase != LevelPhase.playing) return;
    if (_nearestCellIndex == null) {
      knight.say('Get closer to\na cell first!', duration: 1.5);
      return;
    }
    // Remove proximity highlight before triggering tap
    final idx = _nearestCellIndex!;
    if (idx < cells.length && cells[idx].label == '▶') {
      cells[idx].label = null;
    }
    onCellTapped(idx);
  }

  /// Override to set up the array and initial state
  void initLevel();

  /// Override to handle cell taps
  void onCellTapped(int index);

  /// Creates and positions array cells on screen
  void createCells(List<int> values, {
    bool showValues = true,
    CellState initialState = CellState.normal,
  }) {
    // Remove existing cells
    for (final cell in cells) {
      cell.removeFromParent();
    }
    cells.clear();
    _nearestCellIndex = null;
    _lastHighlightedProximity = null;

    final totalWidth = values.length * (cellWidth + cellSpacing) - cellSpacing;
    final startX = -totalWidth / 2;
    const startY = 15.0;

    for (int i = 0; i < values.length; i++) {
      final cell = ArrayCell(
        index: i,
        value: values[i],
        state: initialState,
        showValue: showValues,
        onTap: onCellTapped,
        position: Vector2(
          startX + i * (cellWidth + cellSpacing),
          startY,
        ),
        size: Vector2(cellWidth, cellHeight),
      );
      cells.add(cell);
      add(cell);
    }

    gameState.setArrayData(values);
  }

  /// Highlights a specific cell
  void highlightCell(int index, {CellState state = CellState.highlighted, String? label}) {
    if (index >= 0 && index < cells.length) {
      cells[index].state = state;
      cells[index].label = label;
    }
  }

  /// Resets all cells to normal state
  void resetCellStates() {
    for (final cell in cells) {
      cell.state = CellState.normal;
      cell.label = null;
    }
    _lastHighlightedProximity = null;
  }

  /// Generate random array values
  List<int> generateRandomArray(int length, {int min = 1, int max = 99}) {
    return List.generate(length, (_) => min + rng.nextInt(max - min + 1));
  }

  /// Generate sorted array values
  List<int> generateSortedArray(int length, {int min = 1, int max = 99}) {
    final list = generateRandomArray(length, min: min, max: max);
    list.sort();
    return list;
  }

  /// Shared: Handle correct answer with knight celebration + particles
  void onCorrectAnswer(int cellIndex, {String? dialogue}) {
    cells[cellIndex].state = CellState.correct;
    knight.celebrate();
    knight.say(dialogue ?? 'Correct! ✓', duration: 2.0);
    particles.spawnSparkles(cells[cellIndex].position + Vector2(cellWidth / 2, cellHeight / 2));
    feedback.correctFeedback();
    gameState.incrementCombo();
    gameState.setCharacterMood(CharacterMood.happy);
  }

  /// Shared: Handle wrong answer with knight hurt + screen shake
  void onWrongAnswer(int cellIndex, {String? dialogue}) {
    cells[cellIndex].state = CellState.wrong;
    cells[cellIndex].shake();
    knight.hurt();
    knight.say(dialogue ?? 'Ouch! Try again...', duration: 2.0);
    particles.spawnError(cells[cellIndex].position + Vector2(cellWidth / 2, cellHeight / 2));
    feedback.wrongFeedback();
    gameState.incrementMistakes();
    gameState.setCharacterMood(CharacterMood.hurt);

    // Screen shake
    final game = findGame();
    if (game is ArrayDungeonGame) {
      game.screenShake(intensity: 3, duration: 0.25);
    }

    // Check health
    final gameOver = gameState.loseHealth();
    if (gameOver) {
      Future.delayed(const Duration(milliseconds: 600), () {
        gameState.levelFailed();
      });
    }
  }

  /// Shared: Complete level with confetti
  void completeLevel() {
    knight.celebrate();
    knight.say('Victory! 🎉', duration: 4.0);
    particles.spawnConfetti();
    feedback.levelCompleteFeedback();
    gameState.levelComplete();
  }

  /// Position knight near a cell index (scripted movement)
  void moveKnightToCell(int index, {VoidCallback? onArrive}) {
    if (index >= 0 && index < cells.length) {
      final targetPos = Vector2(
        cells[index].position.x - 4,
        cells[index].position.y - 6,
      );
      knight.playerControlled = false; // temporarily disable player control
      knight.walkTo(targetPos, onArrive: () {
        knight.playerControlled = true; // re-enable
        onArrive?.call();
      });
      feedback.stepFeedback();
    }
  }
}
