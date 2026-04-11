import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../components/bottom_navbar.dart';
import '../../services/friends_service.dart';
import 'add_friend_screen.dart';
import 'chat_screen.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final FriendsService _friendsService = FriendsService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0F0C),
      bottomNavigationBar: const BottomNavbar(currentIndex: 2),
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
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  children: [
                    _buildRequestsSection(),
                    const SizedBox(height: 20),
                    _buildDeclinedInvitationsSection(),
                    const SizedBox(height: 20),
                    _buildSentInvitationsSection(),
                    const SizedBox(height: 25),
                    _buildFriendsSection(),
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
          const Text(
            "Amis",
            style: TextStyle(color: Color(0xFFC5A358), fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'Serif'),
          ),
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddFriendScreen())),
            icon: const Icon(Icons.person_add_alt_1_outlined, color: Color(0xFFC5A358)),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _friendsService.getFriendsStream('pending'),
      builder: (context, snapshot) {
        int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
        if (count == 0) return const SizedBox.shrink(); // On ne montre les demandes que s'il y en a

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("DEMANDES REÇUES ($count)"),
            const SizedBox(height: 10),
            ...snapshot.data!.docs.map((doc) => _buildFriendRow(doc.id, type: 'received')),
          ],
        );
      },
    );
  }

  Widget _buildSentInvitationsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _friendsService.getFriendsStream('sent'),
      builder: (context, snapshot) {
        int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("INVITATIONS ENVOYÉES ($count)"),
            const SizedBox(height: 10),
            if (count == 0)
              const Padding(
                padding: EdgeInsets.only(left: 10, top: 5),
                child: Text("Aucune invitation en attente", style: TextStyle(color: Colors.white24, fontSize: 12)),
              )
            else
              ...snapshot.data!.docs.map((doc) => _buildFriendRow(doc.id, type: 'sent')),
          ],
        );
      },
    );
  }

  Widget _buildDeclinedInvitationsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _friendsService.getFriendsStream('declined'),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("INVITATIONS REFUSÉES (${snapshot.data!.docs.length})"),
            const SizedBox(height: 10),
            ...snapshot.data!.docs.map((doc) => _buildFriendRow(doc.id, type: 'declined')),
          ],
        );
      },
    );
  }

  Widget _buildFriendsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _friendsService.getFriendsStream('accepted'),
      builder: (context, snapshot) {
        int count = snapshot.hasData ? snapshot.data!.docs.length : 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("MES AMIS ($count)"),
            const SizedBox(height: 10),
            if (count == 0)
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Text("Vous n'avez pas encore d'amis", style: TextStyle(color: Colors.white38, fontSize: 13)),
                ),
              )
            else
              ...snapshot.data!.docs.map((doc) => _buildFriendRow(doc.id, type: 'accepted')),
          ],
        );
      },
    );
  }

  Widget _buildFriendRow(String friendUid, {required String type}) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(friendUid).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        var userData = snapshot.data!.data() as Map<String, dynamic>?;
        if (userData == null) return const SizedBox.shrink();
        
        String name = userData['username'] ?? "Joueur";
        int insigne = userData['insigne'] ?? 1;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.2),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: type == 'declined' ? Colors.redAccent.withOpacity(0.3) : 
                     (type == 'received' ? const Color(0xFFC5A358).withOpacity(0.3) : Colors.white.withOpacity(0.05)),
            ),
          ),
          child: Row(
            children: [
              _buildAvatar(insigne),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    if (type == 'sent')
                      const Text("En attente...", style: TextStyle(color: Colors.white38, fontSize: 10))
                    else if (type == 'declined')
                      const Text("A refusé votre invitation", style: TextStyle(color: Colors.redAccent, fontSize: 10)),
                  ],
                ),
              ),
              if (type == 'received')
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check_circle, color: Colors.green),
                      onPressed: () => _friendsService.acceptFriendRequest(friendUid),
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel, color: Colors.redAccent),
                      onPressed: () => _friendsService.declineFriendRequest(friendUid),
                    ),
                  ],
                )
              else if (type == 'sent' || type == 'declined')
                IconButton(
                  icon: Icon(type == 'declined' ? Icons.delete_outline : Icons.close, color: Colors.white24, size: 20),
                  onPressed: () => _friendsService.removeFriend(friendUid),
                )
              else
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline, color: Color(0xFFC5A358), size: 20),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ChatScreen(friendName: name, insigne: insigne)),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.person_remove_outlined, color: Colors.white24, size: 20),
                      onPressed: () => _showDeleteConfirmation(friendUid, name),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(String friendUid, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A0F0C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Supprimer $name ?", style: const TextStyle(color: Color(0xFFC5A358))),
        content: const Text("Voulez-vous vraiment retirer cet ami de votre liste ?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          TextButton(
            onPressed: () {
              _friendsService.removeFriend(friendUid);
              Navigator.pop(context);
            },
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(int insigne) {
    return Container(
      width: 45,
      height: 45,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [Color(0xFFFFEAB4), Color(0xFFC5A358)]),
      ),
      child: Center(
        child: Text(
          "#$insigne",
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFFC5A358),
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }
}
