import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../components/bottom_navbar.dart';
import '../game/game_setup_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isOnline = true;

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
            opacity: 0.3,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              const Expanded(
                child: Center(
                  child: PlayCardSection(),
                ),
              ),
              const BottomNavbar(currentIndex: 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFC5A358), width: 1.5),
                    ),
                    child: const Center(
                      child: Text(
                        "#7",
                        style: TextStyle(color: Color(0xFFC5A358), fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.email?.split('@')[0] ?? "Joueur",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const Text(
                        "MEMBRE VIP",
                        style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.1),
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white38, size: 22),
                onPressed: () => FirebaseAuth.instance.signOut(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Mode",
            style: TextStyle(
              color: Color(0xFFE8D5B5),
              fontSize: 26,
              fontWeight: FontWeight.bold,
              fontFamily: 'Serif',
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _isOnline = !_isOnline),
            child: Container(
              width: 140,
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white10),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 200),
                    alignment: _isOnline ? Alignment.centerLeft : Alignment.centerRight,
                    child: Container(
                      width: 80,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4E342E), Color(0xFF2D1B17)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 4, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (index) => Container(
                            width: 1.5,
                            height: 14,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            color: Colors.white12,
                          )),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 15,
                    child: Text(
                      "En Ligne",
                      style: TextStyle(
                        color: _isOnline ? Colors.white24 : const Color(0xFFC5A358),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PlayCardSection extends StatelessWidget {
  const PlayCardSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 400,
      decoration: BoxDecoration(
        color: const Color(0xFF0D2118),
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(top: 75, child: _buildCardBack(0.06)),
          Positioned(top: 70, child: _buildCardBack(0)),
          Positioned(
            top: 65,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const GameSetupScreen()),
                );
              },
              child: Container(
                width: 195,
                height: 275,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F2E9),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 12, offset: Offset(3, 6))],
                ),
                child: Stack(
                  children: [
                    _buildCornerMarker(Alignment.topLeft),
                    _buildCornerMarker(Alignment.bottomRight, rotated: true),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 75,
                            height: 75,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFD32F2F), width: 2),
                            ),
                            child: const Icon(Icons.play_arrow_rounded, color: Color(0xFFD32F2F), size: 50),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "JOUER",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'Serif',
                              letterSpacing: 1,
                            ),
                          ),
                          Container(
                            width: 90,
                            height: 1.5,
                            color: const Color(0xFFD32F2F),
                            margin: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          Text(
                            "Touch to Deal",
                            style: TextStyle(
                              color: Colors.black.withOpacity(0.5),
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardBack(double rotation) {
    return Transform.rotate(
      angle: rotation,
      child: Container(
        width: 195,
        height: 275,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.black12),
        ),
      ),
    );
  }

  Widget _buildCornerMarker(Alignment alignment, {bool rotated = false}) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: RotatedBox(
          quarterTurns: rotated ? 2 : 0,
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("A", style: TextStyle(color: Color(0xFFD32F2F), fontSize: 20, fontWeight: FontWeight.bold)),
              Icon(Icons.diamond, color: Color(0xFFD32F2F), size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
