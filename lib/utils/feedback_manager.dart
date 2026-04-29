import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Manages haptic feedback, sound effects, and screen shake triggers
class FeedbackManager {
  static final FeedbackManager _instance = FeedbackManager._();
  factory FeedbackManager() => _instance;
  FeedbackManager._();

  bool _soundEnabled = true;
  bool _hapticEnabled = true;
  bool _initialized = false;
  String? _currentBgm;

  bool get soundEnabled => _soundEnabled;
  bool get hapticEnabled => _hapticEnabled;

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    if (!_soundEnabled) {
      try { FlameAudio.bgm.stop(); } catch (_) {}
    } else if (_currentBgm != null) {
      try { FlameAudio.bgm.play(_currentBgm!, volume: 0.25); } catch (_) {}
    }
  }

  void toggleHaptic() => _hapticEnabled = !_hapticEnabled;

  /// Pre-load audio assets
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      FlameAudio.bgm.initialize();
    } catch (_) {}
  }

  /// Tap feedback
  void tapFeedback() {
    _playSound('tap.mp3');
    _lightHaptic();
  }

  /// Correct answer
  void correctFeedback() {
    _playSound('correct.mp3');
    _mediumHaptic();
  }

  /// Wrong answer
  void wrongFeedback() {
    _playSound('wrong.mp3');
    _heavyHaptic();
  }

  /// Level complete
  void levelCompleteFeedback() {
    _playSound('level_complete.mp3');
    _heavyHaptic();
  }

  /// Swap sound
  void swapFeedback() {
    _playSound('swap.mp3');
    _lightHaptic();
  }

  /// Walk step
  void stepFeedback() {
    _playSound('step.mp3');
  }

  /// Collect gem
  void collectFeedback() {
    _playSound('collect.mp3');
    _lightHaptic();
  }

  void _playSound(String filename) {
    if (!_soundEnabled) return;
    try {
      FlameAudio.play(filename, volume: 0.5);
    } catch (_) {
      // Audio not available — silently ignore
    }
  }

  void _lightHaptic() {
    if (!_hapticEnabled || kIsWeb) return;
    HapticFeedback.lightImpact();
  }

  void _mediumHaptic() {
    if (!_hapticEnabled || kIsWeb) return;
    HapticFeedback.mediumImpact();
  }

  void _heavyHaptic() {
    if (!_hapticEnabled || kIsWeb) return;
    HapticFeedback.heavyImpact();
  }

  /// Play background music loop
  void playBgm(String filename) {
    if (!_soundEnabled) return;
    if (_currentBgm == filename) return; // Already playing this track

    try {
      if (_currentBgm != null) {
        FlameAudio.bgm.stop();
      }
      _currentBgm = filename;
      FlameAudio.bgm.play(filename, volume: 0.25);
    } catch (_) {
      // Audio not available
    }
  }

  /// Stop current background music
  void stopBgm() {
    try {
      FlameAudio.bgm.stop();
      _currentBgm = null;
    } catch (_) {}
  }
}
