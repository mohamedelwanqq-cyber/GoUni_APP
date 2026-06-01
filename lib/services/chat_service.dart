import 'package:cloud_firestore/cloud_firestore.dart';

/// Thread-scoped chat: each student has `threadId == Firebase Auth uid`.
class ChatService {
  ChatService._();
  static final ChatService instance = ChatService._();

  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _messages =>
      _db.collection('chats');

  Query<Map<String, dynamic>> messagesForThread(String threadId) {
    return _messages
        .where('threadId', isEqualTo: threadId)
        .orderBy('timestamp');
  }

  /// Admin inbox: latest message per thread (denormalized on `threads` collection).
  Stream<QuerySnapshot<Map<String, dynamic>>> watchThreads() {
    return _db
        .collection('threads')
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  Future<void> sendStudentMessage({
    required String threadId,
    required String senderId,
    required String text,
    String? studentName,
  }) async {
    try {
      final batch = _db.batch();
      final msgRef = _messages.doc();
      batch.set(msgRef, {
        'text': text,
        'threadId': threadId,
        'senderId': senderId,
        'senderType': 'student',
        'timestamp': FieldValue.serverTimestamp(),
      });
      batch.set(
        _db.collection('threads').doc(threadId),
        {
          'studentId': threadId,
          if (studentName != null) 'studentName': studentName,
          'lastMessage': text,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to send student message: ${e.toString()}');
    }
  }

  Future<void> sendAdminMessage({
    required String threadId,
    required String text,
  }) async {
    try {
      final batch = _db.batch();
      final msgRef = _messages.doc();
      batch.set(msgRef, {
        'text': text,
        'threadId': threadId,
        'senderId': 'admin',
        'senderType': 'admin',
        'timestamp': FieldValue.serverTimestamp(),
      });
      batch.set(
        _db.collection('threads').doc(threadId),
        {
          'lastMessage': text,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to send admin message: ${e.toString()}');
    }
  }
}
