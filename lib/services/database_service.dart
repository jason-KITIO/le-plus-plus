import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  String get uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  // User Profile
  Future<void> updateUserData(Map<String, dynamic> data) async {
    if (uid.isEmpty) return;
    try {
      await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error updating user data: $e");
    }
  }

  Stream<DocumentSnapshot> get userData {
    if (uid.isEmpty) return const Stream.empty();
    return _db.collection('users').doc(uid).snapshots();
  }

  // Game History
  Future<void> saveGameResult({
    required int score,
    required bool isWin,
    required String mode,
    required int playerCount,
  }) async {
    if (uid.isEmpty) {
      debugPrint("Cannot save: No UID found");
      return;
    }

    try {
      final batch = _db.batch();
      
      // 1. Add to history subcollection
      DocumentReference historyRef = _db
          .collection('users')
          .doc(uid)
          .collection('history')
          .doc();
          
      batch.set(historyRef, {
        'score': score,
        'isWin': isWin,
        'mode': mode,
        'playerCount': playerCount,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // 2. Update main user stats
      DocumentReference userRef = _db.collection('users').doc(uid);
      batch.set(userRef, {
        'totalGames': FieldValue.increment(1),
        'totalWins': FieldValue.increment(isWin ? 1 : 0),
        'lastPlayed': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await batch.commit();
      debugPrint("Game result saved successfully for UID: $uid");
    } catch (e) {
      debugPrint("FAILED TO SAVE GAME RESULT: $e");
      rethrow;
    }
  }

  Stream<QuerySnapshot> get gameHistory {
    if (uid.isEmpty) return const Stream.empty();
    return _db
        .collection('users')
        .doc(uid)
        .collection('history')
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots();
  }
}
