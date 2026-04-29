import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

/// The visual state of an array cell
enum CellState {
  normal,
  highlighted, // Currently being pointed at / active
  selected, // User selected this cell
  correct, // Correct answer
  wrong, // Wrong answer
  eliminated, // Greyed out / inactive
  inserting, // Being inserted (glow)
  shifting, // Shifting left or right
  faceDown, // Hidden value (for search)
}

class ArrayCell extends PositionComponent with TapCallbacks {
  final int index;
  int value;
  final Function(int)? onTap;

  CellState state;
  bool showIndex;
  bool showValue;
  String? label; // Optional label above cell ('L', 'M', 'R', etc.)
  Color? overrideColor;

  // Animation
  double _glowPhase = 0;
  double _shakeOffset = 0;
  bool _shaking = false;
  double _shakeTimer = 0;

  // Scale animation (tap bounce)
  double _scale = 1.0;
  double _targetScale = 1.0;

  // Insertion grow animation
  double _growScale = 1.0;
  bool _growing = false;
  double _growTimer = 0;

  // Destruction animation
  bool _destroying = false;
  double _destroyTimer = 0;
  double _destroyAlpha = 1.0;

  // Shift animation
  Vector2? _targetPosition;
  final double _moveSpeed = 150; // pixels per second

  // Gem sparkle
  double _sparklePhase = 0;

