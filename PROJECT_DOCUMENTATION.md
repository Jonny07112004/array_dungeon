# Array Dungeon - Project Documentation

## Overview

`Array Dungeon` is a Flutter-based educational game built with the Flame game engine. It teaches fundamental data structure concepts through two themed game worlds:

- **Array Dungeon**: array concepts such as indexing, traversal, insertion, deletion, linear search, sorting, merge sort, and reversal.
- **The Spirit Chain**: linked list concepts such as traversal, insertion, doubly linked list behavior, deletion, and reversal.

The app combines Flutter UI screens for menus and overlays with Flame scenes for interactive gameplay.

## Tech Stack

- Flutter (Dart)
- Flame game engine
- Flame Audio
- Provider for state management
- Google Fonts

### Dependencies

Defined in `pubspec.yaml`:

- `flutter`
- `cupertino_icons`
- `flame`
- `flame_audio`
- `provider`
- `google_fonts`

## Folder Structure

Key folders and purpose:

- `lib/`
  - `main.dart` - app entry point, route setup, game initialization
  - `game/` - Flame game classes, levels, and components
  - `screens/` - Flutter UI screens and overlays
  - `state/` - game state models and progression logic
  - `utils/` - responsive sizing, audio/haptic feedback
- `assets/audio/` - music and SFX files

## Entry Point and Routing

`lib/main.dart` starts the app and registers state providers:

- `ArrayGameState`
- `LinkedListGameState`

Routes:

- `/` → `MainSelectionScreen`
- `/array_menu` → `ArrayMenuScreen`
- `/array_game` → embedded `ArrayDungeonGame` + `ArrayOverlay`
- `/linked_list_menu` → `LinkedListMenuScreen`
- `/linked_list_game` → embedded `LinkedListGame` + `LinkedListScreen`

## State Management

### Array Game State

File: `lib/state/array_game_state.dart`

Contains:

- current play level and unlock state
- star ratings per level
- gameplay phase: teaching, playing, success, failed
- player score, moves, mistakes, health, combo
- array-specific state such as `arrayData`, `highlightedIndex`, `selectedIndex`, `targetValue`, `comparisons`, `swaps`
- level metadata and pedagogy text in `levelInfo`
- methods for selecting levels, starting play, resetting state, leveling success/failure, scoring, and feedback

### Linked List Game State

File: `lib/state/linked_list_game_state.dart`

Contains:

- linked list head node and node model definitions
- current level, unlock progression, stars
- pedagogy text and mistakes counter
- level-specific state flags and temporary objects:
  - traversal/shortcut tracking
  - insertion floating node / tail pointer
  - doubly linked key collection
  - deletion target and connection state
  - reversal progress
- level initialization methods for each linked list level
- helper methods for finding nodes, updating pedagogy text, and marking completion

## UI Screens

### Main Selection Screen

File: `lib/screens/main_selection_screen.dart`

- full-screen animated menu
- two big selection cards:
  - Array Dungeon
  - The Spirit Chain
- uses `ResponsiveUtils` for adaptive font and layout
- plays menu BGM

### Array Menu Screen

File: `lib/screens/array_menu_screen.dart`

- animated title and background
- level cards generated from `ArrayGameState.levelInfo`
- progress bar based on total stars
- unlock gating and star display
- starts levels by calling `gameState.selectLevel` and navigating to `/array_game`

### Linked List Menu Screen

File: `lib/screens/linked_list_menu_screen.dart`

- similar structure to array menu screen
- shows linked list levels and progress
- uses `LinkedListGameState.levelInfo`
- starts levels by calling `gameState.selectLevel` and navigating to `/linked_list_game`

### Array Overlay

File: `lib/screens/array_overlay.dart`

Overlay layers:

- teaching panel: concept text, title, start button
- play HUD: score, hearts, combo, pedagogy text, quit button
- success overlay
- failure overlay
- mobile virtual joystick and action button
- desktop keyboard hint

Control hints:

- `WASD` / arrow keys to move
- `SPACE` / `ENTER` to interact

### Linked List Screen

File: `lib/screens/linked_list_screen.dart`

- embeds `LinkedListGame` in `GameWidget`
- renders HUD with pedagogy text and mistakes count
- mobile joystick controls and interact button
- level completion overlay with retry/next/menu actions

## Game Engine Architecture

### Array Game Engine

File: `lib/game/array_dungeon_game.dart`

- extends `FlameGame` with `KeyboardEvents`
- fixed-resolution camera: `420 x 280`
- manages active level instance via `BaseArrayLevel`
- handles keyboard input, joystick input, and screen shake
- routes level index to one of 8 concrete array levels

### Linked List Game Engine

File: `lib/game/linked_list_game.dart`

- extends `FlameGame` with `KeyboardEvents`
- fixed-resolution camera: `420 x 280`
- manages active `BaseLinkedListLevel`
- handles keyboard input, joystick input, and screen shake
- routes current linked list level index to 5 specific levels

## Shared Level Base Classes

### BaseArrayLevel

File: `lib/game/levels/base_array_level.dart`

Provides shared mechanics for array-based levels:

- dungeon background, knight character, and particles
- cell creation, layout, and positioning
- proximity detection for nearest cell
- `interactWithNearestCell()` to trigger cell interactions
- correct/wrong feedback logic
- level completion and failure behavior
- cell highlight, label, and animation utilities
- shared helper methods for generating arrays and sorting

### BaseLinkedListLevel

File: `lib/game/levels/base_linked_list_level.dart`

Provides shared mechanics for linked-list-based levels:

- dungeon background, knight, particles
- visual node graph and pointer drawing
- proximity detection for nearest node
- safe-ground and fall detection if the knight leaves the list path
- node interaction via `interactWithNearestNode()`
- graph construction from `LinkedListGameState`
- pointer state logic for broken/connected links

