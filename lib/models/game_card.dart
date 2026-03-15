import 'package:flutter/material.dart';

enum CardSuit { hearts, diamonds, clubs, spades }

class GameCard {
  final String value; // "A", "2", "3", ..., "10", "J", "Q", "K"
  final CardSuit suit;
  final int numericValue;

  GameCard({
    required this.value,
    required this.suit,
    required this.numericValue,
  });

  Color get color => (suit == CardSuit.hearts || suit == CardSuit.diamonds) 
      ? Colors.red 
      : Colors.black;

  String get suitIcon {
    switch (suit) {
      case CardSuit.hearts: return '♥';
      case CardSuit.diamonds: return '♦';
      case CardSuit.clubs: return '♣';
      case CardSuit.spades: return '♠';
    }
  }

  @override
  String toString() => '$value${suitIcon}';
}
