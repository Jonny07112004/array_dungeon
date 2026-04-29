import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/array_game_state.dart';
import '../utils/responsive_utils.dart';
import '../game/array_dungeon_game.dart';

class ArrayOverlay extends StatelessWidget {
  final ArrayDungeonGame game;
  const ArrayOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Consumer<ArrayGameState>(
      builder: (context, gameState, child) {
        return SafeArea(
          child: Stack(
            children: [
              if (gameState.phase == LevelPhase.teaching)
                _TeachingPanel(gameState: gameState),
              if (gameState.phase == LevelPhase.playing)
                _PlayHUD(gameState: gameState, game: game),
              if (gameState.phase == LevelPhase.success)
                _SuccessOverlay(gameState: gameState),
              if (gameState.phase == LevelPhase.failed)
                _FailureOverlay(gameState: gameState),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// TEACHING PANEL
// ============================================================
class _TeachingPanel extends StatefulWidget {
  final ArrayGameState gameState;
  const _TeachingPanel({required this.gameState});

  @override
  State<_TeachingPanel> createState() => _TeachingPanelState();
}

class _TeachingPanelState extends State<_TeachingPanel>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _slideUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveUtils.fontScale(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeIn.value,
          child: Transform.translate(
            offset: Offset(0, _slideUp.value),
            child: Center(
              child: Container(
                margin: EdgeInsets.all(20 * scale),
                constraints: BoxConstraints(maxWidth: 420 * scale),
                padding: EdgeInsets.all(20 * scale),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1c1e30), Color(0xFF151628)],
                  ),
                  border: Border.all(
                    color: const Color(0xFFfbf236).withAlpha(120),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFfbf236).withAlpha(15),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: Colors.black.withAlpha(80),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Level badge
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12 * scale,
                        vertical: 4 * scale,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5b6ee1).withAlpha(40),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF5b6ee1).withAlpha(80),
                        ),
                      ),
                      child: Text(
                        'LEVEL ${widget.gameState.currentLevel + 1}',
                        style: GoogleFonts.pressStart2p(
                          color: const Color(0xFF8b9de8),
                          fontSize: 8 * scale,
                        ),
                      ),
                    ),
                    SizedBox(height: 10 * scale),
                    // Title
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ArrayGameState.levelInfo[widget.gameState.currentLevel]['icon']!,
                          style: TextStyle(fontSize: 20 * scale),
                        ),
                        SizedBox(width: 8 * scale),
                        Flexible(
                          child: Text(
                            widget.gameState.conceptTitle,
                            style: GoogleFonts.pressStart2p(
                              color: const Color(0xFFfbf236),
                              fontSize: 11 * scale,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14 * scale),
                    // Concept box
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12 * scale),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0a0914),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF2a2d45),
                        ),
                      ),
                      child: Text(
                        widget.gameState.conceptDescription,
                        style: GoogleFonts.pressStart2p(
                          color: const Color(0xFF9badb7),
                          fontSize: 6.5 * scale,
                          height: 1.9,
                        ),
                      ),
                    ),
                    SizedBox(height: 16 * scale),
                    // Hearts display
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'LIVES: ',
                          style: GoogleFonts.pressStart2p(
                            color: const Color(0xFF696a6a),
                            fontSize: 6 * scale,
                          ),
                        ),
                        ...List.generate(ArrayGameState.maxHealth, (i) {
                          return Padding(
                            padding: EdgeInsets.only(right: 2 * scale),
                            child: Icon(
                              Icons.favorite_rounded,
                              color: const Color(0xFFd95763),
                              size: 14 * scale,
                            ),
                          );
                        }),
                      ],
                    ),
                    SizedBox(height: 16 * scale),
                    // Start button
                    _PixelButton(
                      text: 'START LEVEL',
                      color: const Color(0xFF6abe30),
                      scale: scale,
                      onTap: () => widget.gameState.startPlaying(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// PLAY HUD
// ============================================================
class _PlayHUD extends StatelessWidget {
  final ArrayGameState gameState;
  final ArrayDungeonGame game;
  const _PlayHUD({required this.gameState, required this.game});

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveUtils.fontScale(context);

    return Stack(
      children: [
        // Top: Pedagogy text + Hearts
        Align(
          alignment: Alignment.topCenter,
          child: Container(
            margin: EdgeInsets.all(8 * scale),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top row: Hearts + Score + Combo
                Row(
                  children: [
                    // Hearts
                    _HeartsDisplay(health: gameState.health, scale: scale),
                    const Spacer(),
                    // Combo
                    if (gameState.combo >= 3)
                      _ComboBadge(combo: gameState.combo, scale: scale),
                    SizedBox(width: 8 * scale),
                    // Score
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8 * scale,
                        vertical: 4 * scale,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(180),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: const Color(0xFFfbf236).withAlpha(60),
                        ),
                      ),
                      child: Text(
                        '⭐ ${gameState.score}',
                        style: GoogleFonts.pressStart2p(
                          color: const Color(0xFFfbf236),
                          fontSize: 7 * scale,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6 * scale),
                // Pedagogy text
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 10 * scale,
                    vertical: 6 * scale,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(200),
                    border: Border.all(
                      color: const Color(0xFF5b6ee1).withAlpha(100),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    gameState.pedagogyText,
                    style: GoogleFonts.pressStart2p(
                      color: Colors.white,
                      fontSize: 7 * scale,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom: Stats bar
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: EdgeInsets.all(8 * scale),
            padding: EdgeInsets.symmetric(
              horizontal: 10 * scale,
              vertical: 5 * scale,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(200),
              border: Border.all(
                color: const Color(0xFF2a2d45),
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Moves: ${gameState.moves}',
                  style: GoogleFonts.pressStart2p(
                    color: const Color(0xFF8b9bb4),
                    fontSize: 6 * scale,
                  ),
                ),
                if (gameState.comparisons > 0)
                  Text(
                    'Checks: ${gameState.comparisons}',
                    style: GoogleFonts.pressStart2p(
                      color: const Color(0xFFdf7126),
                      fontSize: 6 * scale,
                    ),
                  ),
                if (gameState.swaps > 0)
                  Text(
                    'Swaps: ${gameState.swaps}',
                    style: GoogleFonts.pressStart2p(
                      color: const Color(0xFF6abe30),
                      fontSize: 6 * scale,
                    ),
                  ),
                _PixelButton(
                  text: 'QUIT',
                  color: const Color(0xFFac3232),
                  scale: scale,
                  small: true,
                  onTap: () {
                    Navigator.of(context).pushReplacementNamed('/');
                  },
                ),
              ],
            ),
          ),
        ),

        // --- Virtual Joystick (mobile/touch only) ---
        if (_isTouchDevice(context))
          Positioned(
            left: 16,
            bottom: 50,
            child: _VirtualJoystick(
              size: 110,
              onDirectionChanged: (dx, dy) {
                game.setJoystickInput(dx, dy);
              },
            ),
          ),

        // --- Action Button (mobile/touch only) ---
        if (_isTouchDevice(context))
          Positioned(
            right: 20,
            bottom: 60,
            child: _ActionButton(
              onTap: () => game.triggerInteract(),
              scale: scale,
            ),
          ),

        // --- Desktop hint ---
        if (!_isTouchDevice(context))
          Positioned(
            right: 8,
            bottom: 40,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 4 * scale),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(180),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFF3a3f5c)),
              ),
              child: Text(
                'WASD: Move  SPACE: Interact',
                style: GoogleFonts.pressStart2p(
                  color: const Color(0xFF696a6a),
                  fontSize: 5 * scale,
                ),
              ),
            ),
          ),
      ],
    );
  }

  bool _isTouchDevice(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    return shortestSide < 700 || defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;
  }
}

