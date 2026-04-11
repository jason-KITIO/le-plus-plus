import 'package:flutter/material.dart';
import 'game_screen.dart';
import 'lobby_screen.dart';
import 'error_screen.dart';
import '../../services/multiplayer_service.dart';

class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key});

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen>
    with SingleTickerProviderStateMixin {
  String _gameMode = "computer"; // 'computer' or 'friend'
  int _playerCount = 2;
  String _difficulty = "novice"; // 'novice', 'difficile', 'maitre'
  final MultiplayerService _multiplayerService = MultiplayerService();
  bool _isLoading = false;
  final TextEditingController _codeController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0F0C),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              'images/Background Layer_ Felt Texture & Lighting.png',
            ),
            fit: BoxFit.cover,
            opacity: 0.5,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      children: [
                        const SizedBox(height: 20),
                        _buildSectionTitle("MODE DE JEU"),
                        const SizedBox(height: 15),
                        _buildModeOption(
                          title: "Jouer contre l'ordinateur",
                          subtitle: "Entraînez-vous face à l'IA",
                          icon: Icons.computer,
                          value: "computer",
                        ),
                        const SizedBox(height: 15),
                        _buildModeOption(
                          title: "Jouer contre un ami",
                          subtitle: "Affrontez vos amis en ligne",
                          icon: Icons.people,
                          value: "friend",
                        ),

                        if (_gameMode == "friend") ...[
                          const SizedBox(height: 30),
                          _buildMultiplayerTabs(),
                        ],

                        if (_gameMode == "computer") ...[
                          const SizedBox(height: 40),
                          _buildSectionTitle("NIVEAU DE DIFFICULTÉ"),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildDifficultyButton("Novice", "novice"),
                              _buildDifficultyButton("Difficile", "difficile"),
                              _buildDifficultyButton("Maître", "maitre"),
                            ],
                          ),
                        ],

                        // Show player count ONLY for Computer mode OR Create Friend Room mode
                        if (_gameMode == "computer") ...[
                          const SizedBox(height: 40),
                          _buildSectionTitle("NOMBRE DE JOUEURS"),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildPlayerCountButton(2),
                              _buildPlayerCountButton(3),
                              _buildPlayerCountButton(4),
                            ],
                          ),
                        ],

                        const SizedBox(height: 60),
                        _buildStartButton(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
              if (_isLoading)
                Container(
                  color: Colors.black.withValues(alpha: 0.7),
                  child: const Center(
                    child: CircularProgressIndicator(color: Color(0xFFC5A358)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMultiplayerTabs() {
    return Column(
      children: [
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(25),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              color: const Color(0xFFC5A358),
            ),
            labelColor: Colors.black,
            unselectedLabelColor: Colors.white54,
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: const [
              Tab(text: "REJOINDRE"),
              Tab(text: "CRÉER"),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 140,
          child: TabBarView(
            controller: _tabController,
            children: [_buildJoinTab(), _buildCreateTab()],
          ),
        ),
      ],
    );
  }

  Widget _buildJoinTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "ENTREZ LE CODE REÇU",
          style: TextStyle(
            color: Colors.white38,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
                decoration: InputDecoration(
                  hintText: "CODE",
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                  counterText: "",
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            ElevatedButton(
              onPressed: _onJoinPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC5A358),
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Icon(Icons.login_rounded, color: Colors.black),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCreateTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildSectionTitle("NOMBRE DE JOUEURS"),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPlayerCountButton(2),
              _buildPlayerCountButton(3),
              _buildPlayerCountButton(4),
            ],
          ),
        ],
      ),
    );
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
            "Configuration",
            style: TextStyle(
              color: Color(0xFFC5A358),
              fontSize: 28,
              fontWeight: FontWeight.bold,
              fontFamily: 'Serif',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFFC5A358),
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildModeOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    bool isSelected = _gameMode == value;
    return GestureDetector(
      onTap: () => setState(() => _gameMode = value),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFC5A358).withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFFC5A358) : Colors.white10,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFC5A358)
                    : Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.black : const Color(0xFFC5A358),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFFC5A358)
                          : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFFC5A358)),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyButton(String label, String value) {
    bool isSelected = _difficulty == value;
    return GestureDetector(
      onTap: () => setState(() => _difficulty = value),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFC5A358)
              : Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFC5A358) : Colors.white10,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerCountButton(int count) {
    bool isSelected = _playerCount == count;
    return GestureDetector(
      onTap: () => setState(() => _playerCount = count),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? const Color(0xFFC5A358)
                  : Colors.black.withValues(alpha: 0.3),
              border: Border.all(
                color: isSelected ? const Color(0xFFC5A358) : Colors.white10,
                width: 2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFFC5A358).withValues(alpha: 0.3),
                        blurRadius: 10,
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                "$count",
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "JOUEURS",
            style: TextStyle(
              color: isSelected ? const Color(0xFFC5A358) : Colors.white24,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onJoinPressed() async {
    String code = _codeController.text.trim();
    if (code.length != 4) return;

    setState(() => _isLoading = true);
    try {
      await _multiplayerService.joinRoom(code);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => LobbyScreen(roomCode: code)),
        );
      }
    } catch (e) {
      debugPrint("Error joining room: $e");
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ErrorScreen(
              title: "Salon Introuvable",
              message: e.toString().replaceFirst("Exception: ", ""),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onStartPressed() async {
    if (_gameMode == "friend") {
      if (_tabController.index == 1) {
        setState(() => _isLoading = true);
        try {
          String code = await _multiplayerService.createRoom(_playerCount);
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LobbyScreen(roomCode: code),
              ),
            );
          }
        } catch (e) {
          debugPrint("Error creating room: $e");
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ErrorScreen(
                  title: "Erreur de Création",
                  message: "Impossible de créer le salon. Veuillez vérifier votre connexion.",
                ),
              ),
            );
          }
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      } else {
        _onJoinPressed();
      }
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GameScreen(
            mode: _gameMode,
            playerCount: _playerCount,
            difficulty: _difficulty,
          ),
        ),
      );
    }
  }

  Widget _buildStartButton() {
    String label = "C'EST PARTI !";
    if (_gameMode == "friend") {
      label = _tabController.index == 0
          ? "REJOINDRE LE SALON"
          : "CRÉER LE SALON";
    }

    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFFE5C171), Color(0xFFC5A358)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _onStartPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            label,
            key: ValueKey(label),
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 18,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
