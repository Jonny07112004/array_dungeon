import 'package:flutter/material.dart';

/// Phases of gameplay within a level
enum LevelPhase { teaching, playing, success, failed }

/// Tracks which array concept each level teaches
enum ArrayTopic {
  indexing,
  traversal,
  insertion,
  deletion,
  linearSearch,
  sorting,
  mergeSort,
  reversal,
}

/// Character mood drives knight animations
enum CharacterMood { idle, happy, thinking, hurt, celebrating }

class ArrayGameState extends ChangeNotifier {
  // --- Level Progression ---
  int currentLevel = 0; // 0-indexed (0 = Level 1)
  int totalLevels = 8;
  List<int> starsPerLevel = List.filled(8, 0); // 0-3 stars per level
  List<bool> unlockedLevels = [true, false, false, false, false, false, false, false];

  // --- Current Level State ---
  LevelPhase phase = LevelPhase.teaching;
  String pedagogyText = '';
  String conceptTitle = '';
  String conceptDescription = '';
  int score = 0;
  int moves = 0;
  int maxMoves = 0; // for star rating
  int mistakes = 0;

  // --- Health / Lives ---
  int health = 3;
  static const int maxHealth = 3;

  // --- Combo System ---
  int combo = 0;
  int maxCombo = 0;

  // --- Character ---
  CharacterMood characterMood = CharacterMood.idle;
  String characterDialogue = '';

  // --- Array Data ---
  List<int> arrayData = [];
  int? highlightedIndex;
  int? selectedIndex;
  int? targetValue;
  int comparisons = 0;
  int swaps = 0;

  // --- Computed ---
  int get totalStars => starsPerLevel.fold(0, (sum, s) => sum + s);
  int get maxTotalStars => totalLevels * 3;
  double get progressPercent => totalStars / maxTotalStars;

  // --- Level info ---
  static const List<Map<String, String>> levelInfo = [
    {
      'title': 'The Index Scroll',
      'topic': 'Array Indexing & Access',
      'icon': '📜',
      'desc': 'Arrays store elements at numbered positions called indices.\n'
          'The FIRST element is at index 0 (zero-based indexing).\n\n'
          'To access an element: arr[index]\n'
          'Example: arr[3] gives the 4th element.',
    },
    {
      'title': 'The Gem Collector',
      'topic': 'Array Traversal & Sum',
      'icon': '💎',
      'desc': 'Traversal means visiting every element one by one.\n'
          'We use a loop: for(i = 0; i < length; i++)\n\n'
          'A common pattern is accumulating a sum:\n'
          'sum = sum + arr[i]',
    },
    {
      'title': 'Make Room!',
      'topic': 'Array Insertion',
      'icon': '➕',
      'desc': 'To INSERT a value at index i:\n'
          '1. Shift all elements from i to end → RIGHT by 1\n'
          '2. Place the new value at index i\n'
          '3. Array length increases by 1\n\n'
          'Time complexity: O(n) due to shifting.',
    },
    {
      'title': 'Banish the Cursed Tile',
      'topic': 'Array Deletion',
      'icon': '💀',
      'desc': 'To DELETE the element at index i:\n'
          '1. Shift all elements from i+1 to end → LEFT by 1\n'
          '2. Array length decreases by 1\n\n'
          'Time complexity: O(n) due to shifting.\n'
          'Deleting the LAST element is O(1).',
    },
    {
      'title': 'Find the Rune',
      'topic': 'Linear Search',
      'icon': '🔍',
      'desc': 'Linear Search checks elements ONE BY ONE\n'
          'from index 0 to the end.\n\n'
          'Best case: found at index 0 → O(1)\n'
          'Worst case: found at last index → O(n)\n'
          'Average: O(n/2) ≈ O(n)',
    },
    {
      'title': 'Order in the Dungeon',
      'topic': 'Bubble Sort',
      'icon': '⚔️',
      'desc': 'Bubble Sort compares ADJACENT pairs:\n'
          'If arr[i] > arr[i+1], SWAP them.\n\n'
          'After each pass, the largest unsorted\n'
          'element "bubbles" to its correct position.\n'
          'Time complexity: O(n²)',
    },
    {
      'title': 'Divide & Conquer',
      'topic': 'Merge Sort',
      'icon': '🧩',
      'desc': 'Merge Sort DIVIDES the array in half,\n'
          'sorts each half, then MERGES them.\n\n'
          'To merge, compare the first elements of\n'
          'each half and pick the smaller one.\n'
          'Time complexity: O(n log n)',
    },
    {
      'title': 'Mirror Magic',
      'topic': 'Array Reversal',
      'icon': '🪞',
      'desc': 'To REVERSE an array in-place:\n'
          'Use two pointers: left=0, right=length-1\n'
          'SWAP arr[left] and arr[right]\n'
          'Move left++, right--\n'
          'Stop when left >= right\n\n'
          'Time: O(n/2) ≈ O(n), Space: O(1)',
    },
  ];

