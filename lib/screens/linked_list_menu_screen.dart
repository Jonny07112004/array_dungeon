import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/linked_list_game_state.dart';
import '../utils/responsive_utils.dart';
import '../utils/feedback_manager.dart';

class LinkedListMenuScreen extends StatefulWidget {
  const LinkedListMenuScreen({super.key});

  @override
  State<LinkedListMenuScreen> createState() => _LinkedListMenuScreenState();
}

class _LinkedListMenuScreenState extends State<LinkedListMenuScreen>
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

    return Consumer<LinkedListGameState>(
      builder: (context, gameState, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0a0914),
          body: Stack(
            children: [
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
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                        SizedBox(height: 8 * scale),
                        AnimatedBuilder(
                          animation: _titleGlow,
                          builder: (context, child) {
                            return Column(
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      Color.lerp(
                                        const Color(0xFF5b6ee1),
                                        const Color(0xFFffffff),
                                        _titleGlow.value * 0.3,
                                      )!,
                                      const Color(0xFF6abe30),
                                      Color.lerp(
                                        const Color(0xFF5b6ee1),
                                        const Color(0xFFcbdbfc),
                                        _titleGlow.value * 0.5,
                                      )!,
                                    ],
                                  ).createShader(bounds),
                                  child: Text(
                                    'THE SPIRIT CHAIN',
                                    style: GoogleFonts.pressStart2p(
                                      color: Colors.white,
                                      fontSize: 16 * scale,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: 8 * scale),
                        Text(
                          'Master dynamic memory allocation',
                          style: GoogleFonts.pressStart2p(
                            color: const Color(0xFF6b7a8d),
                            fontSize: 7 * scale,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12 * scale),
                        _ProgressBar(
                          totalStars: gameState.totalStars,
                          maxStars: gameState.maxTotalStars,
                          scale: scale,
                        ),
                        SizedBox(height: 12 * scale),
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

  Widget _buildListView(LinkedListGameState gameState, double scale) {
    return ListView.builder(
      itemCount: gameState.totalLevels,
      itemBuilder: (context, index) {
        return _buildAnimatedCard(gameState, index, scale);
      },
    );
  }

  Widget _buildGridView(LinkedListGameState gameState, double scale, int columns) {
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

  Widget _buildAnimatedCard(LinkedListGameState gameState, int index, double scale) {
    final info = LinkedListGameState.levelInfo[index];
    final unlocked = gameState.unlockedLevels[index];
    final stars = gameState.starsPerLevel[index];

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
                        Navigator.of(context).pushNamed('/linked_list_game');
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
                      colors: [Color(0xFF5b6ee1), Color(0xFF6abe30)],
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
                      ? const Color(0xFF5b6ee1).withAlpha(120)
                      : const Color(0xFF3a4ac7)
                  : const Color(0xFF1a1c2c),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                width: 40 * widget.scale,
                height: 40 * widget.scale,
                decoration: BoxDecoration(
                  gradient: widget.unlocked
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF6abe30), Color(0xFF4d9e2a)],
                        )
                      : null,
                  color: widget.unlocked ? null : const Color(0xFF2a2d3e),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: widget.unlocked
                      ? Text(
                          widget.icon,
                          style: TextStyle(fontSize: 18 * widget.scale, color: Colors.white),
                        )
                      : Icon(
                          Icons.lock_rounded,
                          color: const Color(0xFF4e4a5c),
                          size: 18 * widget.scale,
                        ),
                ),
              ),
              SizedBox(width: 12 * widget.scale),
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
                                ? const Color(0xFF6abe30)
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
                                  ? const Color(0xFFcbdbfc)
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

class _MenuBackgroundPainter extends CustomPainter {
  final double phase;
  final Random _rng = Random(456);

  _MenuBackgroundPainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0a0914), Color(0xFF12111f), Color(0xFF0a0914)],
        ).createShader(Offset.zero & size),
    );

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
        Paint()..color = const Color(0xFF5b6ee1).withAlpha(alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
