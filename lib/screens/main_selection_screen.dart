import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/responsive_utils.dart';
import '../utils/feedback_manager.dart';

class MainSelectionScreen extends StatefulWidget {
  const MainSelectionScreen({super.key});

  @override
  State<MainSelectionScreen> createState() => _MainSelectionScreenState();
}

class _MainSelectionScreenState extends State<MainSelectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _cardsController;

  @override
  void initState() {
    super.initState();
    FeedbackManager().playBgm('bgm_menu.mp3');

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    _cardsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveUtils.fontScale(context);
    final maxWidth = ResponsiveUtils.maxContentWidth(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0a0914),
      body: Stack(
        children: [
          // Animated background particles
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              return CustomPaint(
                painter: _SelectionBackgroundPainter(_bgController.value),
                size: MediaQuery.of(context).size,
              );
            },
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'DATA DUNGEONS',
                      style: GoogleFonts.pressStart2p(
                        color: Colors.white,
                        fontSize: 22 * scale,
                        shadows: [
                          const Shadow(
                            color: Color(0xFF5b6ee1),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          )
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10 * scale),
                    Text(
                      'Select your algorithm adventure',
                      style: GoogleFonts.pressStart2p(
                        color: const Color(0xFF9badb7),
                        fontSize: 8 * scale,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 40 * scale),
                    
                    // Cards
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24 * scale),
                      child: Column(
                        children: [
                          _buildAnimatedCard(
                            delay: 0.0,
                            title: 'ARRAY DUNGEON',
                            subtitle: 'Contiguous Memory Mastery',
                            icon: Icons.view_array_rounded,
                            color: const Color(0xFFfbf236),
                            glowColor: const Color(0xFFdf7126),
                            onTap: () {
                              Navigator.of(context).pushNamed('/array_menu');
                            },
                            scale: scale,
                          ),
                          SizedBox(height: 20 * scale),
                          _buildAnimatedCard(
                            delay: 0.2,
                            title: 'THE SPIRIT CHAIN',
                            subtitle: 'Linked List Traversal',
                            icon: Icons.link_rounded,
                            color: const Color(0xFF5b6ee1),
                            glowColor: const Color(0xFF6abe30),
                            onTap: () {
                              Navigator.of(context).pushNamed('/linked_list_menu');
                            },
                            scale: scale,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedCard({
    required double delay,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color glowColor,
    required VoidCallback onTap,
    required double scale,
  }) {
    final anim = CurvedAnimation(
      parent: _cardsController,
      curve: Interval(
        delay,
        (delay + 0.5).clamp(0.0, 1.0),
        curve: Curves.easeOutBack,
      ),
    );

    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - anim.value)),
          child: Opacity(
            opacity: anim.value.clamp(0.0, 1.0),
            child: _SelectionCard(
              title: title,
              subtitle: subtitle,
              icon: icon,
              color: color,
              glowColor: glowColor,
              onTap: onTap,
              scale: scale,
            ),
          ),
        );
      },
    );
  }
}

class _SelectionCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color glowColor;
  final VoidCallback onTap;
  final double scale;

  const _SelectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.glowColor,
    required this.onTap,
    required this.scale,
  });

  @override
  State<_SelectionCard> createState() => _SelectionCardState();
}

class _SelectionCardState extends State<_SelectionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: EdgeInsets.all(20 * widget.scale),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1c1e30),
                const Color(0xFF15162a),
              ],
            ),
            border: Border.all(
              color: widget.color.withAlpha(150),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withAlpha(_pressed ? 60 : 30),
                blurRadius: _pressed ? 8 : 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12 * widget.scale),
                decoration: BoxDecoration(
                  color: const Color(0xFF0e0f1a),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: widget.color.withAlpha(80)),
                ),
                child: Icon(
                  widget.icon,
                  color: widget.color,
                  size: 32 * widget.scale,
                ),
              ),
              SizedBox(width: 16 * widget.scale),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: GoogleFonts.pressStart2p(
                        color: Colors.white,
                        fontSize: 10 * widget.scale,
                      ),
                    ),
                    SizedBox(height: 8 * widget.scale),
                    Text(
                      widget.subtitle,
                      style: GoogleFonts.pressStart2p(
                        color: const Color(0xFF9badb7),
                        fontSize: 7 * widget.scale,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: widget.color,
                size: 20 * widget.scale,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionBackgroundPainter extends CustomPainter {
  final double phase;
  final Random _rng = Random(42);

  _SelectionBackgroundPainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    // Dark gradient background
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0a0914), Color(0xFF1c1e30), Color(0xFF0a0914)],
        ).createShader(Offset.zero & size),
    );

    // Floating particles
    for (int i = 0; i < 60; i++) {
      final baseX = _rng.nextDouble() * size.width;
      final baseY = _rng.nextDouble() * size.height;
      final pSize = 1.0 + _rng.nextDouble() * 2.0;
      final speed = 0.5 + _rng.nextDouble();

      final x = (baseX + sin(phase * 2 * pi * speed + i) * 15) % size.width;
      final y = (baseY + cos(phase * 2 * pi * speed * 0.7 + i) * 10) % size.height;
      
      // Alternate between array colors and linked list colors
      final isArrayParticle = i % 2 == 0;
      final baseColor = isArrayParticle ? const Color(0xFFfbf236) : const Color(0xFF5b6ee1);
      final alpha = (40 + sin(phase * 2 * pi * 3 + i) * 30).toInt().clamp(20, 80);

      canvas.drawCircle(
        Offset(x, y),
        pSize,
        Paint()..color = baseColor.withAlpha(alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