  // --- Methods ---

  void selectLevel(int level) {
    if (level < totalLevels && unlockedLevels[level]) {
      currentLevel = level;
      phase = LevelPhase.teaching;
      score = 0;
      moves = 0;
      mistakes = 0;
      comparisons = 0;
      swaps = 0;
      health = maxHealth;
      combo = 0;
      maxCombo = 0;
      characterMood = CharacterMood.idle;
      characterDialogue = '';
      highlightedIndex = null;
      selectedIndex = null;
      targetValue = null;
      final info = levelInfo[level];
      conceptTitle = info['title']!;
      conceptDescription = info['desc']!;
      pedagogyText = info['topic']!;
      notifyListeners();
    }
  }

  void startPlaying() {
    phase = LevelPhase.playing;
    characterMood = CharacterMood.idle;
    characterDialogue = "Let's do this!";
    notifyListeners();
  }

  void updatePedagogy(String text) {
    pedagogyText = text;
    notifyListeners();
  }

  void setCharacterDialogue(String text, {CharacterMood? mood}) {
    characterDialogue = text;
    if (mood != null) characterMood = mood;
    notifyListeners();
  }

  void setCharacterMood(CharacterMood mood) {
    characterMood = mood;
    notifyListeners();
  }

  void setArrayData(List<int> data) {
    arrayData = List.from(data);
    notifyListeners();
  }

  void incrementMoves() {
    moves++;
    notifyListeners();
  }

  void incrementMistakes() {
    mistakes++;
    notifyListeners();
  }

  /// Lose a heart. Returns true if game over (health = 0)
  bool loseHealth() {
    health--;
    combo = 0; // reset combo on mistake
    characterMood = CharacterMood.hurt;
    if (health <= 0) {
      health = 0;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  /// Increment combo and return multiplier
  int incrementCombo() {
    combo++;
    if (combo > maxCombo) maxCombo = combo;
    notifyListeners();
    return comboMultiplier;
  }

  int get comboMultiplier {
    if (combo >= 10) return 4;
    if (combo >= 5) return 3;
    if (combo >= 3) return 2;
    return 1;
  }

  void incrementComparisons() {
    comparisons++;
    notifyListeners();
  }

  void incrementSwaps() {
    swaps++;
    notifyListeners();
  }

  void addScore(int points) {
    score += points * comboMultiplier;
    notifyListeners();
  }

  void levelComplete() {
    phase = LevelPhase.success;
    characterMood = CharacterMood.celebrating;
    characterDialogue = "Victory! 🎉";

    // Calculate stars (3 = perfect, 2 = good, 1 = completed)
    int stars;
    if (mistakes == 0) {
      stars = 3;
    } else if (mistakes <= 2) {
      stars = 2;
    } else {
      stars = 1;
    }

    // Save best stars
    if (stars > starsPerLevel[currentLevel]) {
      starsPerLevel[currentLevel] = stars;
    }

    // Unlock next level
    if (currentLevel + 1 < totalLevels) {
      unlockedLevels[currentLevel + 1] = true;
    }

    notifyListeners();
  }

  void levelFailed() {
    phase = LevelPhase.failed;
    characterMood = CharacterMood.hurt;
    characterDialogue = "We'll get them next time...";
    notifyListeners();
  }

  void resetLevel() {
    phase = LevelPhase.teaching;
    score = 0;
    moves = 0;
    mistakes = 0;
    comparisons = 0;
    swaps = 0;
    health = maxHealth;
    combo = 0;
    maxCombo = 0;
    characterMood = CharacterMood.idle;
    characterDialogue = '';
    highlightedIndex = null;
    selectedIndex = null;
    targetValue = null;
    notifyListeners();
  }
}
