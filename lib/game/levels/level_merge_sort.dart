import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'base_array_level.dart';
import '../components/array_cell.dart';
import '../../state/array_game_state.dart';

class LevelMergeSort extends BaseArrayLevel {
  List<int> _leftHalf = [];
  List<int> _rightHalf = [];
  int _leftIndex = 0;
  int _rightIndex = 0;
  final List<ArrayCell> _mergedCells = [];

  LevelMergeSort(super.gameState);

  @override
  void initLevel() {
    _leftHalf = generateSortedArray(3, min: 1, max: 40);
    _rightHalf = generateSortedArray(3, min: 41, max: 90);

    for (final c in cells) c.removeFromParent();
    cells.clear();
    for (final c in _mergedCells) c.removeFromParent();
    _mergedCells.clear();

    _leftIndex = 0;
    _rightIndex = 0;

    const topY = -15.0;
    const bottomY = 40.0;
    
    // Left half
    double startLeftX = -110.0;
    for (int i = 0; i < 3; i++) {
      final cell = ArrayCell(
        index: i,
        value: _leftHalf[i],
        position: Vector2(startLeftX + i * (cellWidth + cellSpacing), topY),
        size: Vector2(cellWidth, cellHeight),
        onTap: onCellTapped,
        overrideColor: const Color(0xFF8338ec), // Purple
      );
      cells.add(cell);
      add(cell);
    }

    // Right half
    double startRightX = startLeftX + 3 * (cellWidth + cellSpacing) + 20.0; // gap
    for (int i = 0; i < 3; i++) {
      final cell = ArrayCell(
        index: i + 3,
        value: _rightHalf[i],
        position: Vector2(startRightX + i * (cellWidth + cellSpacing), topY),
        size: Vector2(cellWidth, cellHeight),
        onTap: onCellTapped,
        overrideColor: const Color(0xFF3a86ff), // Blue
      );
      cells.add(cell);
      add(cell);
    }

    // Merged placeholders
    double mergedStartX = -((6 * cellWidth + 5 * cellSpacing) / 2);
    for (int i = 0; i < 6; i++) {
      final cell = ArrayCell(
        index: i, // Doesn't matter
        value: 0,
        showValue: false,
        position: Vector2(mergedStartX + i * (cellWidth + cellSpacing), bottomY),
        size: Vector2(cellWidth, cellHeight),
        state: CellState.faceDown,
      );
      _mergedCells.add(cell);
      add(cell);
    }

    gameState.setArrayData([..._leftHalf, ..._rightHalf]);

    knight.say('Merge Sort!\nPick the smallest.', duration: 3.0);
    gameState.updatePedagogy(
      'MERGE phase: Compare the front of both halves.\n'
      'Tap the SMALLEST element to merge it!'
    );

    _updateHighlights();
  }

  void _updateHighlights() {
    for (final c in cells) {
      if (c.state != CellState.correct) {
        c.label = null;
      }
    }
    if (_leftIndex < 3) {
      cells[_leftIndex].label = 'L';
    }
    if (_rightIndex < 3) {
      cells[3 + _rightIndex].label = 'R';
    }
  }

  @override
  void onCellTapped(int index) {
    if (gameState.phase != LevelPhase.playing) return;
    if (index < 0 || index >= cells.length) return;
    
    // Find the cell in our cells list. The index passed is the original cell.index
    // wait, base_array_level.dart uses the index in the cells array for interactWithNearestCell.
    // Let's find the cell safely:
    final cellIdx = cells.indexWhere((c) => c.index == index);
    if (cellIdx == -1) return;
    final cell = cells[cellIdx];
    
    if (cell.state == CellState.correct) return; // already merged

    int validLeftIndex = _leftIndex < 3 ? _leftIndex : -1; // 0, 1, 2
    int validRightIndex = _rightIndex < 3 ? 3 + _rightIndex : -1; // 3, 4, 5

    if (index != validLeftIndex && index != validRightIndex) {
      onWrongAnswer(cellIdx, dialogue: 'Pick from\nthe front!');
      gameState.updatePedagogy('You can only choose the NEXT available element from either half (L or R).');
      return;
    }

    int correctIndex = -1;
    if (validLeftIndex != -1 && validRightIndex != -1) {
      if (_leftHalf[_leftIndex] <= _rightHalf[_rightIndex]) {
        correctIndex = validLeftIndex;
      } else {
        correctIndex = validRightIndex;
      }
      gameState.incrementComparisons();
    } else if (validLeftIndex != -1) {
      correctIndex = validLeftIndex;
    } else if (validRightIndex != -1) {
      correctIndex = validRightIndex;
    }

    if (index == correctIndex) {
      // Correct!
      gameState.incrementMoves();
      int mergedIndex = _leftIndex + _rightIndex;
      
      cell.animateMoveTo(_mergedCells[mergedIndex].position);
      cell.state = CellState.correct;
      cell.overrideColor = null; // revert to green
      cell.label = null;

      _mergedCells[mergedIndex].removeFromParent();

      if (index == validLeftIndex) {
        _leftIndex++;
      } else {
        _rightIndex++;
      }

      feedback.correctFeedback();
      knight.celebrate();
      knight.say('Merged!', duration: 1.0);
      gameState.addScore(10);
      gameState.updatePedagogy('Good! Merged ${cell.value}.');

      _updateHighlights();

      if (_leftIndex == 3 && _rightIndex == 3) {
        Future.delayed(const Duration(milliseconds: 600), () {
          completeLevel();
          gameState.updatePedagogy('Merge complete! Array is sorted.\nTime Complexity: O(n log n)');
        });
      }
    } else {
      // Wrong!
      onWrongAnswer(cellIdx, dialogue: 'Not the smallest!');
      gameState.updatePedagogy('Compare L and R. Pick the SMALLEST one!');
    }
  }
}
