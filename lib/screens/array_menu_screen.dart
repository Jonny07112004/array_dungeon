import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/array_game_state.dart';
import '../utils/responsive_utils.dart';
import '../utils/feedback_manager.dart';

class ArrayMenuScreen extends StatefulWidget {
  const ArrayMenuScreen({super.key});

  @override
  State<ArrayMenuScreen> createState() => _ArrayMenuScreenState();
}

class _ArrayMenuScreenState extends State<ArrayMenuScreen>
    with TickerProviderStateMixin {
  late AnimationController _titleController;
  late AnimationController _cardsController;
  late AnimationController _bgController;
  late Animation<double> _titleGlow;

  @override
  void initState() {
    super.initState();
    FeedbackManager().playBgm('bgm_menu.mp3');

    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _titleGlow = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeInOut),
    );

    _cardsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _cardsController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveUtils.fontScale(context);
    final padding = ResponsiveUtils.screenPadding(context);
    final columns = ResponsiveUtils.gridColumns(context);
    final maxWidth = ResponsiveUtils.maxContentWidth(context);

    return Consumer<ArrayGameState>(
      builder: (context, gameState, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0a0914),
          body: Stack(
            children: [
              // Animated background particles
              AnimatedBuilder(
                animation: _bgController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _MenuBackgroundPainter(_bgController.value),
                    size: MediaQuery.of(context).size,
                  );
                },
              ),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      children: [
                        SizedBox(height: 16 * scale),
                        // Animated Title
                        AnimatedBuilder(
                          animation: _titleGlow,
                          builder: (context, child) {
                            return Column(
                              children: [
                                // Knight character preview
                                SizedBox(
                                  height: 60 * scale,
                                  child: CustomPaint(
                                    painter: _MenuKnightPainter(_titleController.value),
                                    size: Size(48 * scale, 60 * scale),
                                  ),
                                ),
                                SizedBox(height: 8 * scale),
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      Color.lerp(
                                        const Color(0xFFfbf236),
                                        const Color(0xFFffffff),
                                        _titleGlow.value * 0.3,
                                      )!,
                                      const Color(0xFFdf7126),
                                      Color.lerp(
                                        const Color(0xFFfbf236),
                                        const Color(0xFFd95763),
                                        _titleGlow.value * 0.5,
                                      )!,
                                    ],
                                  ).createShader(bounds),
                                  child: Text(
                                    'ARRAY DUNGEON',
                                    style: GoogleFonts.pressStart2p(
                                      color: Colors.white,
                                      fontSize: 18 * scale,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: 4 * scale),
                        Text(
                          'Master arrays through pixel adventures',
                          style: GoogleFonts.pressStart2p(
                            color: const Color(0xFF6b7a8d),
                            fontSize: 7 * scale,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12 * scale),
                        // Progress bar
                        _ProgressBar(
                          totalStars: gameState.totalStars,
                          maxStars: gameState.maxTotalStars,
                          scale: scale,
                        ),
                        SizedBox(height: 12 * scale),
                        // Level Grid
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: padding.left,
                            ),
                            child: columns == 1
                                ? _buildListView(gameState, scale)
                                : _buildGridView(gameState, scale, columns),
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
      },
    );
  }

  Widget _buildListView(ArrayGameState gameState, double scale) {
    return ListView.builder(
      itemCount: gameState.totalLevels,
      itemBuilder: (context, index) {
        return _buildAnimatedCard(gameState, index, scale);
      },
    );
  }

  Widget _buildGridView(ArrayGameState gameState, double scale, int columns) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 3.2,
      ),
      itemCount: gameState.totalLevels,
      itemBuilder: (context, index) {
        return _buildAnimatedCard(gameState, index, scale);
      },
    );
  }

  Widget _buildAnimatedCard(ArrayGameState gameState, int index, double scale) {
    final info = ArrayGameState.levelInfo[index];
    final unlocked = gameState.unlockedLevels[index];
    final stars = gameState.starsPerLevel[index];

    // Staggered animation
    final delay = index * 0.1;
    final anim = CurvedAnimation(
      parent: _cardsController,
      curve: Interval(
        delay.clamp(0.0, 0.7),
        (delay + 0.3).clamp(0.0, 1.0),
        curve: Curves.easeOutBack,
      ),
    );

    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - anim.value)),
          child: Opacity(
            opacity: anim.value.clamp(0.0, 1.0),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _LevelCard(
                levelNumber: index + 1,
                title: info['title']!,
                topic: info['topic']!,
                icon: info['icon']!,
                stars: stars,
                unlocked: unlocked,
                scale: scale,
                onTap: unlocked
                    ? () {
                        gameState.selectLevel(index);
                        Navigator.of(context).pushNamed('/array_game');
                      }
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Progress bar showing total stars
class _ProgressBar extends StatelessWidget {
  final int totalStars;
  final int maxStars;
  final double scale;

  const _ProgressBar({
    required this.totalStars,
    required this.maxStars,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxStars > 0 ? totalStars / maxStars : 0.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24 * scale),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, color: const Color(0xFFfbf236), size: 14 * scale),
                  SizedBox(width: 4 * scale),
                  Text(
                    '$totalStars / $maxStars',
                    style: GoogleFonts.pressStart2p(
                      color: const Color(0xFF9badb7),
                      fontSize: 7 * scale,
                    ),
                  ),
                ],
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: GoogleFonts.pressStart2p(
                  color: const Color(0xFFfbf236),
                  fontSize: 7 * scale,
                ),
              ),
            ],
          ),
          SizedBox(height: 4 * scale),
          Container(
            height: 6 * scale,
            decoration: BoxDecoration(
              color: const Color(0xFF1a1c2c),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: const Color(0xFF3a3f5c),
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6abe30), Color(0xFFfbf236)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Enhanced level card with glassmorphism
class _LevelCard extends StatefulWidget {
  final int levelNumber;
  final String title;
  final String topic;
  final String icon;
  final int stars;
  final bool unlocked;
  final double scale;
  final VoidCallback? onTap;

  const _LevelCard({
    required this.levelNumber,
    required this.title,
    required this.topic,
    required this.icon,
    required this.stars,
    required this.unlocked,
    required this.scale,
    this.onTap,
  });

  @override
  State<_LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<_LevelCard>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: EdgeInsets.all(12 * widget.scale),
          decoration: BoxDecoration(
            gradient: widget.unlocked
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1c1e30), Color(0xFF15162a)],
                  )
                : null,
            color: widget.unlocked ? null : const Color(0xFF0e0f1a),
            border: Border.all(
              color: widget.unlocked
                  ? widget.stars > 0
                      ? const Color(0xFF6abe30).withAlpha(120)
                      : const Color(0xFF3a4670)
                  : const Color(0xFF1a1c2c),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: widget.unlocked
                ? [
                    BoxShadow(
                      color: widget.stars == 3
                          ? const Color(0xFFfbf236).withAlpha(15)
                          : const Color(0xFF5b6ee1).withAlpha(10),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              // Level number badge with icon
              Container(
                width: 40 * widget.scale,
                height: 40 * widget.scale,
                decoration: BoxDecoration(
                  gradient: widget.unlocked
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF5b6ee1), Color(0xFF3a4ac7)],
                        )
                      : null,
                  color: widget.unlocked ? null : const Color(0xFF2a2d3e),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: widget.unlocked
                      ? [
                          BoxShadow(
                            color: const Color(0xFF5b6ee1).withAlpha(40),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: widget.unlocked
                      ? Text(
                          widget.icon,
                          style: TextStyle(fontSize: 18 * widget.scale),
                        )
                      : Icon(
                          Icons.lock_rounded,
                          color: const Color(0xFF4e4a5c),
                          size: 18 * widget.scale,
                        ),
                ),
              ),
              SizedBox(width: 12 * widget.scale),
              // Level info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          'LV${widget.levelNumber}',
                          style: GoogleFonts.pressStart2p(
                            color: widget.unlocked
                                ? const Color(0xFF5b6ee1)
                                : const Color(0xFF3a3f5c),
                            fontSize: 6 * widget.scale,
                          ),
                        ),
                        SizedBox(width: 6 * widget.scale),
                        Expanded(
                          child: Text(
                            widget.title,
                            style: GoogleFonts.pressStart2p(
                              color: widget.unlocked
                                  ? const Color(0xFFfbf236)
                                  : const Color(0xFF4e4a5c),
                              fontSize: 8 * widget.scale,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4 * widget.scale),
                    Text(
                      widget.topic,
                      style: GoogleFonts.pressStart2p(
                        color: widget.unlocked
                            ? const Color(0xFF7a8ba0)
                            : const Color(0xFF3a3845),
                        fontSize: 6 * widget.scale,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Stars
              if (widget.stars > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    return Padding(
                      padding: EdgeInsets.only(left: 1 * widget.scale),
                      child: Icon(
                        i < widget.stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: i < widget.stars
                            ? const Color(0xFFfbf236)
                            : const Color(0xFF3a3f5c),
                        size: 16 * widget.scale,
                      ),
                    );
                  }),
                )
              else if (widget.unlocked)
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: const Color(0xFF5b6ee1),
                  size: 14 * widget.scale,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated menu background with floating particles
class _MenuBackgroundPainter extends CustomPainter {
  final double phase;
  final Random _rng = Random(123);

  _MenuBackgroundPainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    // Dark gradient background
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0a0914), Color(0xFF12111f), Color(0xFF0a0914)],
        ).createShader(Offset.zero & size),
    );

    // Floating stars/particles
    for (int i = 0; i < 40; i++) {
      final baseX = _rng.nextDouble() * size.width;
      final baseY = _rng.nextDouble() * size.height;
      final pSize = 0.5 + _rng.nextDouble() * 1.5;
      final speed = 0.5 + _rng.nextDouble();

      final x = (baseX + sin(phase * 2 * pi * speed + i) * 10) % size.width;
      final y = (baseY + cos(phase * 2 * pi * speed * 0.7 + i) * 8) % size.height;
      final alpha = (30 + sin(phase * 2 * pi * 2 + i * 0.5) * 20).toInt().clamp(10, 60);

      canvas.drawCircle(
        Offset(x, y),
        pSize,
        Paint()..color = Color.fromARGB(alpha, 91, 110, 225),
      );
    }

    // Subtle grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFF1a1c2c).withAlpha(30)
      ..strokeWidth = 0.5;

    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Mini pixel knight for the menu header
