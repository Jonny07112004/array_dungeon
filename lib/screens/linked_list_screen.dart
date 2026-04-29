import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/linked_list_game.dart';
import '../state/linked_list_game_state.dart';
import '../utils/feedback_manager.dart';

class LinkedListScreen extends StatefulWidget {
  const LinkedListScreen({super.key});

  @override
  State<LinkedListScreen> createState() => _LinkedListScreenState();
}

class _LinkedListScreenState extends State<LinkedListScreen> {
  late LinkedListGame _game;
  Offset _joystickOffset = Offset.zero;
  static const double _joystickRadius = 42;

  @override
  void initState() {
    super.initState();
    FeedbackManager().playBgm('bgm_dungeon.mp3');
    final gameState = Provider.of<LinkedListGameState>(context, listen: false);
    _game = LinkedListGame(gameState);
  }

  void _restartLevel() {
    final gameState = Provider.of<LinkedListGameState>(context, listen: false);
    gameState.resetLevel();
    setState(() {
      _game = LinkedListGame(gameState);
      _joystickOffset = Offset.zero;
    });
  }

  void _goToNextLevel() {
    final gameState = Provider.of<LinkedListGameState>(context, listen: false);
    final nextLevel = gameState.currentLevel + 1;
    if (nextLevel < gameState.totalLevels &&
        gameState.unlockedLevels[nextLevel]) {
      gameState.selectLevel(nextLevel);
      setState(() {
        _game = LinkedListGame(gameState);
        _joystickOffset = Offset.zero;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  void _updateJoystick(Offset localPosition) {
    final center = const Offset(_joystickRadius, _joystickRadius);
    final delta = localPosition - center;
    final distance = delta.distance;
    final clamped = distance > _joystickRadius
        ? Offset.fromDirection(delta.direction, _joystickRadius)
        : delta;

    setState(() => _joystickOffset = clamped);
    _game.setJoystickInput(
      clamped.dx / _joystickRadius,
      clamped.dy / _joystickRadius,
    );
  }

  void _releaseJoystick() {
    setState(() => _joystickOffset = Offset.zero);
    _game.setJoystickInput(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: _game),
          _LinkedListHud(onBack: () => Navigator.of(context).pop()),
          _MobileControls(
            joystickOffset: _joystickOffset,
            joystickRadius: _joystickRadius,
            onJoystickDrag: _updateJoystick,
            onJoystickRelease: _releaseJoystick,
            onInteract: _game.triggerInteract,
          ),
          Consumer<LinkedListGameState>(
            builder: (context, state, child) {
              if (!state.isLevelComplete) return const SizedBox.shrink();
              return _LevelCompleteOverlay(
                state: state,
                onRetry: _restartLevel,
                onNext: _goToNextLevel,
                onMenu: () => Navigator.of(context).pop(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LinkedListHud extends StatelessWidget {
  final VoidCallback onBack;

  const _LinkedListHud({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                  ),
                  onPressed: onBack,
                ),
                Consumer<LinkedListGameState>(
                  builder: (context, state, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(170),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF3a3f5c)),
                      ),
                      child: Text(
                        'Mistakes: ${state.mistakes}',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 92),
              child: Consumer<LinkedListGameState>(
                builder: (context, state, child) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF5b6ee1)),
                    ),
                    child: Text(
                      state.pedagogyText,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileControls extends StatelessWidget {
  final Offset joystickOffset;
  final double joystickRadius;
  final ValueChanged<Offset> onJoystickDrag;
  final VoidCallback onJoystickRelease;
  final VoidCallback onInteract;

  const _MobileControls({
    required this.joystickOffset,
    required this.joystickRadius,
    required this.onJoystickDrag,
    required this.onJoystickRelease,
    required this.onInteract,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              GestureDetector(
                onPanStart: (details) => onJoystickDrag(details.localPosition),
                onPanUpdate: (details) => onJoystickDrag(details.localPosition),
                onPanEnd: (_) => onJoystickRelease(),
                onPanCancel: onJoystickRelease,
                child: Container(
                  width: joystickRadius * 2,
                  height: joystickRadius * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withAlpha(120),
                    border: Border.all(color: const Color(0xFF5b6ee1)),
                  ),
                  child: Center(
                    child: Transform.translate(
                      offset: joystickOffset,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF6abe30),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: onInteract,
                child: Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF5b6ee1).withAlpha(210),
                    border: Border.all(color: const Color(0xFFcbdbfc)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF5b6ee1).withAlpha(80),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.touch_app_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelCompleteOverlay extends StatelessWidget {
  final LinkedListGameState state;
  final VoidCallback onRetry;
  final VoidCallback onNext;
  final VoidCallback onMenu;

  const _LevelCompleteOverlay({
    required this.state,
    required this.onRetry,
    required this.onNext,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    final hasNext = state.currentLevel + 1 < state.totalLevels &&
        state.unlockedLevels[state.currentLevel + 1];
    final stars = state.starsPerLevel[state.currentLevel];

    return Container(
      color: Colors.black.withAlpha(180),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxWidth: 360),
          decoration: BoxDecoration(
            color: const Color(0xFF15162a),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF6abe30), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'LEVEL COMPLETE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  return Icon(
                    index < stars
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: const Color(0xFFfbf236),
                    size: 34,
                  );
                }),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Retry',
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filledTonal(
                    tooltip: 'Menu',
                    onPressed: onMenu,
                    icon: const Icon(Icons.grid_view_rounded),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filled(
                    tooltip: hasNext ? 'Next level' : 'Back to menu',
                    onPressed: onNext,
                    icon: Icon(
                      hasNext
                          ? Icons.arrow_forward_rounded
                          : Icons.check_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
