import 'package:flame/components.dart';
import 'base_linked_list_level.dart';
import '../../state/linked_list_game_state.dart';
import '../components/linked_node_component.dart';
import '../components/array_cell.dart';

class LinkedListLevel5 extends BaseLinkedListLevel {
  LinkedListLevel5(super.gameState);

  final Map<String, bool> _reversedPointers = {};

  @override
  void initLevel() {
    if (gameState.isLevelComplete) {
      gameState.resetLevel();
    }
    _reversedPointers.clear();
    _rebuild();
  }

  void _rebuild() {
    // We override the base buildGraphFromState logic here to show the reversal process
    for (final node in nodes.values) {
      node.removeFromParent();
    }
    for (final ptr in pointers) {
      ptr.removeFromParent();
    }
    nodes.clear();
    pointers.clear();

    NodeModel? current = gameState.head;
    int index = 0;
    const double startX = -150;
    const double startY = 0;
    
    LinkedNodeComponent? prevComp;

    while (current != null) {
      final pos = Vector2(startX + (index * 110.0), startY + (index % 2 == 1 ? 15.0 : -15.0));
      final nodeComp = LinkedNodeComponent(
        id: current.id,
        value: current.value,
        position: pos,
        onTap: onNodeTapped,
        isHead: index == 0,
        state: _reversedPointers[current.id] == true ? CellState.correct : CellState.normal,
      );
      
      nodes[current.id] = nodeComp;
      add(nodeComp);

      if (prevComp != null) {
        final isReversed = _reversedPointers[current.id] == true;
        
        final ptr = NodePointerComponent(
          startNode: isReversed ? nodeComp : prevComp,
          endNode: isReversed ? prevComp : nodeComp,
          isProvisional: isReversed,
        );
        pointers.add(ptr);
        add(ptr);
      }

      prevComp = nodeComp;
      current = current.next;
      index++;
    }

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

    // Logic: Traverse sequentially and reverse pointers
    final nodeModel = gameState.findNode(nodeId);
    if (nodeModel == null) return;

    if (_reversedPointers[nodeId] == true) {
      knight.say("Already reversed!");
      return;
    }

    // Must reverse in order: 20 points back to 10, then 30 to 20, etc.
    String? expectedId;
    if (gameState.reversedCount == 0) {
      expectedId = 'node_2';
    } else if (gameState.reversedCount == 1) {
      expectedId = 'node_3';
    } else if (gameState.reversedCount == 2) {
      expectedId = 'node_4';
    }

    if (nodeId == expectedId) {
      _reversedPointers[nodeId] = true;
      gameState.reversedCount++;
      gameState.updatePedagogyText("Reversed! Progress: ${gameState.reversedCount}/3");
      onCorrectAnswer(nodeId, dialogue: "Pointer flipped!");
      _rebuild();

      if (gameState.reversedCount == 3) {
        Future.delayed(const Duration(seconds: 1), () {
          gameState.levelComplete();
          completeLevel();
        });
      }
    } else {
      onWrongAnswer(nodeId, dialogue: "Reverse them\nin order!");
      gameState.updatePedagogyText("Start from the beginning of the chain and reverse each link one by one.");
    }
  }
}
