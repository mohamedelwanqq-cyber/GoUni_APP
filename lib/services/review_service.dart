import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReviewService {
  ReviewService._();
  static final ReviewService instance = ReviewService._();

  final _db = FirebaseFirestore.instance;

  Future<bool> hasUserReviewed() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    final snap = await _db.collection('reviews').where('studentId', isEqualTo: uid).limit(1).get();
    return snap.docs.isNotEmpty;
  }

  Future<void> submitReview({
    required int rating,
    required String comment,
    required String studentName,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _db.collection('reviews').add({
      'studentId': uid,
      'studentName': studentName,
      'rating': rating.clamp(1, 5),
      'comment': comment.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
