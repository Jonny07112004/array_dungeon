import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'array_cell.dart'; // Reuse CellState

/// Visual component for a node in a linked list
class LinkedNodeComponent extends PositionComponent with TapCallbacks {
  final String id;
  int value;
  final Function(String)? onTap;
  final bool isHead;

  CellState state;
  bool showValue;
  String? label;

  // Animation
  double _glowPhase = 0;
  double _shakeOffset = 0;
  bool _shaking = false;
  double _shakeTimer = 0;
  double _scale = 1.0;
  double _targetScale = 1.0;

  LinkedNodeComponent({
    required this.id,
    required this.value,
    this.onTap,
    this.isHead = false,
    this.state = CellState.normal,
    this.showValue = true,
    this.label,
    required super.position,
    Vector2? size,
  }) : super(size: size ?? Vector2(44, 44), anchor: Anchor.center);

  Color get _nodeColor {
    switch (state) {
      case CellState.normal:
        return isHead ? const Color(0xFF3a3f5c) : const Color(0xFF2a2d45);
      case CellState.highlighted:
      case CellState.shifting:
        return const Color(0xFF4a5bc7);
      case CellState.selected:
        return const Color(0xFFe8a926);
      case CellState.correct:
        return const Color(0xFF4d9e2a);
      case CellState.wrong:
        return const Color(0xFFb22828);
      case CellState.eliminated:
      case CellState.faceDown:
        return const Color(0xFF191726);
      case CellState.inserting:
        return const Color(0xFF2a7a56);
    }
  }

  Color get _borderColor {
    switch (state) {
      case CellState.highlighted:
      case CellState.selected:
        return const Color(0xFFfbf236);
      case CellState.correct:
        return const Color(0xFF99e550);
      case CellState.wrong:
        return const Color(0xFFd95763);
      default:
        return isHead ? const Color(0xFF5b6ee1) : const Color(0xFF4e4a5c);
    }
  }

  void shake() {
    _shaking = true;
    _shakeTimer = 0.4;
  }

  void tapBounce() {
    _scale = 0.85;
    _targetScale = 1.0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _glowPhase += dt * 3;
    if (_glowPhase > 2 * pi) _glowPhase -= 2 * pi;

    if (_shaking) {
      _shakeTimer -= dt;
      _shakeOffset = sin(_shakeTimer * 40) * 3;
      if (_shakeTimer <= 0) {
        _shaking = false;
        _shakeOffset = 0;
      }
    }

    if ((_scale - _targetScale).abs() > 0.01) {
      _scale += (_targetScale - _scale) * min(1.0, dt * 12);
    } else {
      _scale = _targetScale;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.save();
    canvas.translate(_shakeOffset + width / 2, height / 2);
    canvas.scale(_scale);
    canvas.translate(-width / 2, -height / 2);

    final center = Offset(width / 2, height / 2);
    final radius = width / 2;

    if (isHead) {
      _renderObelisk(canvas, width, height);
    } else {
      _renderOrb(canvas, center, radius);
    }

    // Value Text
    if (showValue) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: '$value',
          style: TextStyle(
            color: Colors.white,
            fontSize: isHead ? 12 : 14,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            shadows: [Shadow(color: Colors.black.withAlpha(200), offset: const Offset(1, 1))],
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(width / 2 - textPainter.width / 2, height / 2 - (isHead ? 4 : textPainter.height / 2)),
      );
    }

    // Label above
    if (label != null) {
      final labelPainter = TextPainter(
        text: TextSpan(
          text: label!,
          style: const TextStyle(
            color: Color(0xFFfbf236),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      labelPainter.layout();
      labelPainter.paint(
        canvas,
        Offset(width / 2 - labelPainter.width / 2, isHead ? -24 : -16),
      );
    }

    canvas.restore();
  }

  void _renderOrb(Canvas canvas, Offset center, double radius) {
    // Draw shadow
    canvas.drawCircle(
      center.translate(0, 4),
      radius,
      Paint()..color = Colors.black.withAlpha(100),
    );

    // Draw glowing orb
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = _nodeColor
        ..style = PaintingStyle.fill,
    );

    // Border
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = _borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (state == CellState.highlighted || state == CellState.selected) ? 2 : 1.5,
    );

    // Glow effect
    if (state == CellState.highlighted || state == CellState.selected) {
      final glowAlpha = ((sin(_glowPhase) + 1) / 2 * 60).toInt();
      canvas.drawCircle(
        center,
        radius + 4,
        Paint()
          ..color = _borderColor.withAlpha(glowAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _renderObelisk(Canvas canvas, double w, double h) {
    final paint = Paint()..color = _nodeColor;
    final borderPaint = Paint()
      ..color = _borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    path.moveTo(w * 0.2, h * 0.95);
    path.lineTo(w * 0.8, h * 0.95);
    path.lineTo(w * 0.7, h * 0.2);
    path.lineTo(w * 0.5, h * 0.05);
    path.lineTo(w * 0.3, h * 0.2);
    path.close();

    canvas.drawPath(path, Paint()..color = Colors.black.withAlpha(100));
    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);

    // Ornament
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.4), width: w * 0.3, height: 2),
      borderPaint,
    );
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (state != CellState.eliminated && onTap != null) {
      tapBounce();
      onTap!(id);
    }
    super.onTapDown(event);
  }
}

/// Component for the line (pointer) between nodes
class NodePointerComponent extends Component {
  final PositionComponent startNode;
  final PositionComponent endNode;
  bool isBroken;
  bool isBidirectional;
  bool isProvisional;
  double _phase = 0;
  double _glowIntensity = 0;

