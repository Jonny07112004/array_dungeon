import 'package:flutter/material.dart';

class NodeModel {
  final String id;
  int value;
  NodeModel? next;
  NodeModel? prev;

  NodeModel({required this.id, required this.value, this.next, this.prev});
}

class LinkedListGameState extends ChangeNotifier {
  NodeModel? head;
  String pedagogyText = "Welcome to The Spirit Chain.";
  int mistakes = 0;
  int score = 0;
  bool isLevelComplete = false;

  int currentLevel = 0;
  int totalLevels = 5;
  List<bool> unlockedLevels = [true, false, false, false, false];
  List<int> starsPerLevel = [0, 0, 0, 0, 0];

  // Specific to Level 1 (Shortcut Imp)
  String? lastVisitedNodeId;
  bool impCaught = false;

  // Specific to Level 2 (Insertion)
  NodeModel? floatingNode;
  NodeModel? insertionTail;
  bool pointerBroken = false;
  String? selectedNodeId;

  // Specific to Level 3 (Doubly Linked)
  bool hasKey = false;

  // Specific to Level 4 (Deletion)
  String? nodeToDeleteId;
  bool deletionConnected = false;

  // Specific to Level 5 (Reversal)
  int reversedCount = 0;

  LinkedListGameState() {
    _initLevel1();
  }

  static const List<Map<String, String>> levelInfo = [
    {
      'title': 'The Spirit Walk',
      'topic': 'Traversal',
      'icon': '▶',
    },
    {
      'title': 'The Missing Link',
      'topic': 'Insertion',
      'icon': '+',
    },
    {
      'title': 'The Mirror Path',
      'topic': 'Doubly Linked',
      'icon': '↔',
    },
    {
      'title': 'The Broken Bond',
      'topic': 'Deletion',
      'icon': '×',
    },
    {
      'title': 'The Retracing',
      'topic': 'Reversal',
      'icon': '↺',
    },
  ];

  int get totalStars => starsPerLevel.fold(0, (sum, stars) => sum + stars);
  int get maxTotalStars => totalLevels * 3;

  void selectLevel(int index) {
    if (index >= 0 && index < totalLevels && unlockedLevels[index]) {
      currentLevel = index;
      resetLevel();
    }
  }

  void resetLevel() {
    switch (currentLevel) {
      case 0: _initLevel1(); break;
      case 1: _initLevel2(); break;
      case 2: _initLevel3(); break;
      case 3: _initLevel4(); break;
      case 4: _initLevel5(); break;
      default: _initLevel1();
    }
  }

  void _initLevel1() {
    final node3 = NodeModel(id: 'node_3', value: 30);
    final node2 = NodeModel(id: 'node_2', value: 20, next: node3);
    final node1 = NodeModel(id: 'node_1', value: 10, next: node2);
    head = node1;
    _resetSpecifics();
    lastVisitedNodeId = 'node_1';
    pedagogyText = "Traverse the chain to find Node 30.\nIn a Linked List, you MUST follow the pointers!";
    _resetCommon();
  }

  void _initLevel2() {
    final node3 = NodeModel(id: 'node_3', value: 30);
    final node1 = NodeModel(id: 'node_1', value: 10, next: node3);
    head = node1;
    _resetSpecifics();
    floatingNode = NodeModel(id: 'node_2', value: 20);
    insertionTail = node3;
    pedagogyText = "Insert 20 between 10 and 30.\nBreak the pointer from 10 first.";
    _resetCommon();
  }

  void _initLevel3() {
    final node1 = NodeModel(id: 'node_1', value: 10);
    final node2 = NodeModel(id: 'node_2', value: 20);
    final node3 = NodeModel(id: 'node_3', value: 30);
    node1.next = node2;
    node2.prev = node1;
    node2.next = node3;
    node3.prev = node2;
    head = node1;
    _resetSpecifics();
    pedagogyText = "Go forward to the Tail (30) for the key,\nthen go backward to the Head (10).";
    _resetCommon();
  }

