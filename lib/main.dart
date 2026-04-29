import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/array_game_state.dart';
import 'state/linked_list_game_state.dart';
import 'screens/array_menu_screen.dart';
import 'screens/array_overlay.dart';
import 'screens/main_selection_screen.dart';
import 'screens/linked_list_screen.dart';
import 'screens/linked_list_menu_screen.dart';
import 'game/array_dungeon_game.dart';
import 'utils/feedback_manager.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ArrayGameState()),
        ChangeNotifierProvider(create: (_) => LinkedListGameState()),
      ],
      child: const ArrayDungeonApp(),
    ),
  );
}

class ArrayDungeonApp extends StatelessWidget {
  const ArrayDungeonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Array Dungeon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0f0e17),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const MainSelectionScreen(),
        '/array_menu': (context) => const ArrayMenuScreen(),
        '/array_game': (context) => const ArrayGameScreen(),
        '/linked_list_menu': (context) => const LinkedListMenuScreen(),
        '/linked_list_game': (context) => const LinkedListScreen(),
      },
    );
  }
}

class ArrayGameScreen extends StatefulWidget {
  const ArrayGameScreen({super.key});

  @override
  State<ArrayGameScreen> createState() => _ArrayGameScreenState();
}

class _ArrayGameScreenState extends State<ArrayGameScreen> {
  late ArrayDungeonGame _game;

  @override
  void initState() {
    super.initState();
    FeedbackManager().playBgm('bgm_dungeon.mp3');
    final gameState = Provider.of<ArrayGameState>(context, listen: false);
    _game = ArrayDungeonGame(gameState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: _game),
          ArrayOverlay(game: _game),
        ],
      ),
    );
  }
}
