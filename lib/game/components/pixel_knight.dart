import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Animation states for the knight
enum KnightAnim { idle, walking, celebrating, hurt, thinking }

/// A fully animated procedural pixel knight character with speech bubbles
/// Supports both player-controlled movement (WASD/joystick) and scripted walkTo
class PixelKnight extends PositionComponent {
  // Animation state
  KnightAnim animState = KnightAnim.idle;
  double _animTimer = 0;
  double _baseY = 0;

  // Player-controlled movement
  Vector2 inputDirection = Vector2.zero(); // Normalized direction from input
  double moveSpeed = 90; // pixels/sec for player control
  bool playerControlled = false;

  // Scripted walk
  Vector2? _walkTarget;
  final double _walkSpeed = 80;
  bool isWalking = false;
  VoidCallback? onArrived;
  bool facingRight = true;

  // Movement bounds
  double minX = -200;
  double maxX = 200;
  double minY = -20;
  double maxY = 100;

  // Celebrate
  double _celebrateTimer = 0;
  bool _isCelebrating = false;

  // Hurt
  double _hurtTimer = 0;
  bool _isHurt = false;
  double _hurtFlashTimer = 0;

  // Think
  double _thinkTimer = 0;

  // Speech bubble
  String _speechText = '';
  double _speechTimer = 0;

  // Idle bounce
  double _bouncePhase = 0;

  // Breathing
  double _breathPhase = 0;

  // Sword glint
  double _glintPhase = 0;

  PixelKnight({required Vector2 position})
    : super(position: position, size: Vector2(24, 30));

  @override
  void onMount() {
    super.onMount();
    _baseY = position.y;
  }

  /// Scripted walk to a target (auto-moves knight)
  void walkTo(Vector2 target, {VoidCallback? onArrive}) {
    _walkTarget = target.clone();
    _baseY = target.y;
    isWalking = true;
    animState = KnightAnim.walking;
    onArrived = onArrive;
    facingRight = target.x > position.x;
  }

  /// Stop scripted walk
  void stopWalk() {
    _walkTarget = null;
    isWalking = false;
    if (animState == KnightAnim.walking) {
      animState = KnightAnim.idle;
    }
  }

  void celebrate() {
    _isCelebrating = true;
    _celebrateTimer = 1.2;
    animState = KnightAnim.celebrating;
  }

  void hurt() {
    _isHurt = true;
    _hurtTimer = 0.6;
    _hurtFlashTimer = 0;
    animState = KnightAnim.hurt;
  }

  void think() {
    animState = KnightAnim.thinking;
    _thinkTimer = 0;
  }

  void idle() {
    animState = KnightAnim.idle;
  }

  void say(String text, {double duration = 3.0}) {
    _speechText = text;
    _speechTimer = duration;
  }

  @override
  void update(double dt) {
    super.update(dt);

    _animTimer += dt;
    _bouncePhase += dt * 4;
    _breathPhase += dt * 2;
    _glintPhase += dt * 3;

    // Speech timer
    if (_speechTimer > 0) {
      _speechTimer -= dt;
      if (_speechTimer <= 0) {
        _speechText = '';
      }
    }

    // Player-controlled movement (takes priority when input is active)
    if (playerControlled && inputDirection.length > 0.1 && !_isHurt && !_isCelebrating) {
      final move = inputDirection.normalized() * moveSpeed * dt;
      position += move;

      // Clamp within bounds
      position.x = position.x.clamp(minX, maxX);
      position.y = position.y.clamp(minY, maxY);
      _baseY = position.y;

      // Face direction
      if (inputDirection.x.abs() > 0.1) {
        facingRight = inputDirection.x > 0;
      }

      // Set walking anim
      if (animState != KnightAnim.walking) {
        animState = KnightAnim.walking;
      }
      isWalking = true;
    } else if (playerControlled && inputDirection.length <= 0.1) {
      // No input → idle
      if (animState == KnightAnim.walking && !_isCelebrating && !_isHurt) {
        animState = KnightAnim.idle;
        isWalking = false;
      }
    }

    // Scripted walk animation (only when not player-controlled)
    if (!playerControlled && _walkTarget != null && isWalking) {
      final diff = _walkTarget! - position;
      if (diff.length < 2) {
        position = _walkTarget!.clone();
        _walkTarget = null;
        isWalking = false;
        animState = KnightAnim.idle;
        onArrived?.call();
        onArrived = null;
      } else {
        position += diff.normalized() * _walkSpeed * dt;
        facingRight = diff.x > 0;
      }
    }

    // Celebrate animation
    if (_isCelebrating) {
      _celebrateTimer -= dt;
      if (_celebrateTimer <= 0) {
        _isCelebrating = false;
        animState = KnightAnim.idle;
      }
    }

    // Hurt animation
    if (_isHurt) {
      _hurtTimer -= dt;
      _hurtFlashTimer += dt;
      if (_hurtTimer <= 0) {
        _isHurt = false;
        animState = KnightAnim.idle;
      }
    }

    // Think animation
    if (animState == KnightAnim.thinking) {
      _thinkTimer += dt;
    }

    // Idle bounce
    if (animState == KnightAnim.idle && !isWalking) {
      position.y = _baseY + sin(_bouncePhase) * 1;
    }
  }