  void _initLevel4() {
    // 10 -> 20 -> 30. Delete 20.
    final node3 = NodeModel(id: 'node_3', value: 30);
    final node2 = NodeModel(id: 'node_2', value: 20, next: node3);
    final node1 = NodeModel(id: 'node_1', value: 10, next: node2);
    head = node1;
    _resetSpecifics();
    nodeToDeleteId = 'node_2';
    pedagogyText = "Node 20 is corrupted! Connect 10 directly to 30 to bypass it.";
    _resetCommon();
  }

  void _initLevel5() {
    // 10 -> 20 -> 30 -> 40. Reverse it.
    final node4 = NodeModel(id: 'node_4', value: 40);
    final node3 = NodeModel(id: 'node_3', value: 30, next: node4);
    final node2 = NodeModel(id: 'node_2', value: 20, next: node3);
    final node1 = NodeModel(id: 'node_1', value: 10, next: node2);
    head = node1;
    _resetSpecifics();
    pedagogyText = "Reverse the Spirit Chain!\nPoint each node to its predecessor.";
    _resetCommon();
  }

  void _resetSpecifics() {
    floatingNode = null;
    insertionTail = null;
    pointerBroken = false;
    selectedNodeId = null;
    hasKey = false;
    lastVisitedNodeId = null;
    impCaught = false;
    nodeToDeleteId = null;
    deletionConnected = false;
    reversedCount = 0;
  }

  void _resetCommon() {
    mistakes = 0;
    score = 0;
    isLevelComplete = false;
    notifyListeners();
  }

  void updatePedagogyText(String text) {
    pedagogyText = text;
    notifyListeners();
  }

  void incrementMistakes() {
    mistakes++;
    notifyListeners();
  }

  NodeModel? findNode(String id) {
    final visited = <String>{};
    var current = head;
    while (current != null && visited.add(current.id)) {
      if (current.id == id) return current;
      current = current.next;
    }
    if (floatingNode?.id == id) return floatingNode;
    if (insertionTail?.id == id) return insertionTail;
    return null;
  }

  String currentObjectiveText() {
    switch (currentLevel) {
      case 0:
        return "Find Node 30 by following the pointers.";
      case 1:
        if (!pointerBroken) return "Break the pointer from 10 first.";
        if (selectedNodeId == 'node_1') return "Connect Node 10 to Node 20.";
        if (selectedNodeId == 'node_2') return "Connect Node 20 to Node 30.";
        return "Insert 20 between 10 and 30.";
      case 2:
        return hasKey
            ? "Walk back to the Head (10)."
            : "Go to the Tail (30) for the key.";
      case 3:
        return deletionConnected 
            ? "Node 10 is connected to 30. Now banish Node 20!"
            : "Connect Node 10 directly to Node 30.";
      case 4:
        return "Reverse all pointers. Progress: $reversedCount/3";
      default:
        return "Welcome to The Spirit Chain.";
    }
  }

  void enterNode(String id) {
    if (currentLevel == 0) {
      final node = findNode(id);
      final last = findNode(lastVisitedNodeId ?? '');
      
      if (id == lastVisitedNodeId) return;

      if (last?.next?.id == id) {
        lastVisitedNodeId = id;
        pedagogyText = "Correct path! This is ${node?.value ?? ''}.";
      } else {
        impCaught = true;
        pedagogyText = "A Shortcut Imp caught you! You must follow the pointers.";
        incrementMistakes();
      }
    } else {
      if (id == 'node_3' && currentLevel == 0) {
        pedagogyText = "Success! You found the target node.";
      }
    }
    notifyListeners();
  }

  void levelComplete() {
    if (isLevelComplete) return;

    isLevelComplete = true;
    score += max(100 - (mistakes * 10), 10);

    int earnedStars = 3;
    if (mistakes > 0) earnedStars = 2;
    if (mistakes > 2) earnedStars = 1;

    if (earnedStars > starsPerLevel[currentLevel]) {
      starsPerLevel[currentLevel] = earnedStars;
    }

    if (currentLevel + 1 < totalLevels) {
      unlockedLevels[currentLevel + 1] = true;
    }
    notifyListeners();
  }
}

int max(int a, int b) => a > b ? a : b;
