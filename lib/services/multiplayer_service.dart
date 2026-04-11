import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MultiplayerService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  String get uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<String> createRoom(int playerCount) async {
    String roomCode = _generateRoomCode();
    
    await _db.collection('rooms').doc(roomCode).set({
      'hostId': uid,
      'playerCount': playerCount,
      'players': [uid],
      'status': 'waiting',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return roomCode;
  }

  String _generateRoomCode() {
    return (1000 + Random().nextInt(9000)).toString();
  }

  Stream<DocumentSnapshot> watchRoom(String roomCode) {
    return _db.collection('rooms').doc(roomCode).snapshots();
  }

  Future<void> joinRoom(String roomCode) async {
    if (uid.isEmpty) throw Exception("Vous devez être connecté pour rejoindre un salon.");
    
    DocumentReference roomRef = _db.collection('rooms').doc(roomCode);
    DocumentSnapshot room = await roomRef.get();

    if (!room.exists) {
      throw Exception("Le code du salon est invalide ou le salon n'existe plus.");
    }

    var data = room.data() as Map<String, dynamic>;
    if (data['status'] == 'active') {
      throw Exception("La partie a déjà commencé.");
    }

    List players = data['players'] ?? [];
    int maxPlayers = data['playerCount'] ?? 2;

    if (players.length >= maxPlayers && !players.contains(uid)) {
      throw Exception("Le salon est complet.");
    }

    if (!players.contains(uid)) {
      await roomRef.update({
        'players': FieldValue.arrayUnion([uid]),
      });
    }
  }
}
