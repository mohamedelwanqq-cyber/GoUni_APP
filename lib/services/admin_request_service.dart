import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// طلبات تقديم الطلاب على الجامعات (إشعار للأدمن).
class AdminRequestService {
  AdminRequestService._();
  static final AdminRequestService instance = AdminRequestService._();

  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> watchNewRequests() {
    return _db
        .collection('application_requests')
        .where('status', isEqualTo: 'new')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchSeenRequests() {
    return _db
        .collection('application_requests')
        .where('status', isEqualTo: 'seen')
        .orderBy('seenAt', descending: true)
        .snapshots();
  }

  Stream<int> watchNewCount() {
    return watchNewRequests().map((s) => s.docs.length);
  }

  Stream<int> watchMyRequestsCount() {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return watchMyRequests(uid).map((s) => s.docs.length);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMyRequests(String uid) {
    return _db
        .collection('application_requests')
        .where('assignedTo', isEqualTo: uid)
        .where('status', whereIn: ['new', 'seen'])
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchUnassigned() {
    return _db
        .collection('application_requests')
        .where('assignedTo', isEqualTo: '')
        .where('status', isEqualTo: 'new')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> assignToMe(String requestId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final user = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final name = user.data()?['name']?.toString() ?? '';
    await _db.collection('application_requests').doc(requestId).update({
      'assignedTo': uid,
      'assignedToName': name,
      'assignedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markSeen(String requestId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    await _db.collection('application_requests').doc(requestId).update({
      'status': 'seen',
      'seenAt': FieldValue.serverTimestamp(),
      if (uid != null) 'seenBy': uid,
    });
  }

  Future<void> markSeenForApplication(String applicationId) async {
    final snap = await _db
        .collection('application_requests')
        .where('applicationId', isEqualTo: applicationId)
        .where('status', isEqualTo: 'new')
        .get();
    for (final doc in snap.docs) {
      await markSeen(doc.id);
    }
  }
}
