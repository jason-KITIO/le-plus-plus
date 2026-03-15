import 'dart:math';
import 'game_card.dart';

class GamePlayer {
  final String id;
  final String name;
  final bool isAI;
  List<GameCard> hand = [];
  List<GameCard> capturedCards = [];
  int score = 0;

  GamePlayer({required this.id, required this.name, this.isAI = false});
}

class GameState {
  List<GameCard> deck = [];
  List<GameCard> tableCards = [];
  List<GamePlayer> players = [];
  int currentPlayerIndex = 0;
  bool isGameOver = false;

  void initializeGame(int playerCount, String difficulty) {
    // 1. Create deck
    deck = _generateDeck();
    deck.shuffle();

    // 2. Create players
    players = [
      GamePlayer(id: 'player_1', name: 'Vous'),
    ];
    for (int i = 1; i < playerCount; i++) {
      players.add(GamePlayer(id: 'ai_$i', name: 'IA ${i}', isAI: true));
    }

    // 3. Deal initial cards (3 each for example)
    for (var player in players) {
      player.hand = deck.sublist(0, 3);
      deck.removeRange(0, 3);
    }

    // 4. Place 4 cards on table
    tableCards = deck.sublist(0, 4);
    deck.removeRange(0, 4);
    
    currentPlayerIndex = 0;
    isGameOver = false;
  }

  List<GameCard> _generateDeck() {
    List<GameCard> newDeck = [];
    const values = ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"];
    for (var suit in CardSuit.values) {
      for (int i = 0; i < values.length; i++) {
        newDeck.add(GameCard(
          value: values[i],
          suit: suit,
          numericValue: i + 1,
        ));
      }
    }
    return newDeck;
  }

  // Basic "Plus Plus" logic: capture cards if sum matches or card matches
  bool playCard(GamePlayer player, GameCard card, List<GameCard> selectedTableCards) {
    if (players[currentPlayerIndex] != player) return false;

    bool canCapture = false;
    if (selectedTableCards.isNotEmpty) {
      int tableSum = selectedTableCards.fold(0, (sum, c) => sum + c.numericValue);
      if (tableSum == card.numericValue || (selectedTableCards.length == 1 && selectedTableCards[0].numericValue == card.numericValue)) {
        canCapture = true;
      }
    }

    player.hand.remove(card);

    if (canCapture) {
      player.capturedCards.add(card);
      player.capturedCards.addAll(selectedTableCards);
      for (var c in selectedTableCards) {
        tableCards.remove(c);
      }
      // Calculate score logic here if needed
    } else {
      tableCards.add(card);
    }

    _nextTurn();
    return true;
  }

  void _nextTurn() {
    currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
    
    // If all players hands are empty, deal more cards
    if (players.every((p) => p.hand.isEmpty)) {
      if (deck.length >= players.length * 3) {
        for (var player in players) {
          player.hand = deck.sublist(0, 3);
          deck.removeRange(0, 3);
        }
      } else {
        isGameOver = true;
      }
    }
  }
}
