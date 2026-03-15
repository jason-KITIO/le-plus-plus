import 'package:flutter/material.dart';
import 'add_friend_screen.dart';
import 'chat_screen.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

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
              _buildSearchBar(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  children: [
                    _buildSectionTitle("DEMANDES D'AJOUT (2)"),
                    const SizedBox(height: 10),
                    _buildFriendItem(
                      context,
                      name: "LeRoiDuBleu",
                      status: "Souhaite rejoindre votre table",
                      isPending: true,
                      insigne: 9,
                    ),
                    const SizedBox(height: 25),
                    _buildSectionTitle("AMIS EN LIGNE (3)"),
                    const SizedBox(height: 10),
                    _buildFriendItem(
                      context,
                      name: "Cid_The_Boss",
                      status: "À la table de Poker",
                      isOnline: true,
                      insigne: 5,
                    ),
                    _buildFriendItem(
                      context,
                      name: "Velvet_Queen",
                      status: "En ligne",
                      isOnline: true,
                      insigne: 8,
                    ),
                    _buildFriendItem(
                      context,
                      name: "Lucky_Strike",
                      status: "En attente de joueur",
                      isOnline: true,
                      insigne: 6,
                    ),
                    const SizedBox(height: 25),
                    _buildSectionTitle("HORS LIGNE"),
                    const SizedBox(height: 10),
                    _buildFriendItem(
                      context,
                      name: "Shadow_Player",
                      status: "Dernièrement vu hier",
                      isOnline: false,
                      insigne: 7,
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFFC5A358)),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 10),
              const Text(
                "Amis",
                style: TextStyle(
                  color: Color(0xFFC5A358),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Serif',
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddFriendScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFC5A358).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.person_add_alt_1_outlined, color: Color(0xFFC5A358)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: TextField(
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Rechercher un ami...",
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
          prefixIcon: Icon(Icons.search, color: const Color(0xFFC5A358).withOpacity(0.5)),
          filled: true,
          fillColor: Colors.black.withOpacity(0.2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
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

  Widget _buildFriendItem(
    BuildContext context, {
    required String name,
    required String status,
    bool isOnline = false,
    bool isPending = false,
    required int insigne,
  }) {
    return GestureDetector(
      onTap: () {
        if (!isPending) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(friendName: name, insigne: insigne),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isOnline ? const Color(0xFFC5A358).withOpacity(0.2) : Colors.white.withOpacity(0.05),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFC5A358).withOpacity(0.5), width: 1.5),
                    gradient: const RadialGradient(
                      colors: [Color(0xFFFFEAB4), Color(0xFFC5A358)],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "#$insigne",
                      style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ),
                if (isOnline)
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF1A0F0C), width: 2),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    status,
                    style: TextStyle(
                      color: isOnline ? Colors.white70 : Colors.white38,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isPending)
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.redAccent),
                    onPressed: () {},
                  ),
                ],
              )
            else
              const Icon(Icons.chat_bubble_outline, color: Color(0xFFC5A358), size: 20),
          ],
        ),
      ),
    );
  }
}
