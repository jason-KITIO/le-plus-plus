import 'dart:math';
import 'game_card.dart';

class GamePlayer {
  final String id;
  final String name;
  final bool isAI;
  List<GameCard> hand = [];
  List<GameCard> capturedCards = [];
  int score = 0;
  int scopas = 0;

  GamePlayer({required this.id, required this.name, this.isAI = false});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'isAI': isAI,
      'hand': hand.map((c) => c.toMap()).toList(),
      'capturedCards': capturedCards.map((c) => c.toMap()).toList(),
      'score': score,
      'scopas': scopas,
    };
  }

  factory GamePlayer.fromMap(Map<String, dynamic> map) {
    var player = GamePlayer(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      isAI: map['isAI'] ?? false,
    );
    player.hand = (map['hand'] as List? ?? []).map((c) => GameCard.fromMap(c)).toList();
    player.capturedCards = (map['capturedCards'] as List? ?? []).map((c) => GameCard.fromMap(c)).toList();
    player.score = map['score'] ?? 0;
    player.scopas = map['scopas'] ?? 0;
    return player;
  }
}

class GameState {
  List<GameCard> deck = [];
  List<CardStack> tableStacks = [];
  List<GamePlayer> players = [];
  int currentPlayerIndex = 0;
  int startingPlayerIndex = 0;
  int currentManche = 1;
  int maxManches = 10;
  int? lastCapturerIndex;
  bool isGameOver = false;
  Map<String, dynamic>? _lastState;

  bool get canUndo => _lastState != null;

  GameState();

  void _saveLastState() {
    _lastState = toMap();
  }

  void undo() {
    if (_lastState != null) {
      _restoreFromMap(_lastState!);
      _lastState = null;
    }
  }

  void _restoreFromMap(Map<String, dynamic> map) {
    deck = (map['deck'] as List? ?? []).map((c) => GameCard.fromMap(c)).toList();
    tableStacks = (map['tableStacks'] as List? ?? []).map((s) => CardStack.fromMap(s)).toList();
    players = (map['players'] as List? ?? []).map((p) => GamePlayer.fromMap(p)).toList();
    currentPlayerIndex = map['currentPlayerIndex'] ?? 0;
    startingPlayerIndex = map['startingPlayerIndex'] ?? 0;
    currentManche = map['currentManche'] ?? 1;
    maxManches = map['maxManches'] ?? 10;
    lastCapturerIndex = map['lastCapturerIndex'];
    isGameOver = map['isGameOver'] ?? false;
  }

  void initializeGame(int playerCount, String difficulty) {
    players = [GamePlayer(id: 'player_0', name: 'Vous')];
    for (int i = 1; i < playerCount; i++) {
      players.add(GamePlayer(id: 'player_$i', name: 'IA $i', isAI: true));
    }

    _setupMancheConfig(playerCount);
    _startNewManche(isGameStart: true);
  }

  void initializeMultiplayerGame(List<String> playerIds, List<String> playerNames) {
    players = [];
    for (int i = 0; i < playerIds.length; i++) {
      players.add(GamePlayer(id: playerIds[i], name: playerNames[i], isAI: false));
    }

    _setupMancheConfig(players.length);
    _startNewManche(isGameStart: true);
  }

  void _setupMancheConfig(int playerCount) {
    if (playerCount == 2) maxManches = 10;
    else if (playerCount == 3) maxManches = 7;
    else if (playerCount == 4) maxManches = 5;
  }

  void _startNewManche({bool isGameStart = false}) {
    deck = _generate108Deck();
    deck.shuffle();

    for (var player in players) {
      player.hand = deck.sublist(0, 5);
      deck.removeRange(0, 5);
    }

    // Les 8 cartes au milieu ne sont qu'au départ du jeu (première manche)
    if (isGameStart) {
      int tableCount = (players.length == 3) ? 3 : 8;
      List<GameCard> initialTable = deck.sublist(0, tableCount);
      deck.removeRange(0, tableCount);
      
      tableStacks = initialTable.map((c) => CardStack(
        id: DateTime.now().microsecondsSinceEpoch.toString() + c.id,
        cards: [c]
      )).toList();
    } else {
      // Pour les manches suivantes, la table est vide au départ
      tableStacks = [];
    }

    currentPlayerIndex = startingPlayerIndex;
    lastCapturerIndex = null;
  }

  List<GameCard> _generate108Deck() {
    List<GameCard> newDeck = [];
    int idCounter = 0;
    for (int n = 1; n <= 18; n++) {
      for (int p = 1; p <= 3; p++) {
        newDeck.add(GameCard(number: n, points: p, id: 'c_${idCounter++}'));
        newDeck.add(GameCard(number: n, points: p, id: 'c_${idCounter++}'));
      }
    }
    return newDeck;
  }

  // Version mise à jour pour permettre la sélection manuelle des cibles
  void playCard(GamePlayer player, GameCard handCard, {List<String>? selectedStackIds}) {
    if (players[currentPlayerIndex].id != player.id) return;
    _saveLastState();

    if (selectedStackIds != null && selectedStackIds.isNotEmpty) {
      List<CardStack> targets = tableStacks.where((s) => selectedStackIds.contains(s.id)).toList();
      int totalTargetValue = targets.fold(0, (sum, s) => sum + s.totalValue);

      if (totalTargetValue == handCard.number) {
        _executeCapture(player, handCard, targets);
      } else {
        // Si la somme ne correspond pas, on ignore l'action ou on drop
        _executeDrop(player, handCard);
      }
    } else {
      // Comportement par défaut si aucune cible n'est sélectionnée (ex: IA ou tap simple)
      _autoPlayCard(player, handCard);
    }

    _endTurn();
  }

