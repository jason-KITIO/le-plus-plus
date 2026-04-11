import 'package:flutter/material.dart';

class GameCard {
  final int number; // 1 to 18
  final int points; // Point value of this specific card
  final String id;

  GameCard({
    required this.number,
    required this.points,
    required this.id,
  });

  Color get color {
    if (points == 3) return const Color(0xFFC5A358);
    if (points == 2) return const Color(0xFFD32F2F);
    if (points == 1) return const Color(0xFF4CAF50);
    return Colors.black;
  }

  Map<String, dynamic> toMap() {
    return {
      'number': number,
      'points': points,
      'id': id,
    };
  }

  factory GameCard.fromMap(Map<String, dynamic> map) {
    return GameCard(
      number: map['number'] ?? 0,
      points: map['points'] ?? 0,
      id: map['id'] ?? '',
    );
  }

  @override
  String toString() => '[$number]';
}

class CardStack {
  final String id;
  final List<GameCard> cards;
  final String? ownerId;

  CardStack({
    required this.id,
    required this.cards,
    this.ownerId,
  });

  int get totalValue => cards.fold(0, (sum, card) => sum + card.number);
  int get totalPoints => cards.fold(0, (sum, card) => sum + card.points);

  bool get isSingleCard => cards.length == 1;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cards': cards.map((c) => c.toMap()).toList(),
      'ownerId': ownerId,
    };
  }

  factory CardStack.fromMap(Map<String, dynamic> map) {
    return CardStack(
      id: map['id'] ?? '',
      cards: (map['cards'] as List? ?? []).map((c) => GameCard.fromMap(c)).toList(),
      ownerId: map['ownerId'],
    );
  }

  CardStack copyWith({List<GameCard>? cards, String? ownerId}) {
    return CardStack(
      id: this.id,
      cards: cards ?? this.cards,
      ownerId: ownerId ?? this.ownerId,
    );
  }
}
