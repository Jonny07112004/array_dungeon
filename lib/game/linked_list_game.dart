import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/camera.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/linked_list_game_state.dart';
import 'levels/base_linked_list_level.dart';
import 'levels/linked_list_level_1.dart';
import 'levels/linked_list_level_2.dart';
import 'levels/linked_list_level_3.dart';
import 'levels/linked_list_level_4.dart';
import 'levels/linked_list_level_5.dart';

class LinkedListGame extends FlameGame with KeyboardEvents {
  final LinkedListGameState gameState;

  double _shakeTimer = 0;
  double _shakeIntensity = 0;
  final Random _rng = Random();

  final Set<LogicalKeyboardKey> _pressedKeys = {};
  BaseLinkedListLevel? _currentLevel;

  LinkedListGame(this.gameState)
    : super(
        camera: CameraComponent.withFixedResolution(width: 420, height: 280),
      );

  @override
  Color backgroundColor() => const Color(0xFF0f0e17);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _loadLevel();
  }

  void _loadLevel() {
    world.removeAll(world.children);
    
    switch (gameState.currentLevel) {
      case 0:
        _currentLevel = LinkedListLevel1(gameState);
        break;
      case 1:
        _currentLevel = LinkedListLevel2(gameState);
        break;
      case 2:
        _currentLevel = LinkedListLevel3(gameState);
        break;
      case 3:
        _currentLevel = LinkedListLevel4(gameState);
        break;
      case 4:
        _currentLevel = LinkedListLevel5(gameState);
        break;
      default:
        _currentLevel = LinkedListLevel1(gameState);
    }
    
    world.add(_currentLevel!);
  }

  void screenShake({double intensity = 3, double duration = 0.3}) {
    _shakeIntensity = intensity;
    _shakeTimer = duration;
  }

  void setJoystickInput(double dx, double dy) {
    if (_currentLevel != null && _currentLevel!.isMounted) {
      _currentLevel!.knight.inputDirection = Vector2(dx, dy);
    }
  }

  void triggerInteract() {
    if (_currentLevel != null && _currentLevel!.isMounted) {
      _currentLevel!.interactWithNearestNode();
    }
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _pressedKeys.clear();
    _pressedKeys.addAll(keysPressed);

    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.space ||
          event.logicalKey == LogicalKeyboardKey.enter) {
        triggerInteract();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.handled;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_pressedKeys.isNotEmpty && _currentLevel != null && _currentLevel!.isMounted) {
      double dx = 0, dy = 0;
      if (_pressedKeys.contains(LogicalKeyboardKey.keyW) ||
          _pressedKeys.contains(LogicalKeyboardKey.arrowUp)) {
        dy -= 1;
      }
      if (_pressedKeys.contains(LogicalKeyboardKey.keyS) ||
          _pressedKeys.contains(LogicalKeyboardKey.arrowDown)) {
        dy += 1;
      }
      if (_pressedKeys.contains(LogicalKeyboardKey.keyA) ||
          _pressedKeys.contains(LogicalKeyboardKey.arrowLeft)) {
        dx -= 1;
      }
      if (_pressedKeys.contains(LogicalKeyboardKey.keyD) ||
          _pressedKeys.contains(LogicalKeyboardKey.arrowRight)) {
        dx += 1;
      }
      _currentLevel!.knight.inputDirection = Vector2(dx, dy);
    } else if (_currentLevel != null && _currentLevel!.isMounted) {
      if (_currentLevel!.knight.playerControlled) {
        _currentLevel!.knight.inputDirection = Vector2.zero();
      }
    }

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