// ============================================================
// SUCCESS OVERLAY
// ============================================================
class _SuccessOverlay extends StatefulWidget {
  final ArrayGameState gameState;
  const _SuccessOverlay({required this.gameState});

  @override
  State<_SuccessOverlay> createState() => _SuccessOverlayState();
}

class _SuccessOverlayState extends State<_SuccessOverlay>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _starController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _starController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stars = widget.gameState.starsPerLevel[widget.gameState.currentLevel];
    final scale = ResponsiveUtils.fontScale(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeIn.value,
          child: Container(
            color: Colors.black.withAlpha(150),
            child: Center(
              child: Container(
                margin: EdgeInsets.all(24 * scale),
                constraints: BoxConstraints(maxWidth: 380 * scale),
                padding: EdgeInsets.all(24 * scale),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1c1e30), Color(0xFF151628)],
                  ),
                  border: Border.all(
                    color: const Color(0xFF6abe30).withAlpha(150),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6abe30).withAlpha(20),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Knight celebrate mini
                    SizedBox(
                      height: 40 * scale,
                      child: Text('🎉⚔️🎉', style: TextStyle(fontSize: 20 * scale)),
                    ),
                    Text(
                      'LEVEL COMPLETE!',
                      style: GoogleFonts.pressStart2p(
                        color: const Color(0xFF6abe30),
                        fontSize: 12 * scale,
                      ),
                    ),
                    SizedBox(height: 14 * scale),
                    // Animated stars
                    AnimatedBuilder(
                      animation: _starController,
                      builder: (context, child) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(3, (i) {
                            final delay = i * 0.25;
                            final progress = ((_starController.value - delay) / 0.3)
                                .clamp(0.0, 1.0);
                            final starScale = i < stars
                                ? Curves.elasticOut.transform(progress)
                                : 1.0;

                            return Transform.scale(
                              scale: starScale,
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4 * scale),
                                child: Icon(
                                  i < stars
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: i < stars
                                      ? const Color(0xFFfbf236)
                                      : const Color(0xFF3a3f5c),
                                  size: 36 * scale,
                                ),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                    SizedBox(height: 14 * scale),
                    // Stats
                    Container(
                      padding: EdgeInsets.all(10 * scale),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0a0914),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        children: [
                          _StatRow(label: 'Score', value: '${widget.gameState.score}', color: const Color(0xFFfbf236), scale: scale),
                          SizedBox(height: 4 * scale),
                          _StatRow(label: 'Moves', value: '${widget.gameState.moves}', color: const Color(0xFF9badb7), scale: scale),
                          SizedBox(height: 4 * scale),
                          _StatRow(label: 'Mistakes', value: '${widget.gameState.mistakes}', color: const Color(0xFFd95763), scale: scale),
                          if (widget.gameState.maxCombo > 0) ...[
                            SizedBox(height: 4 * scale),
                            _StatRow(label: 'Max Combo', value: '${widget.gameState.maxCombo}x', color: const Color(0xFFdf7126), scale: scale),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 16 * scale),
                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _PixelButton(
                          text: 'MENU',
                          color: const Color(0xFF3a3f5c),
                          scale: scale,
                          onTap: () {
                            Navigator.of(context).pushReplacementNamed('/');
                          },
                        ),
                        SizedBox(width: 10 * scale),
                        if (widget.gameState.currentLevel + 1 < widget.gameState.totalLevels)
                          _PixelButton(
                            text: 'NEXT →',
                            color: const Color(0xFF6abe30),
                            scale: scale,
                            onTap: () {
                              widget.gameState.selectLevel(
                                widget.gameState.currentLevel + 1,
                              );
                              Navigator.of(context)
                                  .pushReplacementNamed('/array_game');
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// FAILURE OVERLAY
// ============================================================
class _FailureOverlay extends StatefulWidget {
  final ArrayGameState gameState;
  const _FailureOverlay({required this.gameState});

  @override
  State<_FailureOverlay> createState() => _FailureOverlayState();
}

class _FailureOverlayState extends State<_FailureOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveUtils.fontScale(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _controller.value,
          child: Container(
            color: Colors.black.withAlpha(180),
            child: Center(
              child: Container(
                margin: EdgeInsets.all(24 * scale),
                constraints: BoxConstraints(maxWidth: 380 * scale),
                padding: EdgeInsets.all(24 * scale),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2a1520), Color(0xFF1a1020)],
                  ),
                  border: Border.all(
                    color: const Color(0xFFac3232).withAlpha(150),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFac3232).withAlpha(20),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('💔', style: TextStyle(fontSize: 32 * scale)),
                    SizedBox(height: 8 * scale),
                    Text(
                      'DEFEATED!',
                      style: GoogleFonts.pressStart2p(
                        color: const Color(0xFFd95763),
                        fontSize: 14 * scale,
                      ),
                    ),
                    SizedBox(height: 10 * scale),
                    Container(
                      padding: EdgeInsets.all(10 * scale),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(100),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Don't give up! Every mistake\nis a chance to learn.\nTry again, brave knight!",
                        style: GoogleFonts.pressStart2p(
                          color: const Color(0xFF9badb7),
                          fontSize: 6.5 * scale,
                          height: 1.8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 6 * scale),
                    // Tip
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10 * scale,
                        vertical: 6 * scale,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFdf7126).withAlpha(20),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: const Color(0xFFdf7126).withAlpha(60),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            color: const Color(0xFFdf7126),
                            size: 12 * scale,
                          ),
                          SizedBox(width: 6 * scale),
                          Flexible(
                            child: Text(
                              'Re-read the concept description\nbefore trying again!',
                              style: GoogleFonts.pressStart2p(
                                color: const Color(0xFFdf7126),
                                fontSize: 5.5 * scale,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16 * scale),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _PixelButton(
                          text: 'MENU',
                          color: const Color(0xFF3a3f5c),
                          scale: scale,
                          onTap: () {
                            Navigator.of(context).pushReplacementNamed('/');
                          },
                        ),
                        SizedBox(width: 10 * scale),
                        _PixelButton(
                          text: 'RETRY',
                          color: const Color(0xFFdf7126),
                          scale: scale,
                          onTap: () {
                            widget.gameState.resetLevel();
                            Navigator.of(context)
                                .pushReplacementNamed('/array_game');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// SHARED WIDGETS
// ============================================================

/// Hearts display
class _HeartsDisplay extends StatelessWidget {
  final int health;
  final double scale;
  const _HeartsDisplay({required this.health, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(ArrayGameState.maxHealth, (i) {
        final alive = i < health;
        return Padding(
          padding: EdgeInsets.only(right: 2 * scale),
          child: AnimatedScale(
            scale: alive ? 1.0 : 0.8,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              alive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: alive
                  ? const Color(0xFFd95763)
                  : const Color(0xFF3a3f5c),
              size: 16 * scale,
            ),
          ),
        );
      }),
    );
  }
}

/// Combo badge
class _ComboBadge extends StatelessWidget {
  final int combo;
  final double scale;
  const _ComboBadge({required this.combo, required this.scale});

  @override
  Widget build(BuildContext context) {
    final multiplier = combo >= 10 ? 4 : combo >= 5 ? 3 : 2;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 6 * scale,
        vertical: 3 * scale,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFdf7126), Color(0xFFd95763)],
        ),
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFdf7126).withAlpha(60),
            blurRadius: 6,
          ),
        ],
      ),
      child: Text(
        '${multiplier}x COMBO',
        style: GoogleFonts.pressStart2p(
          color: Colors.white,
          fontSize: 6 * scale,
        ),
      ),
    );
  }
}

/// Stat row for success overlay
class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final double scale;

  const _StatRow({
    required this.label,
    required this.value,
    required this.color,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.pressStart2p(
            color: const Color(0xFF696a6a),
            fontSize: 6 * scale,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.pressStart2p(
            color: color,
            fontSize: 7 * scale,
          ),
        ),
      ],
    );
  }
}

