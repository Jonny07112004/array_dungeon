import 'package:flame/components.dart';
import 'base_linked_list_level.dart';
import '../components/array_cell.dart';

class LinkedListLevel4 extends BaseLinkedListLevel {
  LinkedListLevel4(super.gameState);

  @override
  void initLevel() {
    if (gameState.isLevelComplete) {
      gameState.resetLevel();
    }
    _rebuild();
  }

  void _rebuild() {
    buildGraphFromState();
    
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
      if (!gameState.deletionConnected) {
        gameState.deletionConnected = true;
        gameState.updatePedagogyText("Node 10 now points directly to Node 30. Now tap Node 20 to banish it!");
        _rebuild();
        onCorrectAnswer(nodeId, dialogue: "Bypass established!");
      } else {
        knight.say("Bypass already set.");
      }
    } else if (nodeId == 'node_2') {
      if (gameState.deletionConnected) {
        onCorrectAnswer(nodeId, dialogue: "Banished!");
        gameState.updatePedagogyText("Success! You deleted the corrupted node from the Spirit Chain.");
        
        // Visual removal
        nodes[nodeId]?.state = CellState.eliminated;
        particles.spawnError(nodes[nodeId]!.position, count: 20);
        
        Future.delayed(const Duration(seconds: 1), () {
          gameState.levelComplete();
          completeLevel();
        });
      } else {
        onWrongAnswer(nodeId, dialogue: "The pointers still\nlead here!");
        gameState.updatePedagogyText("You can't delete a node while pointers are still directed to it! Bypassing it first is safer.");
      }
    } else if (nodeId == 'node_3') {
      knight.say("This node is healthy.");
    }
  }
}
