import 'package:flame/components.dart';
import 'base_linked_list_level.dart';

class LinkedListLevel2 extends BaseLinkedListLevel {
  LinkedListLevel2(super.gameState);

  @override
  void initLevel() {
    if (gameState.isLevelComplete) {
      gameState.resetLevel();
    }
    _rebuild();
  }

  void _rebuild() {
    buildGraphFromState();
    
    // Put knight at head if starting
    if (knight.position.x == -150 && nodes.isNotEmpty && gameState.head != null) {
      final headPos = nodes[gameState.head!.id]?.position;
      if (headPos != null) {
        knight.position = headPos.clone() - Vector2(20, 20);
      }
    }
  }

  @override
  void onNodeTapped(String nodeId) {
    if (gameState.isLevelComplete) return;

    if (nodeId == 'node_1') {
      if (!gameState.pointerBroken) {
        gameState.pointerBroken = true;
        gameState.selectedNodeId = 'node_1';
        gameState.updatePedagogyText("Pointer broken! Now go to Node 20 to connect Node 10 to it.");
        _rebuild();
        onCorrectAnswer(nodeId, dialogue: "Pointer detached!");
      } else {
        knight.say("Pointer already broken.");
      }
    } else if (nodeId == 'node_2') {
      if (gameState.selectedNodeId == 'node_1') {
        final node20 = gameState.floatingNode;
        if (node20 == null || gameState.head == null) return;

        node20.next = null;
        gameState.head!.next = node20;
        gameState.selectedNodeId = 'node_2';
        gameState.floatingNode = null;
        gameState.updatePedagogyText("Node 10 now points to Node 20. Now connect Node 20 to Node 30!");
        _rebuild();
        onCorrectAnswer(nodeId, dialogue: "Connected!");
      } else {
        onWrongAnswer(nodeId, dialogue: "A Shortcut Imp\ncaught me! 😈");
        gameState.updatePedagogyText("You can't reach Node 20 yet! You must break the existing pointer from Node 10 first.");
        particles.spawnError(knight.position, count: 12);
      }
    } else if (nodeId == 'node_3') {
      if (gameState.selectedNodeId == 'node_2') {
        final node20 = gameState.findNode('node_2');
        final node30 = gameState.insertionTail ?? gameState.findNode('node_3');
        if (node20 == null || node30 == null) return;

        node20.next = node30;
        gameState.insertionTail = null;
        gameState.pointerBroken = false;
        gameState.selectedNodeId = 'node_3';
        
        gameState.updatePedagogyText("Success! You inserted Node 20 into the Linked List.");
        _rebuild();
        onCorrectAnswer(nodeId, dialogue: "Insertion complete!");
        
        Future.delayed(const Duration(seconds: 1), () {
          completeLevel();
          gameState.levelComplete();
        });
      } else {
        onWrongAnswer(nodeId, dialogue: "A Shortcut Imp\ncaught me! 😈");
        gameState.updatePedagogyText("The tail (30) is currently disconnected! Connect Node 20 to it to complete the chain.");
        particles.spawnError(knight.position, count: 12);
      }
    }
  }
}
