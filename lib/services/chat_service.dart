import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  String getChatId(String otherUid) {
    List<String> ids = [_uid, otherUid];
    ids.sort();
    return ids.join('_');
  }

  Future<void> sendMessage(String otherUid, String text, {String type = 'text', String? roomCode}) async {
    if (text.trim().isEmpty && type == 'text') return;

    final chatId = getChatId(otherUid);
    final messageData = {
      'senderId': _uid,
      'text': text.trim(),
      'type': type,
      'roomCode': roomCode,
      'timestamp': FieldValue.serverTimestamp(),
    };

    await _db.collection('chats').doc(chatId).collection('messages').add(messageData);
    
    await _db.collection('chats').doc(chatId).set({
      'lastMessage': type == 'invite' ? "Invitation à jouer" : text.trim(),
      'lastTimestamp': FieldValue.serverTimestamp(),
      'users': [_uid, otherUid],
    }, SetOptions(merge: true));
  }

  Stream<QuerySnapshot> getMessages(String otherUid) {
    final chatId = getChatId(otherUid);
    return _db.collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