  ArrayCell({
    required this.index,
    required this.value,
    this.onTap,
    this.state = CellState.normal,
    this.showIndex = true,
    this.showValue = true,
    this.label,
    this.overrideColor,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  Color get _cellColor {
    if (overrideColor != null) return overrideColor!;
    switch (state) {
      case CellState.normal:
        return const Color(0xFF2a2d45); // Deeper dungeon stone
      case CellState.highlighted:
        return const Color(0xFF4a5bc7); // Rich blue
      case CellState.selected:
        return const Color(0xFFe8a926); // Rich gold
      case CellState.correct:
        return const Color(0xFF4d9e2a); // Richer green
      case CellState.wrong:
        return const Color(0xFFb22828); // Deep red
      case CellState.eliminated:
        return const Color(0xFF191726); // Very dark
      case CellState.inserting:
        return const Color(0xFF2a7a56); // Deep teal
      case CellState.shifting:
        return const Color(0xFF4a5bc7); // Blue
      case CellState.faceDown:
        return const Color(0xFF3d3848); // Mystery dark
    }
  }

  Color get _borderColor {
    switch (state) {
      case CellState.highlighted:
      case CellState.selected:
        return const Color(0xFFfbf236); // Bright yellow border
      case CellState.correct:
        return const Color(0xFF99e550); // Light green
      case CellState.wrong:
        return const Color(0xFFd95763); // Light red
      case CellState.inserting:
        return const Color(0xFF6abe30); // Green
      default:
        return const Color(0xFF4e4a5c); // Subtle purple-grey border
    }
  }

  Color get _topEdge {
    switch (state) {
      case CellState.correct:
        return const Color(0xFF99e550);
      case CellState.wrong:
        return const Color(0xFFd95763);
      case CellState.highlighted:
      case CellState.selected:
        return const Color(0xFFfbf236);
      default:
        return Colors.white.withAlpha(20);
    }
  }

  void shake() {
    _shaking = true;
    _shakeTimer = 0.4;
  }

  void animateMoveTo(Vector2 target) {
    _targetPosition = target.clone();
  }

  void growIn() {
    _growing = true;
    _growScale = 0;
    _growTimer = 0;
  }

  void destroyOut() {
    _destroying = true;
    _destroyTimer = 0;
    _destroyAlpha = 1.0;
  }

  void tapBounce() {
    _scale = 0.85;
    _targetScale = 1.0;
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Glow animation
    _glowPhase += dt * 3;
    if (_glowPhase > 2 * pi) _glowPhase -= 2 * pi;



    // Sparkle
    _sparklePhase += dt * 5;

    // Shake animation
    if (_shaking) {
      _shakeTimer -= dt;
      _shakeOffset = sin(_shakeTimer * 40) * 3;
      if (_shakeTimer <= 0) {
        _shaking = false;
        _shakeOffset = 0;
      }
    }

    // Scale spring animation
    if ((_scale - _targetScale).abs() > 0.01) {
      _scale += (_targetScale - _scale) * min(1.0, dt * 12);
    } else {
      _scale = _targetScale;
    }

    // Grow animation
    if (_growing) {
      _growTimer += dt;
      _growScale = min(1.0, _growTimer * 3);
      if (_growScale >= 1.0) {
        _growing = false;
        _growScale = 1.0;
      }
    }

    // Destroy animation
    if (_destroying) {
      _destroyTimer += dt;
      _destroyAlpha = max(0, 1.0 - _destroyTimer * 2.5);
      if (_destroyAlpha <= 0) {
        _destroying = false;
        removeFromParent();
      }
    }

    // Move animation
    if (_targetPosition != null) {
      final diff = _targetPosition! - position;
      if (diff.length < 1) {
        position = _targetPosition!.clone();
        _targetPosition = null;
      } else {
        position += diff.normalized() * _moveSpeed * dt;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final effectiveScale = _scale * _growScale;
    final alpha = (_destroyAlpha * 255).toInt().clamp(0, 255);

    canvas.save();
    // Apply scale from center
    canvas.translate(
      _shakeOffset + width / 2,
      height / 2,
    );
    canvas.scale(effectiveScale);
    canvas.translate(-width / 2, -height / 2);

    final cellRect = Rect.fromLTWH(0, 0, width, height);

    // Draw shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(cellRect.translate(1, 3), const Radius.circular(2)),
      Paint()..color = Colors.black.withAlpha((80 * _destroyAlpha).toInt()),
    );

    // Draw cell body with rounded corners
    final bodyRRect = RRect.fromRectAndRadius(cellRect, const Radius.circular(2));
    canvas.drawRRect(
      bodyRRect,
      Paint()..color = _cellColor.withAlpha(alpha),
    );

    // Top edge highlight (3D effect)
    canvas.drawRect(
      Rect.fromLTWH(1, 0, width - 2, 1.5),
      Paint()..color = _topEdge.withAlpha((alpha * 0.4).toInt()),
    );

    // Inner stone texture (pixel dots)
    final dotPaint = Paint()..color = Colors.white.withAlpha((10 * _destroyAlpha).toInt());
    for (int dx = 3; dx < width.toInt() - 3; dx += 5) {
      for (int dy = 4; dy < height.toInt() - 3; dy += 6) {
        canvas.drawRect(
          Rect.fromLTWH(dx.toDouble(), dy.toDouble(), 1, 1),
          dotPaint,
        );
      }
    }

    // Draw border
    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..color = _borderColor.withAlpha(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (state == CellState.highlighted || state == CellState.selected) ? 2 : 1,
    );

    // Glow for highlighted/inserting
    if (state == CellState.highlighted || state == CellState.inserting || state == CellState.selected) {
      final glowAlpha = ((sin(_glowPhase) + 1) / 2 * 80).toInt();
      canvas.drawRRect(
        RRect.fromRectAndRadius(cellRect.inflate(2), const Radius.circular(3)),
        Paint()
          ..color = _borderColor.withAlpha(glowAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // Draw value text
    if (showValue && state != CellState.faceDown) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: '$value',
          style: TextStyle(
            color: state == CellState.eliminated
                ? Colors.white24
                : Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            shadows: state != CellState.eliminated
                ? [Shadow(color: Colors.black.withAlpha(150), offset: const Offset(0.5, 0.5), blurRadius: 0)]
                : null,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          width / 2 - textPainter.width / 2,
          height / 2 - textPainter.height / 2,
        ),
      );
    } else if (state == CellState.faceDown) {
      // Animated question mark
      final qPhase = sin(_sparklePhase) * 0.5;
      final textPainter = TextPainter(
        text: TextSpan(
          text: '?',
          style: TextStyle(
            color: Color.lerp(
              const Color(0xFF696a6a),
              const Color(0xFF9badb7),
              (sin(_sparklePhase) + 1) / 2,
            ),
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          width / 2 - textPainter.width / 2,
          height / 2 - textPainter.height / 2 + qPhase,
        ),
      );
    }

    // Draw index below
    if (showIndex) {
      final indexPainter = TextPainter(
        text: TextSpan(
          text: '[$index]',
          style: TextStyle(
            color: const Color(0xFF8b9bb4).withAlpha(alpha),
            fontSize: 6,
            fontWeight: FontWeight.normal,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      indexPainter.layout();
      indexPainter.paint(
        canvas,
        Offset(width / 2 - indexPainter.width / 2, height + 3),
      );
    }

    // Draw label above
    if (label != null) {
      final labelBg = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(width / 2, -9), width: 18, height: 10),
        const Radius.circular(2),
      );
      canvas.drawRRect(labelBg, Paint()..color = const Color(0xFF1a1c2c));
      canvas.drawRRect(
        labelBg,
        Paint()
          ..color = const Color(0xFFfbf236)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5,
      );

      final labelPainter = TextPainter(
        text: TextSpan(
          text: label!,
          style: const TextStyle(
            color: Color(0xFFfbf236),
            fontSize: 7,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      labelPainter.layout();
      labelPainter.paint(
        canvas,
        Offset(width / 2 - labelPainter.width / 2, -13),
      );
    }

    // Sparkle on correct cells
    if (state == CellState.correct) {
      final sparkleAlpha = ((sin(_sparklePhase) + 1) / 2 * 180).toInt();
      canvas.drawRect(
        Rect.fromLTWH(width - 4, 2, 2, 2),
        Paint()..color = Colors.white.withAlpha(sparkleAlpha),
      );
      canvas.drawRect(
        Rect.fromLTWH(2, height - 5, 1, 1),
        Paint()..color = Colors.white.withAlpha((sparkleAlpha * 0.5).toInt()),
      );
    }

    canvas.restore();
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (state != CellState.eliminated && onTap != null) {
      tapBounce();
      onTap!(index);
    }
    super.onTapDown(event);
  }
}