## Gameplay Levels

### Array Levels

Implemented levels in `lib/game/levels/`:

1. `LevelIndexing` - array indexing & access
2. `LevelTraversal` - traversing arrays and sum logic
3. `LevelInsertion` - inserting into an array and shifting values
4. `LevelDeletion` - deleting from an array and shifting values
5. `LevelSearch` - linear search / value lookup
6. `LevelSorting` - bubble sort / adjacent swaps
7. `LevelMergeSort` - merge sort and divide/merge concepts
8. `LevelReversal` - reversing an array in-place

Each level:

- overrides `initLevel()` to set up array data and game state
- overrides `onCellTapped()` to implement level-specific rules
- uses `gameState` to update pedagogy text, score, and mistakes
- uses cell state transitions for correct/wrong/animation feedback

### Linked List Levels

Implemented levels in `lib/game/levels/`:

1. `LinkedListLevel1` - traversal and pointer-following
2. `LinkedListLevel2` - insertion into a linked list
3. `LinkedListLevel3` - doubly linked list traversal behavior
4. `LinkedListLevel4` - deletion and pointer reconnection
5. `LinkedListLevel5` - reversing a linked list

Each level:

- builds the visual graph from linked list state
- uses pointer and node logic to enforce valid traversal
- updates pedagogy text and level progress via `LinkedListGameState`

## Visual Components

### ArrayCell

File: `lib/game/components/array_cell.dart`

- renders an array slot with value and optional labels
- supports states: normal, highlighted, selected, correct, wrong, eliminated, inserting, shifting, faceDown
- animation features: glow, shake, scale bounce, grow-in, move, destroy
- tap handling via Flame `TapCallbacks`

### LinkedNodeComponent

File: `lib/game/components/linked_node_component.dart`

- renders linked list node visuals, labels, and pointer interactions
- supports head marker and custom state-driven coloring
- responds to tap events and node selection

### PixelKnight

File: `lib/game/components/pixel_knight.dart`

- player avatar
- movement control and walking animation
- speech bubbles and mood states
- responds to correct/wrong events

### DungeonBackground

File: `lib/game/components/dungeon_background.dart`

- draws a stylized dungeon backdrop for both arrays and linked list scenes

### ParticleSystem

File: `lib/game/components/particle_system.dart`

- spawns visual feedback particles for dust, sparks, confetti, errors, etc.

## Audio and Feedback

Audio files in `assets/audio/`:

- `bgm_dungeon.mp3`
- `bgm_menu.mp3`
- `collect.mp3`
- `correct.mp3`
- `level_complete.mp3`
- `step.mp3`
- `swap.mp3`
- `tap.mp3`
- `wrong.mp3`

Feedback is centralized by `lib/utils/feedback_manager.dart`, which handles:

- background music playback
- sound effects
- optional haptic feedback
- toggles for sound/haptics

## Responsive Support

`lib/utils/responsive_utils.dart` controls layout and scaling:

- font scaling for screen width
- adaptive padding
- grid column counts for menu screens
- screen size categories (mobile, tablet, desktop)
- camera resolution hints

## Porting Guidance

To create this game in another tech stack, mirror the app structure and core systems:

1. **Navigation and routing**
   - main menu
   - array/linked-list menu screens
   - game screen with embedded game view and overlay UI

2. **Global state model**
   - separate state for array and linked list modes
   - level progression, unlocks, stars, score, mistakes, and teaching text
   - methods to select, reset, succeed, and fail levels

3. **Game engine abstraction**
   - top-level game controller for arrays and linked lists
   - fixed viewport/camera
   - input plumbing for keyboard and touch/joystick
   - screen shake and feedback triggers

4. **Base level abstractions**
   - common array-level base class for cell grid and interaction
   - common linked-list-level base class for node graph, pointer safety, and path traversal

5. **Level logic implementation**
   - one concrete class per concept
   - `initLevel()` / `setup()` for initial layout
   - `onTap()` / interaction handler for gameplay rules
   - level-specific success/failure and pedagogy updates

6. **UI overlay layer**
   - teaching panels with concept explanation
   - in-game HUD for health, score, combo, and instructional text
   - success/failure popups
   - mobile controls when touch is available

7. **Visual components**
   - array cells with visual states and animation
   - linked list nodes and pointer rendering
   - player avatar with movement and feedback
   - particle and background effects

8. **Audio and feedback**
   - music and sound effect manager
   - click/correct/wrong/level complete cues
   - optional haptics if target platform supports it

## Key Files for Reference

- `lib/main.dart`
- `lib/screens/main_selection_screen.dart`
- `lib/screens/array_menu_screen.dart`
- `lib/screens/linked_list_menu_screen.dart`
- `lib/screens/array_overlay.dart`
- `lib/screens/linked_list_screen.dart`
- `lib/game/array_dungeon_game.dart`
- `lib/game/linked_list_game.dart`
- `lib/game/levels/base_array_level.dart`
- `lib/game/levels/base_linked_list_level.dart`
- `lib/state/array_game_state.dart`
- `lib/state/linked_list_game_state.dart`
- `lib/utils/feedback_manager.dart`
- `lib/utils/responsive_utils.dart`

## Recommended Porting Strategy

- Start by recreating the menu/navigation flow and state model.
- Then build the core game loop and input handling.
- Implement one level first (`LevelIndexing` or `LinkedListLevel1`) to validate cell/node interaction patterns.
- Add shared visual components and feedback behavior.
- Finally, add the remaining concept levels and polish audio/animations.

---

This document is intended to give a complete high-level and technical summary of the project so the game can be recreated in another technology stack while preserving its gameplay structure, pedagogical progression, and visual/UX design.