/// Reusable pixel-art style button
class _PixelButton extends StatefulWidget {
  final String text;
  final Color color;
  final double scale;
  final VoidCallback onTap;
  final bool small;

  const _PixelButton({
    required this.text,
    required this.color,
    required this.scale,
    required this.onTap,
    this.small = false,
  });

  @override
  State<_PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<_PixelButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        padding: EdgeInsets.symmetric(
          horizontal: (widget.small ? 8 : 18) * widget.scale,
          vertical: (widget.small ? 4 : 8) * widget.scale,
        ),
        decoration: BoxDecoration(
          color: _pressed
              ? widget.color.withAlpha(200)
              : widget.color,
          borderRadius: BorderRadius.circular(6),
          boxShadow: _pressed
              ? []
              : [
                  BoxShadow(
                    color: widget.color.withAlpha(40),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                  BoxShadow(
                    color: Colors.black.withAlpha(80),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
          border: Border.all(
            color: Colors.white.withAlpha(30),
            width: 1,
          ),
        ),
        transform: _pressed
            ? Matrix4.translationValues(0, 2, 0)
            : Matrix4.identity(),
        child: Text(
          widget.text,
          style: GoogleFonts.pressStart2p(
            color: Colors.white,
            fontSize: (widget.small ? 6 : 9) * widget.scale,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// VIRTUAL JOYSTICK
// ============================================================
class _VirtualJoystick extends StatefulWidget {
  final double size;
  final void Function(double dx, double dy) onDirectionChanged;

  const _VirtualJoystick({
    required this.size,
    required this.onDirectionChanged,
  });

  @override
  State<_VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<_VirtualJoystick> {
  Offset _knobOffset = Offset.zero;
  bool _isDragging = false;

  double get _maxRadius => widget.size / 2 - 18;

  void _updateKnob(Offset localPosition) {
    final center = Offset(widget.size / 2, widget.size / 2);
    var delta = localPosition - center;

    if (delta.distance > _maxRadius) {
      delta = Offset.fromDirection(delta.direction, _maxRadius);
    }

    setState(() {
      _knobOffset = delta;
      _isDragging = true;
    });

    final normalized = Offset(
      delta.dx / _maxRadius,
      delta.dy / _maxRadius,
    );
    widget.onDirectionChanged(normalized.dx, normalized.dy);
  }

  void _resetKnob() {
    setState(() {
      _knobOffset = Offset.zero;
      _isDragging = false;
    });
    widget.onDirectionChanged(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) => _updateKnob(details.localPosition),
      onPanUpdate: (details) => _updateKnob(details.localPosition),
      onPanEnd: (_) => _resetKnob(),
      onPanCancel: _resetKnob,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _JoystickPainter(
            knobOffset: _knobOffset,
            isDragging: _isDragging,
            maxRadius: _maxRadius,
          ),
        ),
      ),
    );
  }
}

class _JoystickPainter extends CustomPainter {
  final Offset knobOffset;
  final bool isDragging;
  final double maxRadius;

  _JoystickPainter({
    required this.knobOffset,
    required this.isDragging,
    required this.maxRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2 - 4;

    // Outer ring
    canvas.drawCircle(
      center,
      baseRadius,
      Paint()..color = const Color(0xFF1a1c2c).withAlpha(160),
    );
    canvas.drawCircle(
      center,
      baseRadius,
      Paint()
        ..color = const Color(0xFF5b6ee1).withAlpha(isDragging ? 120 : 60)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Direction guides (cross)
    final guidePaint = Paint()
      ..color = const Color(0xFF5b6ee1).withAlpha(30)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(center.dx, center.dy - baseRadius + 8),
      Offset(center.dx, center.dy + baseRadius - 8),
      guidePaint,
    );
    canvas.drawLine(
      Offset(center.dx - baseRadius + 8, center.dy),
      Offset(center.dx + baseRadius - 8, center.dy),
      guidePaint,
    );

    // Arrow indicators
    final arrowPaint = Paint()
      ..color = const Color(0xFF5b6ee1).withAlpha(50)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Up arrow
    final r = baseRadius - 12;
    _drawArrow(canvas, center + Offset(0, -r), 0, arrowPaint);
    _drawArrow(canvas, center + Offset(0, r), pi, arrowPaint);
    _drawArrow(canvas, center + Offset(-r, 0), -pi / 2, arrowPaint);
    _drawArrow(canvas, center + Offset(r, 0), pi / 2, arrowPaint);

    // Knob
    final knobCenter = center + knobOffset;
    final knobRadius = 16.0;

    // Knob shadow
    canvas.drawCircle(
      knobCenter + const Offset(0, 2),
      knobRadius,
      Paint()..color = Colors.black.withAlpha(80),
    );

    // Knob body
    canvas.drawCircle(
      knobCenter,
      knobRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            isDragging ? const Color(0xFF8b9de8) : const Color(0xFF5b6ee1),
            isDragging ? const Color(0xFF5b6ee1) : const Color(0xFF3a4ac7),
          ],
        ).createShader(
          Rect.fromCircle(center: knobCenter, radius: knobRadius),
        ),
    );

    // Knob highlight
    canvas.drawCircle(
      knobCenter + const Offset(-3, -3),
      6,
      Paint()..color = Colors.white.withAlpha(isDragging ? 60 : 30),
    );

    // Knob border
    canvas.drawCircle(
      knobCenter,
      knobRadius,
      Paint()
        ..color = Colors.white.withAlpha(isDragging ? 80 : 40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawArrow(Canvas canvas, Offset pos, double angle, Paint paint) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(-4, 3)
      ..lineTo(0, -3)
      ..lineTo(4, 3);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _JoystickPainter old) =>
      knobOffset != old.knobOffset || isDragging != old.isDragging;
}

// ============================================================
// ACTION BUTTON
// ============================================================
class _ActionButton extends StatefulWidget {
  final VoidCallback onTap;
  final double scale;

  const _ActionButton({required this.onTap, required this.scale});

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final pulse = _pulseController.value * 0.15;
          return AnimatedScale(
            scale: _pressed ? 0.9 : 1.0 + pulse,
            duration: const Duration(milliseconds: 80),
            child: Container(
              width: 64 * widget.scale,
              height: 64 * widget.scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    _pressed
                        ? const Color(0xFFdf7126)
                        : const Color(0xFF6abe30),
                    _pressed
                        ? const Color(0xFFac3232)
                        : const Color(0xFF4d9e2a),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withAlpha(_pressed ? 100 : 50),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6abe30).withAlpha(
                      (40 + _pulseController.value * 40).toInt(),
                    ),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.black.withAlpha(100),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '⚔',
                      style: TextStyle(fontSize: 20 * widget.scale),
                    ),
                    Text(
                      'ACT',
                      style: GoogleFonts.pressStart2p(
                        color: Colors.white,
                        fontSize: 5 * widget.scale,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