  /// Get the center position of the knight (for proximity checks)
  @override
  Vector2 get center => position + Vector2(width / 2, height / 2);

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    canvas.save();

    // Flip if facing left
    if (!facingRight) {
      canvas.translate(width, 0);
      canvas.scale(-1, 1);
    }

    // Hurt flash effect
    bool showFlash = false;
    if (_isHurt) {
      showFlash = ((_hurtFlashTimer * 12).toInt() % 2) == 0;
    }

    // Celebrate: slight jump
    double jumpOffset = 0;
    if (_isCelebrating) {
      jumpOffset = -sin(_celebrateTimer * 8) * 4;
    }

    canvas.translate(0, jumpOffset);

    // Breathing scale
    final breathScale = 1.0 + sin(_breathPhase) * 0.01;
    canvas.scale(breathScale.toDouble());

    // --- Render the knight ---
    _renderBody(canvas, showFlash);
    _renderSword(canvas);
    _renderShield(canvas);

    canvas.restore();

    // Speech bubble (always right-side up, not flipped)
    if (_speechText.isNotEmpty) {
      _renderSpeechBubble(canvas);
    }
  }

  void _renderBody(Canvas canvas, bool flash) {
    final skinColor = flash ? const Color(0xFFd95763) : const Color(0xFFd9a066);
    final armorColor = flash ? const Color(0xFFac3232) : const Color(0xFF3a3f5c);
    final armorHighlight = flash ? const Color(0xFFd95763) : const Color(0xFF5b6ee1);
    final helmetColor = flash ? const Color(0xFFd95763) : const Color(0xFF9badb7);
    const helmetVisor = Color(0xFF3f3f74);
    const bootColor = Color(0xFF663931);
    final legColor = flash ? const Color(0xFFac3232) : const Color(0xFF45283c);

    // Shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(width / 2, height + 1), width: 16, height: 4),
      Paint()..color = Colors.black.withAlpha(80),
    );

    // Helmet
    canvas.drawRect(
      const Rect.fromLTWH(5, 0, 14, 5),
      Paint()..color = helmetColor,
    );
    // Helmet crest
    canvas.drawRect(
      const Rect.fromLTWH(10, -2, 4, 3),
      Paint()..color = const Color(0xFFd95763),
    );
    // Helmet visor
    canvas.drawRect(
      const Rect.fromLTWH(8, 3, 8, 3),
      Paint()..color = helmetVisor,
    );

    // Head / face
    canvas.drawRect(
      const Rect.fromLTWH(7, 3, 10, 8),
      Paint()..color = skinColor,
    );

    // Eyes
    if (animState == KnightAnim.hurt) {
      _drawX(canvas, 9, 5, Colors.white);
      _drawX(canvas, 13, 5, Colors.white);
    } else if (animState == KnightAnim.celebrating) {
      canvas.drawRect(
        const Rect.fromLTWH(9, 5, 2, 1),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        const Rect.fromLTWH(13, 5, 2, 1),
        Paint()..color = Colors.white,
      );
    } else if (animState == KnightAnim.thinking) {
      canvas.drawRect(
        const Rect.fromLTWH(9, 4, 2, 2),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        const Rect.fromLTWH(10, 4, 1, 1),
        Paint()..color = const Color(0xFF1a1c2c),
      );
      canvas.drawRect(
        const Rect.fromLTWH(13, 4, 2, 2),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        const Rect.fromLTWH(14, 4, 1, 1),
        Paint()..color = const Color(0xFF1a1c2c),
      );
      final qPhase = sin(_thinkTimer * 3);
      final tp = TextPainter(
        text: const TextSpan(
          text: '?',
          style: TextStyle(
            color: Color(0xFFfbf236),
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(14 + qPhase * 2, -8));
    } else {
      canvas.drawRect(
        const Rect.fromLTWH(9, 5, 2, 2),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        const Rect.fromLTWH(10, 6, 1, 1),
        Paint()..color = const Color(0xFF1a1c2c),
      );
      canvas.drawRect(
        const Rect.fromLTWH(13, 5, 2, 2),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        const Rect.fromLTWH(14, 6, 1, 1),
        Paint()..color = const Color(0xFF1a1c2c),
      );
    }

    // Body armor
    canvas.drawRect(
      const Rect.fromLTWH(5, 11, 14, 10),
      Paint()..color = armorColor,
    );

    // Chest plate
    canvas.drawRect(
      const Rect.fromLTWH(7, 12, 10, 5),
      Paint()..color = armorHighlight,
    );
    // Belt
    canvas.drawRect(
      const Rect.fromLTWH(5, 19, 14, 2),
      Paint()..color = const Color(0xFF663931),
    );
    canvas.drawRect(
      const Rect.fromLTWH(10, 19, 4, 2),
      Paint()..color = const Color(0xFFfbf236),
    );

    // Legs with walk animation
    double leftLegOffset = 0;
    double rightLegOffset = 0;
    if (isWalking) {
      leftLegOffset = sin(_animTimer * 10) * 2;
      rightLegOffset = -sin(_animTimer * 10) * 2;
    }

    canvas.drawRect(
      Rect.fromLTWH(6, 21 + leftLegOffset, 5, 6),
      Paint()..color = legColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(13, 21 + rightLegOffset, 5, 6),
      Paint()..color = legColor,
    );

    canvas.drawRect(
      Rect.fromLTWH(5, 25 + leftLegOffset, 6, 3),
      Paint()..color = bootColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(13, 25 + rightLegOffset, 6, 3),
      Paint()..color = bootColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(5, 25 + leftLegOffset, 6, 1),
      Paint()..color = const Color(0xFF8f563b),
    );
    canvas.drawRect(
      Rect.fromLTWH(13, 25 + rightLegOffset, 6, 1),
      Paint()..color = const Color(0xFF8f563b),
    );
  }

  void _renderSword(Canvas canvas) {
    double swordAngle = 0;
    double swordY = 0;

    if (_isCelebrating) {
      swordAngle = -0.5;
      swordY = -6;
    }

    canvas.save();
    canvas.translate(20, 6 + swordY);
    canvas.rotate(swordAngle);

    canvas.drawRect(
      const Rect.fromLTWH(0, 6, 4, 3),
      Paint()..color = const Color(0xFFfbf236),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-1, 5, 6, 2),
      Paint()..color = const Color(0xFF8f563b),
    );
    canvas.drawRect(
      const Rect.fromLTWH(1, -6, 2, 12),
      Paint()..color = const Color(0xFFcbdbfc),
    );
    canvas.drawRect(
      const Rect.fromLTWH(1, -6, 1, 12),
      Paint()..color = const Color(0xFFffffff).withAlpha(120),
    );
    canvas.drawRect(
      const Rect.fromLTWH(1, -8, 2, 2),
      Paint()..color = const Color(0xFFcbdbfc),
    );

    final glint = ((sin(_glintPhase) + 1) / 2 * 200).toInt();
    canvas.drawRect(
      const Rect.fromLTWH(1, -4, 2, 2),
      Paint()..color = Colors.white.withAlpha(glint),
    );

    canvas.restore();
  }

  void _renderShield(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 11, 6, 8),
      Paint()..color = const Color(0xFF5b6ee1),
    );
    canvas.drawRect(
      const Rect.fromLTWH(1, 12, 4, 6),
      Paint()..color = const Color(0xFF3a3f5c),
    );
    canvas.drawRect(
      const Rect.fromLTWH(2, 13, 2, 4),
      Paint()..color = const Color(0xFFfbf236),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 11, 6, 1),
      Paint()..color = const Color(0xFF8b9bb4),
    );
  }

  void _drawX(Canvas canvas, double x, double y, Color color) {
    final paint = Paint()..color = color;
    canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), paint);
    canvas.drawRect(Rect.fromLTWH(x + 1, y + 1, 1, 1), paint);
    canvas.drawRect(Rect.fromLTWH(x + 1, y, 1, 1), paint);
    canvas.drawRect(Rect.fromLTWH(x, y + 1, 1, 1), paint);
  }

  void _renderSpeechBubble(Canvas canvas) {
    final tp = TextPainter(
      text: TextSpan(
        text: _speechText,
        style: const TextStyle(
          color: Color(0xFF1a1c2c),
          fontSize: 6,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 2,
    );
    tp.layout(maxWidth: 80);

    final bubbleWidth = tp.width + 8;
    final bubbleHeight = tp.height + 6;
    final bubbleX = width / 2 - bubbleWidth / 2;
    final bubbleY = -bubbleHeight - 8;

    final bubbleRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(bubbleX, bubbleY, bubbleWidth, bubbleHeight),
      const Radius.circular(3),
    );
    canvas.drawRRect(bubbleRect, Paint()..color = Colors.white);
    canvas.drawRRect(
      bubbleRect,
      Paint()
        ..color = const Color(0xFF3a3f5c)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final path = Path()
      ..moveTo(bubbleX + bubbleWidth / 2 - 3, bubbleY + bubbleHeight)
      ..lineTo(bubbleX + bubbleWidth / 2, bubbleY + bubbleHeight + 4)
      ..lineTo(bubbleX + bubbleWidth / 2 + 3, bubbleY + bubbleHeight);
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF3a3f5c)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    tp.paint(canvas, Offset(bubbleX + 4, bubbleY + 3));
  }
}
