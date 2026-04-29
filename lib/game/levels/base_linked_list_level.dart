import 'package:flame/components.dart';
import '../components/array_cell.dart';
import '../components/linked_node_component.dart';
import '../components/dungeon_background.dart';
import '../components/pixel_knight.dart';
import '../components/particle_system.dart';
import '../linked_list_game.dart';
import '../../state/linked_list_game_state.dart';
import '../../utils/feedback_manager.dart';

abstract class BaseLinkedListLevel extends Component with HasGameReference {
  final LinkedListGameState gameState;
  final Map<String, LinkedNodeComponent> nodes = {};
  final List<NodePointerComponent> pointers = [];
  
  // Shared components
  late PixelKnight knight;
  late ParticleSystem particles;
  final FeedbackManager feedback = FeedbackManager();

  // Traversal mechanics
  bool _isFalling = false;
  Vector2? _respawnPosition;

  // Proximity interaction
  String? _nearestNodeId;
  static const double interactRadius = 30.0;
  String? _lastHighlightedProximity;

  BaseLinkedListLevel(this.gameState);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Theming: reuse Array Dungeon assets
    add(DungeonBackground());
    
    particles = ParticleSystem();
    add(particles);

    // Player character
    knight = PixelKnight(position: Vector2(-150, 0));
    knight.playerControlled = true;
    add(knight);