class _MenuKnightPainter extends CustomPainter {
  final double animPhase;

  _MenuKnightPainter(this.animPhase);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final bounce = sin(animPhase * pi * 2) * 2;
    final scale = 2.0;

    canvas.save();
    canvas.translate(cx - 12 * scale, cy - 15 * scale + bounce);
    canvas.scale(scale);

    // Shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(12, 31 - bounce / scale), width: 16, height: 4),
      Paint()..color = Colors.black.withAlpha(60),
    );

    // Helmet
    canvas.drawRect(const Rect.fromLTWH(5, 0, 14, 5), Paint()..color = const Color(0xFF9badb7));
    canvas.drawRect(const Rect.fromLTWH(10, -2, 4, 3), Paint()..color = const Color(0xFFd95763));
    canvas.drawRect(const Rect.fromLTWH(8, 3, 8, 3), Paint()..color = const Color(0xFF3f3f74));

    // Head
    canvas.drawRect(const Rect.fromLTWH(7, 3, 10, 8), Paint()..color = const Color(0xFFd9a066));

    // Eyes
    canvas.drawRect(const Rect.fromLTWH(9, 5, 2, 2), Paint()..color = Colors.white);
    canvas.drawRect(const Rect.fromLTWH(10, 6, 1, 1), Paint()..color = const Color(0xFF1a1c2c));
    canvas.drawRect(const Rect.fromLTWH(13, 5, 2, 2), Paint()..color = Colors.white);
    canvas.drawRect(const Rect.fromLTWH(14, 6, 1, 1), Paint()..color = const Color(0xFF1a1c2c));

    // Body
    canvas.drawRect(const Rect.fromLTWH(5, 11, 14, 10), Paint()..color = const Color(0xFF3a3f5c));
    canvas.drawRect(const Rect.fromLTWH(7, 12, 10, 5), Paint()..color = const Color(0xFF5b6ee1));
    canvas.drawRect(const Rect.fromLTWH(5, 19, 14, 2), Paint()..color = const Color(0xFF663931));
    canvas.drawRect(const Rect.fromLTWH(10, 19, 4, 2), Paint()..color = const Color(0xFFfbf236));

    // Legs
    canvas.drawRect(const Rect.fromLTWH(6, 21, 5, 6), Paint()..color = const Color(0xFF45283c));
    canvas.drawRect(const Rect.fromLTWH(13, 21, 5, 6), Paint()..color = const Color(0xFF45283c));
    canvas.drawRect(const Rect.fromLTWH(5, 25, 6, 3), Paint()..color = const Color(0xFF663931));
    canvas.drawRect(const Rect.fromLTWH(13, 25, 6, 3), Paint()..color = const Color(0xFF663931));

    // Sword
    canvas.drawRect(const Rect.fromLTWH(20, 12, 4, 3), Paint()..color = const Color(0xFFfbf236));
    canvas.drawRect(const Rect.fromLTWH(21, 0, 2, 13), Paint()..color = const Color(0xFFcbdbfc));

    // Shield
    canvas.drawRect(const Rect.fromLTWH(0, 11, 6, 8), Paint()..color = const Color(0xFF5b6ee1));
    canvas.drawRect(const Rect.fromLTWH(1, 12, 4, 6), Paint()..color = const Color(0xFF3a3f5c));
    canvas.drawRect(const Rect.fromLTWH(2, 13, 2, 4), Paint()..color = const Color(0xFFfbf236));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
