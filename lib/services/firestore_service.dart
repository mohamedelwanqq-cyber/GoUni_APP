import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/application_model.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  
  late FirebaseFirestore _db;
  static const uuid = Uuid();
  
  factory FirestoreService() {
    return _instance;
  }
  
  FirestoreService._internal() {
    _db = FirebaseFirestore.instance;
  }
  
  // Save Student Application
  Future<String> saveStudentApplication({
    required String firstName,
    required String lastName,
    required String rollNumber,
    required String phoneNumber,
    required String studentId,
    required String selectedUniversity,
  }) async {
    try {
      final docId = uuid.v4();
      final application = StudentApplication(
        id: docId,
        firstName: firstName,
        lastName: lastName,
        rollNumber: rollNumber,
        phoneNumber: phoneNumber,
        studentId: studentId,
        selectedUniversity: selectedUniversity,
        timestamp: DateTime.now(),
        status: 'pending',
      );
      
      await _db.collection('applications').doc(docId).set(
        application.toMap(),
      );
      
      // Create admin notification
      await _createAdminNotification(
        studentName: '$firstName $lastName',
        university: selectedUniversity,
        rollNumber: rollNumber,
      );
      
      return docId;
    } catch (e) {
      throw Exception('خطأ في حفظ البيانات: $e');
    }
  }
  
  // Create Admin Notification
  Future<void> _createAdminNotification({
    required String studentName,
    required String university,
    required String rollNumber,
  }) async {
    try {
      final docId = uuid.v4();
      final notification = AdminNotification(
        id: docId,
        studentName: studentName,
        university: university,
        rollNumber: rollNumber,
        timestamp: DateTime.now(),
        read: false,
        type: 'new_application',
      );
      
      await _db.collection('admin_notifications').doc(docId).set(
        notification.toMap(),
      );
    } catch (e) {
      throw Exception('خطأ في إنشاء الإشعار: $e');
    }
  }
  
  // Get real-time notifications stream
  Stream<List<AdminNotification>> getNotificationsStream() {
    return _db
        .collection('admin_notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AdminNotification.fromMap(doc.data(), doc.id))
            .toList());
  }
  
  // Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _db
          .collection('admin_notifications')
          .doc(notificationId)
          .update({'read': true});
    } catch (e) {
      throw Exception('خطأ في تحديث الإشعار: $e');
    }
  }
  
  // Get student applications
  Stream<List<StudentApplication>> getApplicationsStream() {
    return _db
        .collection('applications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StudentApplication.fromMap(doc.data(), doc.id))
            .toList());
  }
}
