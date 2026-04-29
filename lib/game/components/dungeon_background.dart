import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Enhanced procedural dungeon background with atmosphere effects
class DungeonBackground extends PositionComponent {
  final Random _rng = Random(42); // Seeded for consistent pattern
  double _torchFlicker = 0;


  // Floating dust motes
  final List<_DustMote> _motes = [];
  bool _motesInit = false;

  DungeonBackground() : super(priority: -10);

  @override
  void update(double dt) {
    super.update(dt);
    _torchFlicker += dt * 5;


    if (!_motesInit) {
      _initMotes();
      _motesInit = true;
    }

    for (final mote in _motes) {
      mote.update(dt);
    }
  }

  void _initMotes() {
    final gameSize = findGame()!.size;
    for (int i = 0; i < 20; i++) {
      _motes.add(_DustMote(
        x: -gameSize.x / 2 + _rng.nextDouble() * gameSize.x,
        y: -gameSize.y / 2 + _rng.nextDouble() * gameSize.y,
        maxX: gameSize.x,
        maxY: gameSize.y,
        rng: _rng,
      ));
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final gameSize = findGame()!.size;

    // --- Vignette gradient ---
    final vignetteRect = Rect.fromLTWH(
      -gameSize.x / 2, -gameSize.y / 2, gameSize.x, gameSize.y,
    );

    // --- Floor ---
    final rng2 = Random(42);
    for (double x = 0; x < gameSize.x; x += 16) {
      for (double y = gameSize.y * 0.55; y < gameSize.y; y += 16) {
        final shade = rng2.nextInt(20);
        canvas.drawRect(
          Rect.fromLTWH(x - gameSize.x / 2, y - gameSize.y / 2, 16, 16),
          Paint()..color = Color.fromARGB(255, 25 + shade, 23 + shade, 38 + shade),
        );
        // Floor tile lines with subtle variation
        canvas.drawRect(
          Rect.fromLTWH(x - gameSize.x / 2, y - gameSize.y / 2, 16, 16),
          Paint()
            ..color = const Color(0xFF1a1c2c).withAlpha(80)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5,
        );
        // Occasional floor crack
        if (rng2.nextInt(8) == 0) {
          canvas.drawLine(
            Offset(x - gameSize.x / 2 + 2, y - gameSize.y / 2 + rng2.nextInt(12).toDouble()),
            Offset(x - gameSize.x / 2 + 12, y - gameSize.y / 2 + rng2.nextInt(14).toDouble()),
            Paint()
              ..color = const Color(0xFF0f0e17).withAlpha(60)
              ..strokeWidth = 0.5,
          );
        }
      }
    }

    // --- Back wall ---
    final rng3 = Random(42);
    for (double x = 0; x < gameSize.x; x += 16) {
      for (double y = 0; y < gameSize.y * 0.35; y += 12) {
        final shade = rng3.nextInt(15);
        canvas.drawRect(
          Rect.fromLTWH(x - gameSize.x / 2, y - gameSize.y / 2, 16, 12),
          Paint()..color = Color.fromARGB(255, 18 + shade, 16 + shade, 30 + shade),
        );
        canvas.drawRect(
          Rect.fromLTWH(x - gameSize.x / 2, y - gameSize.y / 2, 16, 12),
          Paint()
            ..color = const Color(0xFF0f0e17).withAlpha(60)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5,
        );
      }
    }

    // --- Wall trim line (decorative molding) ---
    final trimY = gameSize.y * 0.35 - gameSize.y / 2;
    canvas.drawRect(
      Rect.fromLTWH(-gameSize.x / 2, trimY - 1, gameSize.x, 1),
      Paint()..color = const Color(0xFF4e4a5c),
    );
    canvas.drawRect(
      Rect.fromLTWH(-gameSize.x / 2, trimY, gameSize.x, 3),
      Paint()..color = const Color(0xFF3a3f5c),
    );
    canvas.drawRect(
      Rect.fromLTWH(-gameSize.x / 2, trimY + 3, gameSize.x, 1),
      Paint()..color = const Color(0xFF222034),
    );

    // --- Cobwebs in corners ---
    _drawCobweb(canvas, -gameSize.x / 2, -gameSize.y / 2, false);
    _drawCobweb(canvas, gameSize.x / 2, -gameSize.y / 2, true);

    // --- Torches with light cones ---
    _drawTorch(canvas, -gameSize.x / 2 + 20, gameSize.y * 0.25 - gameSize.y / 2);
    _drawTorch(canvas, gameSize.x / 2 - 30, gameSize.y * 0.25 - gameSize.y / 2);
    _drawTorch(canvas, 0, gameSize.y * 0.2 - gameSize.y / 2);

    // --- Chains hanging from ceiling ---
    final rng4 = Random(42);
    for (double x = -gameSize.x / 2 + 60; x < gameSize.x / 2; x += 80) {
      final chainLen = 15 + rng4.nextInt(10).toDouble();
      for (double cy = -gameSize.y / 2; cy < -gameSize.y / 2 + chainLen; cy += 3) {
        canvas.drawRect(
          Rect.fromLTWH(x, cy, 1, 2),
          Paint()..color = const Color(0xFF696a6a),
        );
        // Chain link highlight
        canvas.drawRect(
          Rect.fromLTWH(x + 1, cy, 0.5, 1),
          Paint()..color = const Color(0xFF8b9bb4).withAlpha(60),
        );
      }
    }

    // --- Floating dust motes ---
    for (final mote in _motes) {
      canvas.drawCircle(
        Offset(mote.x, mote.y),
        mote.size,
        Paint()..color = Colors.white.withAlpha(mote.alpha.toInt()),
      );
    }

    // --- Vignette overlay ---
    final vignetteGradient = RadialGradient(
      center: Alignment.center,
      radius: 1.2,
      colors: [
        Colors.transparent,
        Colors.black.withAlpha(40),
        Colors.black.withAlpha(100),
      ],
      stops: const [0.4, 0.7, 1.0],
    );
    canvas.drawRect(
      vignetteRect,
      Paint()..shader = vignetteGradient.createShader(vignetteRect),
    );
  }

  void _drawCobweb(Canvas canvas, double cornerX, double cornerY, bool flipX) {
    final paint = Paint()
      ..color = const Color(0xFFffffff).withAlpha(12)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    final dir = flipX ? -1.0 : 1.0;

    for (int i = 0; i < 4; i++) {
      final len = 10 + i * 6.0;
      canvas.drawLine(
        Offset(cornerX, cornerY),
        Offset(cornerX + dir * len, cornerY + len * 0.7),
        paint,
      );
    }
    // Cross threads
    for (int j = 1; j < 3; j++) {
      final y = cornerY + j * 8.0;
      canvas.drawLine(
        Offset(cornerX + dir * 2, y),
        Offset(cornerX + dir * (15 + j * 5), y + 3),
        paint,
      );
    }
  }

  void _drawTorch(Canvas canvas, double x, double y) {
    // Torch stick
    canvas.drawRect(
      Rect.fromLTWH(x, y, 3, 10),
      Paint()..color = const Color(0xFF663931),
    );
    // Stick highlight
    canvas.drawRect(
      Rect.fromLTWH(x, y, 1, 10),
      Paint()..color = const Color(0xFF8f563b),
    );

    // Torch bracket
    canvas.drawRect(
      Rect.fromLTWH(x - 1, y + 8, 5, 2),
      Paint()..color = const Color(0xFF696a6a),
    );
    canvas.drawRect(
      Rect.fromLTWH(x - 1, y + 8, 5, 1),
      Paint()..color = const Color(0xFF8b9bb4),
    );

    // Fire (flickering)
    final flicker1 = sin(_torchFlicker) * 1.5;
    final flicker2 = cos(_torchFlicker * 1.3) * 1;

    // Light cone on wall
    canvas.drawCircle(
      Offset(x + 1.5, y - 5),
      25,
      Paint()..color = const Color(0xFFdf7126).withAlpha(8),
    );
    canvas.drawCircle(
      Offset(x + 1.5, y - 3),
      16,
      Paint()..color = const Color(0xFFdf7126).withAlpha(12),
    );

    // Outer flame (red/orange)
    canvas.drawCircle(
      Offset(x + 1.5 + flicker2, y - 3 + flicker1),
      5,
      Paint()..color = const Color(0xFFd95763).withAlpha(140),
    );

    // Middle flame (orange)
    canvas.drawCircle(
      Offset(x + 1.5, y - 2 + flicker1 * 0.5),
      3.5,
      Paint()..color = const Color(0xFFdf7126).withAlpha(200),
    );

    // Inner flame (yellow)
    canvas.drawCircle(
      Offset(x + 1.5 + flicker2 * 0.5, y - 1 + flicker1 * 0.3),
      2,
      Paint()..color = const Color(0xFFfbf236),
    );

    // Bright core
    canvas.drawCircle(
      Offset(x + 1.5, y - 0.5),
      1,
      Paint()..color = Colors.white.withAlpha(200),
    );
  }
}

/// Floating dust mote particle
class _DustMote {
  double x, y;
  double vx, vy;
  double size;
  double alpha;
  double phase;
  final double maxX, maxY;

  _DustMote({
    required this.x,
    required this.y,
    required this.maxX,
    required this.maxY,
    required Random rng,
  })  : vx = -2 + rng.nextDouble() * 4,
        vy = -1 + rng.nextDouble() * 2,
        size = 0.5 + rng.nextDouble() * 1,
        alpha = 10 + rng.nextDouble() * 25,
        phase = rng.nextDouble() * pi * 2;

  void update(double dt) {
    x += vx * dt;
    y += vy * dt + sin(phase) * 0.1;
    phase += dt;

    // Wrap around
    if (x < -maxX / 2) x = maxX / 2;
    if (x > maxX / 2) x = -maxX / 2;
    if (y < -maxY / 2) y = maxY / 2;
    if (y > maxY / 2) y = -maxY / 2;
  }
}
