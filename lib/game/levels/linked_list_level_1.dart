import 'package:flame/components.dart';
import 'base_linked_list_level.dart';
import '../../state/linked_list_game_state.dart';

class LinkedListLevel1 extends BaseLinkedListLevel {
  LinkedListLevel1(super.gameState);

  @override
  void initLevel() {
    // Re-initialize state if restarting
    if (gameState.isLevelComplete) {
      gameState.resetLevel();
    }

    buildGraphFromState();
    
    // Put knight at head
    if (nodes.isNotEmpty && gameState.head != null) {
      final headPos = nodes[gameState.head!.id]?.position;
      if (headPos != null) {
        knight.position = headPos.clone() - Vector2(20, 20);
      }
    }
  }

  @override
  void onNodeTapped(String nodeId) {
    if (gameState.isLevelComplete) return;

    final nodeModel = _findNodeInState(nodeId);
    if (nodeModel == null) return;

    // Shortcut Imp Logic
    final lastNode = _findNodeInState(gameState.lastVisitedNodeId ?? '');
    
    if (nodeId == gameState.lastVisitedNodeId) {
      knight.say("I'm already here!");
      return;
    }

    if (lastNode?.next?.id == nodeId) {
      // Correct sequential traversal
      gameState.enterNode(nodeId);
      onCorrectAnswer(nodeId, dialogue: 'Found it! Value ${nodeModel.value}.');
      
      if (nodeModel.value == 30) {
        gameState.levelComplete();
        completeLevel();
      }
    } else {
      // Tried to skip!
      onWrongAnswer(nodeId, dialogue: 'A Shortcut Imp\ncaught me! 😈');
      gameState.enterNode(nodeId); // This triggers the failure text in state
      
      // Flash the imp effect (red screen shake handled by base)
      particles.spawnError(knight.position, count: 15);
      
      // Respawn at last visited
      Future.delayed(const Duration(milliseconds: 800), () {
        if (gameState.lastVisitedNodeId != null) {
          final lastPos = nodes[gameState.lastVisitedNodeId!]?.position;
          if (lastPos != null) {
            knight.position = lastPos.clone() - Vector2(20, 20);
          }
        }
      });
    }
  }

  // Helper to find the logic model from ID
  NodeModel? _findNodeInState(String id) {
    var current = gameState.head;
    while (current != null) {
      if (current.id == id) return current;
      current = current.next;
    }
    return null;
  }
}