  NodePointerComponent({
    required this.startNode,
    required this.endNode,
    this.isBroken = false,
    this.isBidirectional = false,
    this.isProvisional = false,
  });

  @override
  void update(double dt) {
    super.update(dt);
    _phase -= dt * 25;
    _glowIntensity = (sin(_phase * 0.2) + 1) / 2;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final start = startNode.position;
    final end = endNode.position;
    
    final baseColor = isBroken
        ? const Color(0xFFd95763)
        : isProvisional
            ? const Color(0xFFfbf236)
            : const Color(0xFF5b6ee1);

    final paint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isProvisional ? 1.5 : 2.5;

    final dir = (end - start).normalized();
    // Use slightly larger offset for obelisk if needed, but 20 is fine for most
    final p1 = start + dir * 22;
    final p2 = end - dir * 22;

    if (isBroken) {
      final mid = (p1 + p2) / 2;
      final perp = Vector2(-dir.y, dir.x) * 8;
      canvas.drawLine(p1.toOffset(), (mid + perp).toOffset(), paint);
      canvas.drawLine((mid - perp).toOffset(), p2.toOffset(), paint);
    } else {
      // Glow underlay
      final glowPaint = Paint()
        ..color = baseColor.withAlpha((20 + _glowIntensity * 40).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawLine(p1.toOffset(), p2.toOffset(), glowPaint);

      // Dashed line
      _drawDashedLine(canvas, p1.toOffset(), p2.toOffset(), paint);
      
      // Arrow
      _drawArrowHead(canvas, p2, dir, baseColor);

      if (isBidirectional) {
        _drawArrowHead(canvas, p1, -dir, baseColor);
      }
    }
  }

  void _drawArrowHead(Canvas canvas, Vector2 tip, Vector2 direction, Color color) {
    final paint = Paint()..color = color;
    final path = Path();
    path.moveTo(tip.x, tip.y);
    final p1 = tip - direction * 10 + Vector2(-direction.y, direction.x) * 5;
    final p2 = tip - direction * 10 - Vector2(-direction.y, direction.x) * 5;
    path.lineTo(p1.x, p1.y);
    path.lineTo(p2.x, p2.y);
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 10.0;
    const dashSpace = 5.0;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final length = sqrt(dx * dx + dy * dy);
    
    final ndx = dx / length;
    final ndy = dy / length;

    double currentDist = -(_phase % (dashWidth + dashSpace));
    while (currentDist < length) {
      final sDist = max(0.0, currentDist);
      final eDist = min(length, currentDist + dashWidth);
      
      if (sDist < eDist) {
        canvas.drawLine(
          Offset(start.dx + ndx * sDist, start.dy + ndy * sDist),
          Offset(start.dx + ndx * eDist, start.dy + ndy * eDist),
          paint,
        );
      }
      currentDist += dashWidth + dashSpace;
    }
  }
}
