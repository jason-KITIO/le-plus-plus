import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _screens = [
    OnboardingData(
      title: "Capturez la table.",
      subtitle: "Additionnez vos cartes pour capturer les piles. 5 + 10 = 15. La table est votre terrain de chasse.",
      visual: const CaptureVisual(),
    ),
    OnboardingData(
      title: "Créez vos propres tas.",
      subtitle: "Combinez des cartes sur la table pour préparer une future capture. Tant que le tas est là, vous en êtes le propriétaire.",
      visual: const TasVisual(),
    ),
    OnboardingData(
      title: "Sécurisez le Bonus +3.",
      subtitle: "Récupérez votre propre tas pour obtenir 3 points bonus. Mais attention : si un adversaire le capture, il vous vole vos points !.",
      visual: const BonusVisual(),
    ),
  ];

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('first_time', false);
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AuthScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              Color(0xFF1B4D2E),
              Color(0xFF072412),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Logo
              Image.asset(
                'images/logo.png',
                height: 80,
                errorBuilder: (context, error, stackTrace) => Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC5A358),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.add, color: Colors.black, size: 30),
                    ),
                    const Text(
                      "PLUS PLUS",
                      style: TextStyle(
                        color: Color(0xFFC5A358),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                height: 2,
                width: 40,
                color: const Color(0xFFC5A358).withOpacity(0.5),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (int page) {
                    setState(() {
                      _currentPage = page;
                    });
                  },
                  itemCount: _screens.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _screens[index].visual,
                          const SizedBox(height: 60),
                          Text(
                            _screens[index].title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            _screens[index].subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(30, 0, 30, 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Poker chips pagination
                    Row(
                      children: List.generate(
                        _screens.length,
                        (index) => Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFC5A358), width: 2),
                            color: _currentPage == index ? const Color(0xFFC5A358) : Colors.transparent,
                          ),
                          child: Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Next button
                    GestureDetector(
                      onTap: () {
                        if (_currentPage < _screens.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          _finishOnboarding();
                        }
                      },
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFE5C171), Color(0xFFC5A358)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_forward, color: Colors.black87, size: 30),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _finishOnboarding,
                child: Text(
                  "PASSER LE TUTORIEL",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String subtitle;
  final Widget visual;

  OnboardingData({required this.title, required this.subtitle, required this.visual});
}

class GameCard extends StatelessWidget {
  final String value;
  final double rotation;
  final bool isMain;
  final String? symbol;

  const GameCard({
    super.key,
    required this.value,
    this.rotation = 0,
    this.isMain = false,
    this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: Container(
        width: 100,
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: isMain ? Border.all(color: const Color(0xFFC5A358), width: 3) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: 8,
              left: 8,
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                      color: Colors.black,
                    ),
                  ),
                  if (symbol != null)
                    Icon(
                      symbol == 'diamond' ? Icons.diamond : Icons.pentagon,
                      color: Colors.green.withOpacity(0.5),
                      size: 20,
                    ),
                ],
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Transform.rotate(
                angle: 3.14159,
                child: Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CaptureVisual extends StatelessWidget {
  const CaptureVisual({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: 50,
            child: GameCard(value: "5", rotation: -0.2, symbol: 'diamond'),
          ),
          const Positioned(
            right: 50,
            child: GameCard(value: "10", rotation: 0.2, symbol: 'pentagon'),
          ),
          const Positioned(
            top: 20,
            child: GameCard(value: "15", isMain: true),
          ),
          Positioned(
            bottom: 40,
            right: 80,
            child: Icon(Icons.touch_app, color: Colors.white.withOpacity(0.6), size: 40),
          ),
        ],
      ),
    );
  }
}

class TasVisual extends StatelessWidget {
  const TasVisual({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
          ),
          const Positioned(
            left: 80,
            child: GameCard(value: "2"),
          ),
          const Positioned(
            child: GameCard(value: "4"),
          ),
          const Positioned(
            right: 80,
            child: GameCard(value: "6"),
          ),
          const Positioned(
            top: 0,
            right: 60,
            child: CircleAvatar(
              backgroundColor: Colors.blue,
              radius: 20,
              child: Icon(Icons.lock, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class BonusVisual extends StatelessWidget {
  const BonusVisual({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background "stack"
          const Positioned(
            top: 40,
            child: GameCard(value: "12"),
          ),
          // Capturing card
          const Positioned(
            top: 20,
            child: GameCard(value: "12", isMain: true),
          ),
          // Sparks effect (simplified)
          ...List.generate(12, (index) {
            return Positioned(
              top: 80 + (index % 3 * 20.0),
              left: 100 + (index * 15.0) % 200,
              child: const Icon(Icons.star, color: Color(0xFFC5A358), size: 10),
            );
          }),
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFC5A358),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "+3 Points Bonus",
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
