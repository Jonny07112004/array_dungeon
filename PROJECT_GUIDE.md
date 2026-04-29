# Project Architecture Guide: Array Dungeon

This document explains the internal working of the `lib` folder and the architectural patterns used in this project. Use this as a reference for onboarding new developers.

## High-Level Architecture
The project follows a **State-Driven Game Design** pattern. The logical state is separated from the visual rendering, allowing for easy updates to pedagogy and game rules without touching complex graphics code.

```mermaid
graph TD
    A[main.dart] --> B[Provider Setup]
    B --> C[State Layer]
    C --> D[UI Layer]
    C --> E[Game Layer]
    
    subgraph "State Layer (lib/state)"
        C1[ArrayGameState]
        C2[LinkedListGameState]
    end
    
    subgraph "UI Layer (lib/screens)"
        D1[Menu Screens]
        D2[Game Overlays]
    end
    
    subgraph "Game Layer (lib/game)"
        E1[Flame Engine]
        E2[Components]
        E3[Levels]
    end
```

---

## Folder Structure Breakdown

### 1. `lib/state/`
**The Brain**: Contains `ChangeNotifier` classes that manage the logical data (the array values, the linked list graph, current score, mistakes, and star progression).
- **Key Files**: `array_game_state.dart`, `linked_list_game_state.dart`.
- **Rule**: Game logic and pedagogical text should live here. The game engine only *observes* this state.

### 2. `lib/game/`
**The Heart**: Contains the Flame engine implementation.
- `array_dungeon_game.dart` & `linked_list_game.dart`: Handle the game loop, input (keyboard/joystick), and switching between levels.
- **`lib/game/components/`**: Reusable visual building blocks.
    - `pixel_knight.dart`: The player character with movement logic and speech bubbles.
    - `array_cell.dart`: The visual block for an array element.
    - `linked_node_component.dart`: The "Spirit Chain" nodes and spectral threads.
    - `particle_system.dart`: Visual effects (sparkles, errors, confetti).

### 3. `lib/game/levels/`
**The Scenarios**: This is where individual educational levels are defined.
- **`base_array_level.dart` & `base_linked_list_level.dart`**: Abstract classes that handle shared boilerplate (proximity detection, building the board from state, player movement bounds).
- **Specific Levels**: (e.g., `linked_list_level_1.dart`) Inherit from the base and implement specific interaction logic (e.g., what happens when a node is tapped).

### 4. `lib/screens/`
**The Skin**: Standard Flutter widgets for menus, buttons, and HUD overlays.
- These screens use `Provider` to listen to the state and update the UI (like showing a "Level Complete" popup).

---

## Development Workflow: Adding a New Level

If you want to add a new educational scenario (e.g., "Level 6: Circular Linked List"):

1.  **Update State**: Add the level configuration and initialization logic to `LinkedListGameState`. Define the nodes and the target value.
2.  **Create Level Class**: Create `linked_list_level_6.dart` extending `BaseLinkedListLevel`. Implement the `onNodeTapped` logic for that specific task.
3.  **Register Level**: Add the new case to the `_loadLevel()` switch statement in `linked_list_game.dart`.
4.  **UI Updates**: The menu and progress tracking will update automatically because they are driven by the `totalLevels` and `levelInfo` in the state.

## Core Technologies
- **Flutter**: UI and app structure.
- **Flame**: 2D Game Engine for rendering and movement.
- **Provider**: State management to bridge Flutter UI and Flame Game.
- **Google Fonts**: Custom "Press Start 2P" pixel-art typography.
