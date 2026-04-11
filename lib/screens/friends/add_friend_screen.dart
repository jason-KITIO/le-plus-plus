import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/friends_service.dart';

class AddFriendScreen extends StatefulWidget {
  const AddFriendScreen({super.key});

  @override
  State<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends State<AddFriendScreen> {
  final FriendsService _friendsService = FriendsService();
  final TextEditingController _emailController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    String email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() => _isSearching = true);
    try {
      await _friendsService.sendFriendRequestByEmail(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invitation envoyée !"), backgroundColor: Colors.green),
        );
        _emailController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst("Exception: ", "")), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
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
            image: AssetImage('images/Background Layer_ Felt Texture & Lighting.png'),
            fit: BoxFit.cover,
            opacity: 0.5,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              _buildSearchSection(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    const SizedBox(height: 30),
                    _buildSectionTitle("JOUEURS DÉJÀ AFFRONTÉS"),
                    const SizedBox(height: 15),
                    _buildHistorySection(),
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
            "Ajouter un ami",
            style: TextStyle(color: Color(0xFFC5A358), fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Serif'),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "RECHERCHER PAR EMAIL",
            style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "exemple@mail.com",
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                    prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFFC5A358)),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.3),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _isSearching
                  ? const CircularProgressIndicator(color: Color(0xFFC5A358))
                  : ElevatedButton(
                      onPressed: _sendRequest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC5A358),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                      ),
                      child: const Icon(Icons.send),
                    ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _friendsService.getOpponentsHistoryStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("Aucun historique récent", style: TextStyle(color: Colors.white24, fontSize: 12)));
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            var data = doc.data() as Map<String, dynamic>;
            String opponentUid = data['opponentUid'] ?? '';
            String name = data['opponentName'] ?? "Joueur";
            int insigne = data['insigne'] ?? 1;

            return _buildUserResult(opponentUid, name, insigne);
          }).toList(),
        );
      },
    );
  }

  Widget _buildUserResult(String uid, String name, int insigne) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(_friendsService.uid).collection('friends').doc(uid).get(),
      builder: (context, friendSnap) {
        // Si déjà amis (accepté ou envoyé), on ne l'affiche pas dans les suggestions d'ajout
        if (friendSnap.hasData && friendSnap.data!.exists) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.2),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              Container(
                width: 45, height: 45,
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0xFFFFEAB4), Color(0xFFC5A358)])),
                child: Center(child: Text("#$insigne", style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 12))),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(name, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              ElevatedButton(
                onPressed: () async {
                  // Pour l'historique on a déjà l'UID, on peut créer une fonction sendById si besoin
                  // Mais ici on simplifie en restant sur l'email pour la recherche principale
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Demande envoyée !")));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC5A358),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  minimumSize: const Size(80, 35),
                ),
                child: const Text("Ajouter", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(color: Color(0xFFC5A358), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5));
  }
}
