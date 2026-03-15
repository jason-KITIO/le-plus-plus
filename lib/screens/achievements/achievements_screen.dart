import 'package:flutter/material.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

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
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildSectionTitle("TROPHÉES RÉCENTS"),
                    const SizedBox(height: 10),
                    _buildAchievementCard(
                      title: "Maître du Tapis",
                      description: "Gagner 50 parties en mode rapide",
                      progress: 0.8,
                      progressText: "40/50",
                      isUnlocked: false,
                      icon: Icons.emoji_events,
                    ),
                    const SizedBox(height: 16),
                    _buildAchievementCard(
                      title: "Collectionneur",
                      description: "Posséder 5 insignes différents",
                      progress: 1.0,
                      progressText: "5/5",
                      isUnlocked: true,
                      icon: Icons.auto_awesome,
                    ),
                    const SizedBox(height: 25),
                    _buildSectionTitle("SUCCÈS À DÉBLOQUER"),
                    const SizedBox(height: 10),
                    _buildAchievementCard(
                      title: "Sans Faute",
                      description: "Gagner une partie sans perdre un seul pli",
                      progress: 0.0,
                      progressText: "0/1",
                      isUnlocked: false,
                      icon: Icons.verified_user,
                    ),
                    const SizedBox(height: 16),
                    _buildAchievementCard(
                      title: "Série Royale",
                      description: "Enchaîner 10 victoires consécutives",
                      progress: 0.3,
                      progressText: "3/10",
                      isUnlocked: false,
                      icon: Icons.military_tech,
                    ),
                    const SizedBox(height: 16),
                    _buildAchievementCard(
                      title: "Mécène",
                      description: "Dépenser 100,000 jetons dans la boutique",
                      progress: 0.15,
                      progressText: "15k/100k",
                      isUnlocked: false,
                      icon: Icons.shopping_cart,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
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
            "Succès",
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

  Widget _buildAchievementCard({
    required String title,
    required String description,
    required double progress,
    required String progressText,
    required bool isUnlocked,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isUnlocked ? const Color(0xFFC5A358).withOpacity(0.5) : Colors.white10,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isUnlocked 
                ? const Color(0xFFC5A358).withOpacity(0.2) 
                : Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isUnlocked ? const Color(0xFFC5A358) : Colors.white24,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isUnlocked ? Colors.white : Colors.white.withOpacity(0.6),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isUnlocked)
                      const Icon(Icons.check_circle, color: Color(0xFFC5A358), size: 16),
                  ],
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Stack(
                  children: [
                    Container(
                      height: 6,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE5C171), Color(0xFFC5A358)],
                          ),
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFC5A358).withOpacity(0.3),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    progressText,
                    style: TextStyle(
                      color: isUnlocked ? const Color(0xFFC5A358) : Colors.white24,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
