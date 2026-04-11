import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/multiplayer_service.dart';
import '../../models/game_state.dart';
import 'game_screen.dart';

class LobbyScreen extends StatefulWidget {
  final String roomCode;

  const LobbyScreen({
    super.key,
    required this.roomCode,
  });

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final MultiplayerService _multiplayerService = MultiplayerService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0F0C),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('images/Background Layer_ Felt Texture & Lighting.png'),
            fit: BoxFit.cover,
            opacity: 0.5,
          ),
        ),
        child: SafeArea(
          child: StreamBuilder<DocumentSnapshot>(
            stream: _multiplayerService.watchRoom(widget.roomCode),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Center(child: Text("Erreur de connexion", style: TextStyle(color: Colors.white)));
              if (!snapshot.hasData || !snapshot.data!.exists) return const Center(child: CircularProgressIndicator(color: Color(0xFFC5A358)));

              var data = snapshot.data!.data() as Map<String, dynamic>;
              List players = data['players'] ?? [];
              int expectedPlayers = data['playerCount'] ?? 2;

              if (data['status'] == 'active') {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GameScreen(
                        mode: 'friend',
                        playerCount: expectedPlayers,
                        difficulty: 'maitre',
                        roomCode: widget.roomCode,
                      ),
                    ),
                  );
                });
              }

              return Column(
                children: [
                  _buildHeader(context),
                  const Spacer(),
                  _buildRoomCodeSection(),
                  const SizedBox(height: 40),
                  _buildPlayersList(players, expectedPlayers),
                  const Spacer(),
                  if (data['hostId'] == _multiplayerService.uid)
                    _buildStartButton(players.length, expectedPlayers, players),
                  const SizedBox(height: 40),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _startGame(List playerIds) async {
    // 1. Récupérer les noms des joueurs (ou utiliser des noms par défaut pour l'instant)
    List<String> playerNames = [];
    for (int i = 0; i < playerIds.length; i++) {
      playerNames.add("Joueur ${i + 1}");
    }

    // 2. Initialiser le GameState
    GameState newState = GameState();
    newState.initializeMultiplayerGame(playerIds.cast<String>(), playerNames);

    // 3. Mettre à jour Firestore
    await _db.collection('rooms').doc(widget.roomCode).update({
      'status': 'active',
      'gameState': newState.toMap(),
    });
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFFC5A358)),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 10),
          const Text(
            "Salon d'attente",
            style: TextStyle(
              color: Color(0xFFC5A358),
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: 'Serif',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCodeSection() {
    return Column(
      children: [
        const Text(
          "CODE DU SALON",
          style: TextStyle(color: Colors.white54, letterSpacing: 2, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Text(
          widget.roomCode,
          style: const TextStyle(
            color: Color(0xFFC5A358),
            fontSize: 48,
            fontWeight: FontWeight.bold,
            letterSpacing: 8,
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () {
            Share.share(
              "Rejoins ma partie de Le Plus Plus ! Code du salon : ${widget.roomCode}",
              subject: "Invitation Le Plus Plus",
            );
          },
          icon: const Icon(Icons.share, size: 18),
          label: const Text("INVITER DES AMIS"),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFC5A358),
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayersList(List players, int expected) {
    return Column(
      children: [
        Text(
          "JOUEURS CONNECTÉS (${players.length}/$expected)",
          style: const TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 1),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(expected, (index) {
            bool isOccupied = index < players.length;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isOccupied ? const Color(0xFFC5A358) : Colors.white10,
                  width: 2,
                ),
                color: isOccupied ? const Color(0xFFC5A358).withValues(alpha: 0.1) : Colors.black26,
              ),
              child: Icon(
                Icons.person,
                color: isOccupied ? const Color(0xFFC5A358) : Colors.white10,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildStartButton(int current, int expected, List playerIds) {
    bool canStart = current >= 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: canStart ? () => _startGame(playerIds) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFC5A358),
            foregroundColor: Colors.black,
            disabledBackgroundColor: Colors.white10,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          child: Text(
            current < expected ? "EN ATTENTE DE JOUEURS..." : "LANCER LA PARTIE",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: canStart ? Colors.black : Colors.white24,
            ),
          ),
        ),
      ),
    );
  }
}
