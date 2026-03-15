import 'package:flutter/material.dart';
import '../../models/game_card.dart';
import '../../models/game_state.dart';
import '../settings/settings_screen.dart';

class GameScreen extends StatefulWidget {
  final String mode;
  final int playerCount;
  final String difficulty;

  const GameScreen({
    super.key,
    required this.mode,
    required this.playerCount,
    required this.difficulty,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState _gameState;
  final List<GameCard> _selectedTableCards = [];
  GameCard? _selectedHandCard;

  @override
  void initState() {
    super.initState();
    _gameState = GameState();
    _gameState.initializeGame(widget.playerCount, widget.difficulty);
  }

  void _onCardTap(GameCard card) {
    setState(() {
      if (_gameState.tableCards.contains(card)) {
        if (_selectedTableCards.contains(card)) {
          _selectedTableCards.remove(card);
        } else {
          _selectedTableCards.add(card);
        }
      } else {
        _selectedHandCard = (_selectedHandCard == card) ? null : card;
      }
    });
  }

  void _playTurn() {
    if (_selectedHandCard == null) return;

    setState(() {
      _gameState.playCard(
        _gameState.players[_gameState.currentPlayerIndex],
        _selectedHandCard!,
        _selectedTableCards,
      );
      _selectedHandCard = null;
      _selectedTableCards.clear();
    });

    // Simple AI Turn trigger
    if (_gameState.players[_gameState.currentPlayerIndex].isAI && !_gameState.isGameOver) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _aiTurn();
        }
      });
    }
  }

  void _aiTurn() {
    final aiPlayer = _gameState.players[_gameState.currentPlayerIndex];
    if (aiPlayer.hand.isNotEmpty) {
      setState(() {
        // Very basic AI: plays first card, captures nothing
        _gameState.playCard(aiPlayer, aiPlayer.hand[0], []);
      });
    }
    
    if (_gameState.players[_gameState.currentPlayerIndex].isAI && !_gameState.isGameOver) {
      Future.delayed(const Duration(seconds: 1), _aiTurn);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF072412),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('images/Background Layer_ Felt Texture & Lighting.png'),
            fit: BoxFit.cover,
            opacity: 0.6,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _buildGameTable(),
                    _buildOpponentPositions(),
                    
                    Positioned(
                      left: 25,
                      top: 20,
                      child: _buildCardBackStack("CAPTURÉES", _gameState.players[0].capturedCards.length),
                    ),
                    
                    Positioned(
                      right: 25,
                      top: MediaQuery.of(context).size.height * 0.2,
                      child: _buildCardBackStack("PIOCHE", _gameState.deck.length),
                    ),
                    
                    _buildPlayerSection(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.pause_circle_outline, color: Color(0xFFC5A358), size: 32),
            onPressed: () => _showPauseMenu(),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC5A358).withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined, color: Color(0xFFC5A358), size: 18),
                const SizedBox(width: 8),
                Text(
                  "04:12",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text("SCORE", style: TextStyle(color: Color(0xFFC5A358), fontSize: 10)),
              Text("${_gameState.players[0].score}", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGameTable() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      height: MediaQuery.of(context).size.width * 0.85,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [const Color(0xFF0D3B1E).withOpacity(0.8), const Color(0xFF072412)]),
        border: Border.all(color: const Color(0xFFC5A358).withOpacity(0.1), width: 4),
      ),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: _gameState.tableCards.map((card) => GestureDetector(
            onTap: () => _onCardTap(card),
            child: _buildCardWidget(card, isSelected: _selectedTableCards.contains(card)),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildCardWidget(GameCard card, {bool isSelected = false, bool small = false}) {
    return Container(
      width: small ? 50 : 65,
      height: small ? 70 : 90,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F2E9),
        borderRadius: BorderRadius.circular(8),
        border: isSelected ? Border.all(color: const Color(0xFFC5A358), width: 3) : null,
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 5)],
      ),
      child: Stack(
        children: [
          Positioned(top: 4, left: 4, child: Text(card.value, style: TextStyle(color: card.color, fontWeight: FontWeight.bold, fontSize: small ? 10 : 12))),
          Center(child: Text(card.suitIcon, style: TextStyle(color: card.color, fontSize: small ? 18 : 24))),
        ],
      ),
    );
  }

  Widget _buildOpponentPositions() {
    return Stack(
      children: _gameState.players.asMap().entries.where((e) => e.key != 0).map((entry) {
        int index = entry.key;
        var player = entry.value;
        Alignment align = index == 1 ? Alignment.topCenter : (index == 2 ? Alignment.centerLeft : Alignment.centerRight);
        return Align(
          alignment: align,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: _buildPlayerAvatar(player.name, _gameState.currentPlayerIndex == index, 8 + index),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCardBackStack(String label, int count) {
    return Column(
      children: [
        Container(
          width: 45, height: 65,
          decoration: BoxDecoration(color: const Color(0xFF2A1510), borderRadius: BorderRadius.circular(5)),
          child: Center(child: Text("$count", style: const TextStyle(color: Colors.white54))),
        ),
        Text(label, style: const TextStyle(color: Colors.white24, fontSize: 8)),
      ],
    );
  }

  Widget _buildPlayerSection() {
    bool isMyTurn = _gameState.currentPlayerIndex == 0;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isMyTurn) _buildTurnIndicator(),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            color: Colors.black.withOpacity(0.3),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _gameState.players[0].hand.map((card) => GestureDetector(
                    onTap: () => _onCardTap(card),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: _buildCardWidget(card, isSelected: _selectedHandCard == card),
                    ),
                  )).toList(),
                ),
                if (isMyTurn && _selectedHandCard != null) ...[
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: _playTurn,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC5A358)),
                    child: Text(_selectedTableCards.isEmpty ? "DÉPOSER" : "CAPTURER", style: const TextStyle(color: Colors.black)),
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTurnIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFFC5A358), borderRadius: BorderRadius.circular(20)),
      child: const Text("À VOUS DE JOUER", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildPlayerAvatar(String name, bool isTurn, int insigne) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 50, height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: isTurn ? const Color(0xFFC5A358) : Colors.white10, width: 2),
            color: Colors.grey[900],
          ),
          child: Center(child: Text("#$insigne", style: const TextStyle(color: Colors.white))),
        ),
        Text(name, style: TextStyle(color: isTurn ? Colors.white : Colors.white38, fontSize: 10)),
      ],
    );
  }

  void _showPauseMenu() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A0F0C),
        title: const Text("PAUSE", style: TextStyle(color: Color(0xFFC5A358))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("REPRENDRE")),
          TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text("QUITTER")),
        ],
      ),
    );
  }
}
