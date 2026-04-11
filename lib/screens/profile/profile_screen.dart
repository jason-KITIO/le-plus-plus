import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../components/bottom_navbar.dart';
import '../../services/database_service.dart';
import '../history/history_screen.dart';
import '../achievements/achievements_screen.dart';
import '../friends/friends_screen.dart';
import '../security/security_screen.dart';
import '../auth/auth_screen.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final dbService = DatabaseService();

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
            stream: dbService.userData,
            builder: (context, snapshot) {
              Map<String, dynamic> data = {};
              if (snapshot.hasData && snapshot.data!.exists) {
                data = snapshot.data!.data() as Map<String, dynamic>;
              }

              return Column(
                children: [
                  _buildHeader(context, user),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      children: [
                        _buildProfileInfo(user, data),
                        const SizedBox(height: 30),
                        _buildStatsGrid(data),
                        const SizedBox(height: 30),
                        _buildMenuSection(context),
                      ],
                    ),
                  ),
                  const BottomNavbar(currentIndex: 2),
                ],
              );
            }
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, User? user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Profil",
            style: TextStyle(
              color: Color(0xFFC5A358),
              fontSize: 32,
              fontWeight: FontWeight.bold,
              fontFamily: 'Serif',
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Color(0xFFC5A358)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfo(User? user, Map<String, dynamic> data) {
    String username = data['username'] ?? user?.email?.split('@')[0].toUpperCase() ?? "JOUEUR";
    int rank = data['rank'] ?? 7;
    String status = data['status'] ?? "MEMBRE VIP OR";

    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFC5A358), width: 2),
                gradient: const RadialGradient(
                  colors: [Color(0xFFFFEAB4), Color(0xFFC5A358)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFC5A358).withValues(alpha: 0.3),
                    blurRadius: 15,
                    spreadRadius: 2,
                  )
                ],
              ),
              child: Center(
                child: Text(
                  "#$rank",
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFFC5A358),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit, size: 16, color: Color(0xFF1A0F0C)),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          username,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          status,
          style: const TextStyle(
            color: Color(0xFFC5A358),
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> data) {
    int totalGames = data['totalGames'] ?? 0;
    int totalWins = data['totalWins'] ?? 0;
    int rank = data['rank'] ?? 7;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem("PARTIES", "$totalGames"),
          _buildDivider(),
          _buildStatItem("VICTOIRES", "$totalWins"),
          _buildDivider(),
          _buildStatItem("RANG", "#$rank"),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFC5A358),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 30,
      width: 1,
      color: Colors.white10,
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Column(
      children: [
        _buildMenuItem(
          Icons.history, 
          "Historique des parties",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            );
          },
        ),
        _buildMenuItem(
          Icons.emoji_events_outlined, 
          "Succès & Trophées",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AchievementsScreen()),
            );
          },
        ),
        _buildMenuItem(
          Icons.people_outline, 
          "Liste d'amis",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const FriendsScreen()),
            );
          },
        ),
        _buildMenuItem(
          Icons.security, 
          "Sécurité du compte",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SecurityScreen()),
            );
          },
        ),
        const SizedBox(height: 20),
        _buildMenuItem(
          Icons.logout,
          "Déconnexion",
          isDestructive: true,
          onTap: () => _showLogoutConfirmation(context),
        ),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {bool isDestructive = false, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: isDestructive ? Colors.redAccent : const Color(0xFFC5A358)),
        title: Text(
          title,
          style: TextStyle(
            color: isDestructive ? Colors.redAccent : Colors.white.withValues(alpha: 0.8),
            fontSize: 16,
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: Colors.white.withValues(alpha: 0.2)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
        tileColor: Colors.black.withValues(alpha: 0.2),
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A0F0C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFC5A358), width: 1),
          ),
          title: const Text(
            "Déconnexion",
            style: TextStyle(color: Color(0xFFC5A358), fontFamily: 'Serif'),
          ),
          content: const Text(
            "Êtes-vous sûr de vouloir quitter la table ?",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("ANNULER", style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const AuthScreen()),
                    (route) => false,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC5A358),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("SE DÉCONNECTER", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