    initLevel();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (knight.playerControlled && !gameState.isLevelComplete && !_isFalling) {
      _updateProximity();
      _checkSafeGround();

      if (knight.isWalking && knight.inputDirection.length > 0.1) {
        particles.spawnDust(
          knight.position + Vector2(knight.width / 2, knight.height),
          count: 1,
        );
      }
    }
  }

  void _checkSafeGround() {
    if (nodes.isEmpty) return;

    final knightCenter = knight.center;
    bool isOnSafeGround = false;

    // Check if on a node
    for (final node in nodes.values) {
      if ((knightCenter - node.position).length <= 30) {
        isOnSafeGround = true;
        _respawnPosition = node.position.clone() - Vector2(knight.width/2, knight.height/2);
        break;
      }
    }

    // Check if on a pointer line
    if (!isOnSafeGround) {
      for (final ptr in pointers) {
        if (ptr.isBroken) continue;
        final dist = _distanceToLineSegment(knightCenter, ptr.startNode.position, ptr.endNode.position);
        if (dist <= 15) { // 15 pixels tolerance
          isOnSafeGround = true;
          break;
        }
      }
    }

    if (!isOnSafeGround) {
      _triggerFall();
    }
  }

  double _distanceToLineSegment(Vector2 p, Vector2 a, Vector2 b) {
    final l2 = a.distanceToSquared(b);
    if (l2 == 0) return p.distanceTo(a);
    var t = ((p.x - a.x) * (b.x - a.x) + (p.y - a.y) * (b.y - a.y)) / l2;
    t = t.clamp(0.0, 1.0);
    final projection = Vector2(a.x + t * (b.x - a.x), a.y + t * (b.y - a.y));
    return p.distanceTo(projection);
  }

  void _triggerFall() {
    _isFalling = true;
    knight.playerControlled = false;
    knight.hurt(); // Or a custom fall animation if added
    
    // Screen shake
    final game = findGame();
    if (game is LinkedListGame) {
      game.screenShake(intensity: 3, duration: 0.3);
    }

    gameState.updatePedagogyText("You stepped off the path! In a Linked List, you must follow the pointers.");
    gameState.incrementMistakes();
    feedback.wrongFeedback();

    Future.delayed(const Duration(seconds: 1), () {
      if (_respawnPosition != null) {
        knight.position = _respawnPosition!;
      } else if (nodes.isNotEmpty && gameState.head != null) {
        knight.position = nodes[gameState.head!.id]!.position.clone() - Vector2(20, 20);
      }
      _isFalling = false;
      knight.playerControlled = true;
      gameState.updatePedagogyText(gameState.currentObjectiveText());
    });
  }

  void _updateProximity() {
    final knightCenter = knight.center;
    double minDist = double.infinity;
    String? nearest;

    for (final entry in nodes.entries) {
      final nodeCenter = entry.value.position; // Since Anchor is center
      final dist = (knightCenter - nodeCenter).length;
      if (dist < minDist) {
        minDist = dist;
        nearest = entry.key;
      }
    }

    if (minDist <= interactRadius && nearest != null) {
      _nearestNodeId = nearest;
    } else {
      _nearestNodeId = null;
    }

    if (_lastHighlightedProximity != _nearestNodeId) {
      // Remove old highlight
      if (_lastHighlightedProximity != null && nodes.containsKey(_lastHighlightedProximity)) {
        final oldNode = nodes[_lastHighlightedProximity]!;
        if (oldNode.label == '▶') {
          // Keep it correct/wrong if it already was, otherwise return to normal
          oldNode.label = null;
        }
      }

      // Add new highlight
      if (_nearestNodeId != null) {
        final newNode = nodes[_nearestNodeId]!;
        newNode.label ??= '▶';
      }

      _lastHighlightedProximity = _nearestNodeId;
    }
  }

  void interactWithNearestNode() {
    if (gameState.isLevelComplete) return;
    if (_nearestNodeId == null) {
      knight.say('Get closer to\na node first!', duration: 1.5);
      return;
    }
    
    final id = _nearestNodeId!;
    if (nodes[id]?.label == '▶') {
      nodes[id]?.label = null;
    }
    onNodeTapped(id);
  }

  /// Override to build the specific linked list graph
  void initLevel();

  /// Override to handle player interacting with a node
  void onNodeTapped(String nodeId);

  /// Helper to create the visual graph from the state
  void buildGraphFromState() {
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
    final visited = <String>{};
    const double startX = -100;
    const double startY = 0;
    
    LinkedNodeComponent? prevComp;

    while (current != null && visited.add(current.id)) {
      final pos = Vector2(startX + (index * 120.0), startY + (index % 2 == 1 ? 20.0 : -20.0));
      
      CellState nodeState = CellState.normal;
      if (gameState.currentLevel == 1 && current.id == gameState.selectedNodeId) {
        nodeState = CellState.selected;
      } else if (gameState.currentLevel == 3) {
        if (current.id == gameState.nodeToDeleteId) {
          nodeState = CellState.wrong;
        } else if (gameState.deletionConnected && current.id == 'node_1') {
          nodeState = CellState.correct;
        }
      } else if (gameState.currentLevel == 4) {
        if (current.id == gameState.selectedNodeId) {
          nodeState = CellState.selected;
        }
      }
      
      final nodeComp = LinkedNodeComponent(
        id: current.id,
        value: current.value,
        position: pos,
        onTap: onNodeTapped,
        state: nodeState,
        isHead: index == 0,
      );
      
      nodes[current.id] = nodeComp;
      add(nodeComp);

      if (prevComp != null) {
        bool isBidirectional = current.prev != null && current.prev!.id == prevComp.id;
        bool isBroken = false;
        bool isProvisional = false;

        if (gameState.currentLevel == 1) {
          isBroken = gameState.pointerBroken && 
                    gameState.selectedNodeId == 'node_1' && 
                    prevComp.id == 'node_1' && 
                    current.id == gameState.insertionTail?.id;
        } else if (gameState.currentLevel == 3) {
          // Deletion: 10 -> 20 pointer is broken if we are bypassing
          if (prevComp.id == 'node_1' && current.id == 'node_2' && gameState.deletionConnected) {
            isBroken = true;
          }
        }

        final ptr = NodePointerComponent(
          startNode: prevComp, 
          endNode: nodeComp,
          isBidirectional: isBidirectional,
          isBroken: isBroken,
          isProvisional: isProvisional,
        );
        pointers.add(ptr);
        add(ptr);
      }

      prevComp = nodeComp;
      current = current.next;
      index++;
    }

    // Special cases for Level 2 (Floating Node)
    final tail = gameState.insertionTail;
    if (gameState.currentLevel == 1 && tail != null && !nodes.containsKey(tail.id)) {
      final tailPos = Vector2(startX + (index * 120.0), startY + (index % 2 == 1 ? 20.0 : -20.0));
      final tailComp = LinkedNodeComponent(
        id: tail.id,
        value: tail.value,
        position: tailPos,
        onTap: onNodeTapped,
        state: gameState.selectedNodeId == 'node_2' ? CellState.highlighted : CellState.normal,
      );

      nodes[tail.id] = tailComp;
      add(tailComp);

      final node20Comp = nodes['node_2'];
      if (gameState.selectedNodeId == 'node_2' && node20Comp != null) {
        final ptr = NodePointerComponent(
          startNode: node20Comp,
          endNode: tailComp,
          isProvisional: true,
        );
        pointers.add(ptr);
        add(ptr);
      }
    }

    // Level 4 Special: Provisional link from 10 to 30
    if (gameState.currentLevel == 3 && gameState.deletionConnected) {
      final node1 = nodes['node_1'];
      final node3 = nodes['node_3'];
      if (node1 != null && node3 != null) {
        final ptr = NodePointerComponent(
          startNode: node1,
          endNode: node3,
          isProvisional: true,
        );
        pointers.add(ptr);
        add(ptr);
      }
    }

    if (gameState.currentLevel == 1 && gameState.floatingNode != null) {
      final fNode = gameState.floatingNode!;
      final fPos = Vector2(startX + 60.0, startY + 80.0);
      
      final fNodeComp = LinkedNodeComponent(
        id: fNode.id,
        value: fNode.value,
        position: fPos,
        onTap: onNodeTapped,
        state: gameState.pointerBroken ? CellState.inserting : CellState.normal,
      );
      
      nodes[fNode.id] = fNodeComp;
      add(fNodeComp);

      if (gameState.head != null && gameState.selectedNodeId == 'node_1') {
        final startComp = nodes[gameState.head!.id];
        if (startComp != null) {
          final ptr1 = NodePointerComponent(
            startNode: startComp, 
            endNode: fNodeComp,
            isProvisional: true,
          );
          pointers.add(ptr1);
          add(ptr1);
        }
      }
    }
  }

  void onCorrectAnswer(String nodeId, {String? dialogue}) {
    nodes[nodeId]?.state = CellState.correct; // Needs import 'components/array_cell.dart' in linked_node_component
    knight.celebrate();
    knight.say(dialogue ?? 'Correct! ✓', duration: 2.0);
    if (nodes[nodeId] != null) {
      particles.spawnSparkles(nodes[nodeId]!.position);
    }
    feedback.correctFeedback();
  }

  void onWrongAnswer(String nodeId, {String? dialogue}) {
    nodes[nodeId]?.state = CellState.wrong;
    nodes[nodeId]?.shake();
    knight.hurt();
    knight.say(dialogue ?? 'Ouch! Try again...', duration: 2.0);
    if (nodes[nodeId] != null) {
      particles.spawnError(nodes[nodeId]!.position);
    }
    feedback.wrongFeedback();
    gameState.incrementMistakes();
  }

  void completeLevel() {
    knight.celebrate();
    knight.say('Victory! 🎉', duration: 4.0);
    particles.spawnConfetti();
    feedback.levelCompleteFeedback();
  }
}
