import 'dart:math';
import 'package:flame/camera.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/array_game_state.dart';
import 'levels/base_array_level.dart';
import 'levels/level_deletion.dart';
import 'levels/level_indexing.dart';
import 'levels/level_insertion.dart';
import 'levels/level_merge_sort.dart';
import 'levels/level_reversal.dart';
import 'levels/level_search.dart';
import 'levels/level_sorting.dart';
import 'levels/level_traversal.dart';

class ArrayDungeonGame extends FlameGame with KeyboardEvents {
  final ArrayGameState gameState;

  // Screen shake
  double _shakeTimer = 0;
  double _shakeIntensity = 0;
  final Random _rng = Random();

  // Input state
  final Set<LogicalKeyboardKey> _pressedKeys = {};
  final Vector2 _joystickDirection = Vector2.zero();

  // Reference to current level
  BaseArrayLevel? _currentLevel;

  ArrayDungeonGame(this.gameState)
      : super(
          camera: CameraComponent.withFixedResolution(width: 420, height: 280),
        );

  @override
  Color backgroundColor() => const Color(0xFF0f0e17);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    loadLevel(gameState.currentLevel);
  }

  void loadLevel(int levelIndex) {
    world.removeAll(world.children);
    _currentLevel = null;
    _pressedKeys.clear();
    _joystickDirection.setZero();

    BaseArrayLevel level;
    switch (levelIndex) {
      case 0:
        level = LevelIndexing(gameState);
        break;
      case 1:
        level = LevelTraversal(gameState);
        break;
      case 2:
        level = LevelInsertion(gameState);
        break;
      case 3:
        level = LevelDeletion(gameState);
        break;
      case 4:
        level = LevelSearch(gameState);
        break;
      case 5:
        level = LevelSorting(gameState);
        break;
      case 6:
        level = LevelMergeSort(gameState);
        break;
      case 7:
        level = LevelReversal(gameState);
        break;
      default:
        level = LevelIndexing(gameState);
    }

    _currentLevel = level;
    world.add(level);
  }

  /// Trigger screen shake effect
  void screenShake({double intensity = 3, double duration = 0.3}) {
    _shakeIntensity = intensity;
    _shakeTimer = duration;
  }

  /// Apply joystick/external input to knight movement
  void setJoystickInput(double dx, double dy) {
    _joystickDirection.setValues(dx, dy);
    final level = _currentLevel;
    if (level != null && level.isMounted) {
      level.knight.inputDirection = _joystickDirection.clone();
    }
  }

  /// Trigger interact from external (joystick action button)
  void triggerInteract() {
    final level = _currentLevel;
    if (level != null && level.isMounted) {
      level.interactWithNearestCell();
    }
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _pressedKeys
      ..clear()
      ..addAll(keysPressed);

    // Space / Enter = interact
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.space ||
            event.logicalKey == LogicalKeyboardKey.enter)) {
      triggerInteract();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  void update(double dt) {
    super.update(dt);

    final level = _currentLevel;
    if (level != null && level.isMounted && level.knight.playerControlled) {
      double keyboardDx = 0;
      double keyboardDy = 0;
      if (_pressedKeys.contains(LogicalKeyboardKey.keyW) ||
          _pressedKeys.contains(LogicalKeyboardKey.arrowUp)) {
        keyboardDy -= 1;
      }
      if (_pressedKeys.contains(LogicalKeyboardKey.keyS) ||
          _pressedKeys.contains(LogicalKeyboardKey.arrowDown)) {
        keyboardDy += 1;
      }
      if (_pressedKeys.contains(LogicalKeyboardKey.keyA) ||
          _pressedKeys.contains(LogicalKeyboardKey.arrowLeft)) {
        keyboardDx -= 1;
      }
      if (_pressedKeys.contains(LogicalKeyboardKey.keyD) ||
          _pressedKeys.contains(LogicalKeyboardKey.arrowRight)) {
        keyboardDx += 1;
      }

      // Keyboard takes priority. If keyboard is idle, preserve joystick direction.
      if (keyboardDx != 0 || keyboardDy != 0) {
        level.knight.inputDirection = Vector2(keyboardDx, keyboardDy);
      } else {
        level.knight.inputDirection = _joystickDirection.clone();
      }
    }

    // Screen shake
    if (_shakeTimer > 0) {
      _shakeTimer -= dt;
      final offsetX = (_rng.nextDouble() - 0.5) * _shakeIntensity * 2;
      final offsetY = (_rng.nextDouble() - 0.5) * _shakeIntensity * 2;
      camera.viewfinder.position = Vector2(offsetX, offsetY);

      if (_shakeTimer <= 0) {
        camera.viewfinder.position = Vector2.zero();
      }
    }
  }
}
