import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// A single particle with physics
class _Particle {
  Vector2 position;
  Vector2 velocity;
  double life;
  double maxLife;
  Color color;
  double size;
  double gravity;

  _Particle({
    required this.position,
    required this.velocity,
    required this.life,
    required this.color,
    this.size = 2,
    this.gravity = 0,
  }) : maxLife = life;

  bool get isDead => life <= 0;
  double get alpha => (life / maxLife).clamp(0, 1);
}

/// Types of particle bursts
enum ParticleType { sparkle, error, confetti, dust, gem }

/// Particle system component for visual effects
class ParticleSystem extends PositionComponent {
  final List<_Particle> _particles = [];
  final Random _rng = Random();

  ParticleSystem() : super(priority: 100);

  /// Spawn sparkle particles at a position (correct answer)
  void spawnSparkles(Vector2 pos, {int count = 12}) {
    final colors = [
      const Color(0xFFfbf236),
      const Color(0xFF99e550),
      const Color(0xFFf7d354),
      Colors.white,
    ];
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * 2 * pi;
      final speed = 30 + _rng.nextDouble() * 60;
      _particles.add(_Particle(
        position: pos.clone(),
        velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
        life: 0.5 + _rng.nextDouble() * 0.5,
        color: colors[_rng.nextInt(colors.length)],
        size: 1 + _rng.nextDouble() * 2,
        gravity: 30,
      ));
    }
  }

  /// Spawn error particles (wrong answer)
  void spawnError(Vector2 pos, {int count = 8}) {
    final colors = [
      const Color(0xFFac3232),
      const Color(0xFFd95763),
      const Color(0xFFdf7126),
    ];
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * 2 * pi;
      final speed = 20 + _rng.nextDouble() * 40;
      _particles.add(_Particle(
        position: pos.clone(),
        velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
        life: 0.3 + _rng.nextDouble() * 0.3,
        color: colors[_rng.nextInt(colors.length)],
        size: 1.5 + _rng.nextDouble() * 1.5,
        gravity: 20,
      ));
    }
  }

  /// Confetti rain from top (level complete)
  void spawnConfetti({int count = 40, double width = 400}) {
    final colors = [
      const Color(0xFFfbf236),
      const Color(0xFF6abe30),
      const Color(0xFF5b6ee1),
      const Color(0xFFd95763),
      const Color(0xFFdf7126),
      const Color(0xFF37946e),
      Colors.white,
    ];
    for (int i = 0; i < count; i++) {
      _particles.add(_Particle(
        position: Vector2(
          -width / 2 + _rng.nextDouble() * width,
          -160 - _rng.nextDouble() * 40,
        ),
        velocity: Vector2(
          -15 + _rng.nextDouble() * 30,
          40 + _rng.nextDouble() * 60,
        ),
        life: 2.0 + _rng.nextDouble() * 2.0,
        color: colors[_rng.nextInt(colors.length)],
        size: 1.5 + _rng.nextDouble() * 2.5,
        gravity: 10,
      ));
    }
  }

  /// Dust trail behind walking knight
  void spawnDust(Vector2 pos, {int count = 3}) {
    for (int i = 0; i < count; i++) {
      _particles.add(_Particle(
        position: pos.clone() + Vector2(_rng.nextDouble() * 4, 0),
        velocity: Vector2(-5 + _rng.nextDouble() * 10, -10 - _rng.nextDouble() * 10),
        life: 0.3 + _rng.nextDouble() * 0.2,
        color: const Color(0xFF696a6a),
        size: 1 + _rng.nextDouble(),
        gravity: -5,
      ));
    }
  }

  /// Gem collect effect
  void spawnGemCollect(Vector2 pos, {int count = 8}) {
    final colors = [
      const Color(0xFF6abe30),
      const Color(0xFF99e550),
      const Color(0xFFfbf236),
    ];
    for (int i = 0; i < count; i++) {
      final angle = -pi / 2 + (_rng.nextDouble() - 0.5) * pi;
      final speed = 30 + _rng.nextDouble() * 50;
      _particles.add(_Particle(
        position: pos.clone(),
        velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
        life: 0.4 + _rng.nextDouble() * 0.4,
        color: colors[_rng.nextInt(colors.length)],
        size: 1.5 + _rng.nextDouble() * 1,
        gravity: 40,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    for (final p in _particles) {
      p.position += p.velocity * dt;
      p.velocity.y += p.gravity * dt;
      p.life -= dt;
    }
    _particles.removeWhere((p) => p.isDead);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    for (final p in _particles) {
      final paint = Paint()
        ..color = p.color.withAlpha((p.alpha * 255).toInt());
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(p.position.x, p.position.y),
          width: p.size,
          height: p.size,
        ),
        paint,
      );
    }
  }
}
