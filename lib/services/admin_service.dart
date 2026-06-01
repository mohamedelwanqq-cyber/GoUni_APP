import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  AdminService._();
  static final AdminService instance = AdminService._();

  final _db = FirebaseFirestore.instance;

  /// Get application requests with proper indexing
  /// Requires Firestore composite index on (status, createdAt)
  Stream<QuerySnapshot<Map<String, dynamic>>> getApplicationRequests({
    String? status,
    int limit = 50,
  }) {
    Query<Map<String, dynamic>> query = _db.collection('application_requests');
    
    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }
    
    return query
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Get payments with proper indexing
  /// Requires Firestore composite index on (status, submittedAt)
  Stream<QuerySnapshot<Map<String, dynamic>>> getPayments({
    String? status,
    int limit = 50,
  }) {
    Query<Map<String, dynamic>> query = _db.collection('payments');
    
    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }
    
    return query
        .orderBy('submittedAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Get urgent requests (high priority)
  /// Requires Firestore composite index on (priority, createdAt)
  Stream<QuerySnapshot<Map<String, dynamic>>> getUrgentRequests({
    int limit = 20,
  }) {
    return _db
        .collection('application_requests')
        .where('priority', isEqualTo: 'high')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Get requests assigned to a specific admin
  Stream<QuerySnapshot<Map<String, dynamic>>> getAssignedRequests({
    required String adminId,
    int limit = 50,
  }) {
    return _db
        .collection('application_requests')
        .where('assignedTo', isEqualTo: adminId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Get unassigned requests
  Stream<QuerySnapshot<Map<String, dynamic>>> getUnassignedRequests({
    int limit = 50,
  }) {
    return _db
        .collection('application_requests')
        .where('assignedTo', isEqualTo: '')
        .where('status', isEqualTo: 'new')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Get all universities
  Stream<QuerySnapshot<Map<String, dynamic>>> getUniversities({
    bool activeOnly = true,
    int limit = 100,
  }) {
    Query<Map<String, dynamic>> query = _db.collection('universities');
    
    if (activeOnly) {
      query = query.where('active', isEqualTo: true);
    }
    
    return query
        .orderBy('nameAr')
        .limit(limit)
        .snapshots();
  }

  /// Get payment statistics
  Future<Map<String, int>> getPaymentStats() async {
    try {
      final snapshot = await _db.collection('payments')
          .get()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('انتهت مهلة الانتظار - حاول مرة أخرى'),
          );
      final docs = snapshot.docs;
      
      int total = docs.length;
      int paid = docs.where((d) => d.data()['status'] == 'paid').length;
      int pending = docs.where((d) => d.data()['status'] == 'pending_verification').length;
      int rejected = docs.where((d) => d.data()['status'] == 'rejected').length;
      int required = docs.where((d) => d.data()['status'] == 'required').length;
      
      return {
        'total': total,
        'paid': paid,
        'pending': pending,
        'rejected': rejected,
        'required': required,
      };
    } catch (e) {
      throw Exception('Failed to get payment stats: $e');
    }
  }

  /// Get application statistics
  Future<Map<String, int>> getApplicationStats() async {
    try {
      final snapshot = await _db.collection('application_requests')
          .get()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('انتهت مهلة الانتظار - حاول مرة أخرى'),
          );
      final docs = snapshot.docs;
      
      int total = docs.length;
      int newCount = docs.where((d) => d.data()['status'] == 'new').length;
      int inProgress = docs.where((d) => d.data()['status'] == 'in_progress').length;
      int completed = docs.where((d) => d.data()['status'] == 'completed').length;
      int rejected = docs.where((d) => d.data()['status'] == 'rejected').length;
      
      return {
        'total': total,
        'new': newCount,
        'inProgress': inProgress,
        'completed': completed,
        'rejected': rejected,
      };
    } catch (e) {
      throw Exception('Failed to get application stats: $e');
    }
  }
}