  void _autoPlayCard(GamePlayer player, GameCard handCard) {
    CardStack? singleMatch;
    for (var stack in tableStacks) {
      if (stack.totalValue == handCard.number) {
        singleMatch = stack;
        break; 
      }
    }

    if (singleMatch != null) {
      _executeCapture(player, handCard, [singleMatch]);
    } else {
      List<CardStack>? sumMatch = _findSumMatch(handCard.number);
      if (sumMatch != null) {
        _executeCapture(player, handCard, sumMatch);
      } else {
        _executeDrop(player, handCard);
      }
    }
  }

  // Permet d'additionner des cartes sur la table sans capturer
  bool addToStack(GamePlayer player, GameCard handCard, String targetStackId) {
    if (players[currentPlayerIndex].id != player.id) return false;
    _saveLastState();

    int stackIdx = tableStacks.indexWhere((s) => s.id == targetStackId);
    if (stackIdx != -1) {
      // La somme de la pile ne doit jamais excéder 18
      if (tableStacks[stackIdx].totalValue + handCard.number <= 18) {
        player.hand.removeWhere((c) => c.id == handCard.id);
        
        // Mise à jour de la pile avec la nouvelle carte et changement de propriétaire
        List<GameCard> newCards = List.from(tableStacks[stackIdx].cards)..add(handCard);
        tableStacks[stackIdx] = tableStacks[stackIdx].copyWith(
          cards: newCards,
          ownerId: player.id,
        );
        
        _endTurn();
        return true;
      }
    }
    return false;
  }

  void _executeCapture(GamePlayer player, GameCard handCard, List<CardStack> targets) {
    player.hand.removeWhere((c) => c.id == handCard.id);
    player.capturedCards.add(handCard);
    
    for (var stack in targets) {
      player.capturedCards.addAll(stack.cards);
      tableStacks.removeWhere((s) => s.id == stack.id);
    }

    lastCapturerIndex = players.indexOf(player);

    if (tableStacks.isEmpty && !isGameOver) {
      player.scopas++;
      player.score += 1;
    }
  }

  void _executeDrop(GamePlayer player, GameCard handCard) {
    player.hand.removeWhere((c) => c.id == handCard.id);
    tableStacks.add(CardStack(
      id: DateTime.now().microsecondsSinceEpoch.toString() + handCard.id,
      cards: [handCard]
    ));
  }

  List<CardStack>? _findSumMatch(int target) {
    return _findCombination(tableStacks, target, 0);
  }

  List<CardStack>? _findCombination(List<CardStack> stacks, int target, int startIndex) {
    if (target == 0) return [];
    if (startIndex >= stacks.length || target < 0) return null;

    var result = _findCombination(stacks, target - stacks[startIndex].totalValue, startIndex + 1);
    if (result != null) {
      return [stacks[startIndex], ...result];
    }

    return _findCombination(stacks, target, startIndex + 1);
  }

  void _endTurn() {
    currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
    
    if (players.every((p) => p.hand.isEmpty)) {
      if (deck.isEmpty) {
        _finishManche();
      } else {
        // On redistribue des cartes si le deck n'est pas vide
        for (var player in players) {
          player.hand = deck.sublist(0, 5);
          deck.removeRange(0, 5);
        }
      }
    }
  }

  void _finishManche() {
    // Règle spéciale : Celui qui a créé/bloqué une pile et ne l'a pas ramassée
    // subit une pénalité (les points de la pile lui sont retirés).
    for (var stack in tableStacks) {
      if (stack.ownerId != null) {
        int playerIdx = players.indexWhere((p) => p.id == stack.ownerId);
        if (playerIdx != -1) {
          // On retire les points de la pile du score du joueur
          players[playerIdx].score -= stack.totalPoints;
        }
      }
    }

    // Le reste des cartes va au dernier ravisseur (comportement standard)
    if (lastCapturerIndex != null && tableStacks.isNotEmpty) {
      for (var stack in tableStacks) {
        players[lastCapturerIndex!].capturedCards.addAll(stack.cards);
      }
      tableStacks.clear();
    }

    for (var player in players) {
      player.score += player.capturedCards.fold(0, (sum, c) => sum + c.points);
      player.capturedCards.clear();
    }

    if (currentManche < maxManches) {
      currentManche++;
      startingPlayerIndex = (startingPlayerIndex + 1) % players.length;
      _startNewManche(isGameStart: false);
    } else {
      isGameOver = true;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'deck': deck.map((c) => c.toMap()).toList(),
      'tableStacks': tableStacks.map((s) => s.toMap()).toList(),
      'players': players.map((p) => p.toMap()).toList(),
      'currentPlayerIndex': currentPlayerIndex,
      'startingPlayerIndex': startingPlayerIndex,
      'currentManche': currentManche,
      'maxManches': maxManches,
      'lastCapturerIndex': lastCapturerIndex,
      'isGameOver': isGameOver,
    };
  }

  factory GameState.fromMap(Map<String, dynamic> map) {
    var state = GameState();
    state.deck = (map['deck'] as List? ?? []).map((c) => GameCard.fromMap(c)).toList();
    state.tableStacks = (map['tableStacks'] as List? ?? []).map((s) => CardStack.fromMap(s)).toList();
    state.players = (map['players'] as List? ?? []).map((p) => GamePlayer.fromMap(p)).toList();
    state.currentPlayerIndex = map['currentPlayerIndex'] ?? 0;
    state.startingPlayerIndex = map['startingPlayerIndex'] ?? 0;
    state.currentManche = map['currentManche'] ?? 1;
    state.maxManches = map['maxManches'] ?? 10;
    state.lastCapturerIndex = map['lastCapturerIndex'];
    state.isGameOver = map['isGameOver'] ?? false;
    return state;
  }
}
