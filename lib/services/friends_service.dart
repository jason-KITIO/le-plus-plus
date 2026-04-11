import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FriendsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser?.uid ?? '';

  Future<void> sendFriendRequestByEmail(String email) async {
    if (uid.isEmpty) return;

    final userQuery = await _db.collection('users').where('email', isEqualTo: email.trim()).limit(1).get();
    if (userQuery.docs.isEmpty) throw Exception("Aucun utilisateur trouvé avec cet email.");

    final targetUid = userQuery.docs.first.id;
    if (targetUid == uid) throw Exception("Vous ne pouvez pas vous ajouter vous-même.");

    final existingFriend = await _db.collection('users').doc(uid).collection('friends').doc(targetUid).get();
    if (existingFriend.exists) {
      var status = existingFriend.get('status');
      if (status == 'accepted') throw Exception("Déjà amis.");
      if (status == 'sent') throw Exception("Demande déjà envoyée.");
    }

    final batch = _db.batch();
    batch.set(_db.collection('users').doc(uid).collection('friends').doc(targetUid), {
      'status': 'sent',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(_db.collection('users').doc(targetUid).collection('friends').doc(uid), {
      'status': 'pending',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> acceptFriendRequest(String friendUid) async {
    final batch = _db.batch();
    batch.update(_db.collection('users').doc(uid).collection('friends').doc(friendUid), {
      'status': 'accepted',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_db.collection('users').doc(friendUid).collection('friends').doc(uid), {
      'status': 'accepted',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  // Marquer comme refusé au lieu de supprimer immédiatement pour que l'envoyeur puisse le voir
  Future<void> declineFriendRequest(String friendUid) async {
    final batch = _db.batch();
    
    // Celui qui refuse supprime simplement la demande de sa liste
    batch.delete(_db.collection('users').doc(uid).collection('friends').doc(friendUid));
    
    // Celui qui a envoyé voit le statut "declined"
    batch.update(_db.collection('users').doc(friendUid).collection('friends').doc(uid), {
      'status': 'declined',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    
    await batch.commit();
  }

  // Suppression définitive (utilisée pour supprimer un ami ou effacer une notification de refus)
  Future<void> removeFriend(String friendUid) async {
    final batch = _db.batch();
    batch.delete(_db.collection('users').doc(uid).collection('friends').doc(friendUid));
    batch.delete(_db.collection('users').doc(friendUid).collection('friends').doc(uid));
    await batch.commit();
  }

  Stream<QuerySnapshot> getFriendsStream(String status) {
    return _db.collection('users').doc(uid).collection('friends')
        .where('status', isEqualTo: status)
        .snapshots();
  }

  Stream<QuerySnapshot> getOpponentsHistoryStream() {
    return _db.collection('users').doc(uid).collection('match_history')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots();
  }
}
