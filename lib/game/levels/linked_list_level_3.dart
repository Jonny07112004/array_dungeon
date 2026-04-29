import 'package:flame/components.dart';
import 'base_linked_list_level.dart';

class LinkedListLevel3 extends BaseLinkedListLevel {
  LinkedListLevel3(super.gameState);

  @override
  void initLevel() {
    if (gameState.isLevelComplete) {
      gameState.resetLevel();
    }
    
    buildGraphFromState();
    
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

    if (nodeId == 'node_3') {
      if (!gameState.hasKey) {
        gameState.hasKey = true;
        gameState.updatePedagogyText("You got the Key! Now use the 'prev' pointers to walk back to the Head (Node 10).");
        onCorrectAnswer(nodeId, dialogue: "Got the key!");
      } else {
        knight.say("Already got the key! Go back to Node 10.");
      }
    } else if (nodeId == 'node_1') {
      if (gameState.hasKey) {
        gameState.updatePedagogyText("You unlocked the Head Node using backward traversal!");
        onCorrectAnswer(nodeId, dialogue: "Unlocked!");
        Future.delayed(const Duration(seconds: 1), () {
          completeLevel();
          gameState.levelComplete();
        });
      } else {
        knight.say("It's locked. Go to Node 30 to find the key.");
      }
    } else if (nodeId == 'node_2') {
      knight.say(gameState.hasKey ? "Keep going back!" : "Keep going forward!");
    }
  }
}
