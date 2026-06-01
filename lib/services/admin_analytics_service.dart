import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AdminAnalyticsService {
  AdminAnalyticsService._();
  static final AdminAnalyticsService instance = AdminAnalyticsService._();

  final _db = FirebaseFirestore.instance;

  /// Get dashboard statistics
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      // Get total students
      final studentsSnapshot = await _db.collection('users').where('role', isEqualTo: 'student').get();
      final totalStudents = studentsSnapshot.docs.length;

      // Get application requests stats
      final requestsSnapshot = await _db.collection('application_requests').get();
      final totalRequests = requestsSnapshot.docs.length;
      final acceptedRequests = requestsSnapshot.docs.where((d) => d.data()['status'] == 'accepted').length;
      final pendingRequests = requestsSnapshot.docs.where((d) => d.data()['status'] == 'new' || d.data()['status'] == 'pending').length;
      final missingDocsRequests = requestsSnapshot.docs.where((d) => d.data()['status'] == 'missing_documents').length;

      // Get payment stats
      final paymentsSnapshot = await _db.collection('payments').get();
      final totalPayments = paymentsSnapshot.docs.length;
      final paidPayments = paymentsSnapshot.docs.where((d) => d.data()['status'] == 'paid').length;
      final pendingPayments = paymentsSnapshot.docs.where((d) => d.data()['status'] == 'pending_verification').length;

      // Get universities count
      final universitiesSnapshot = await _db.collection('universities').where('active', isEqualTo: true).get();
      final totalUniversities = universitiesSnapshot.docs.length;

      return {
        'totalStudents': totalStudents,
        'totalRequests': totalRequests,
        'acceptedRequests': acceptedRequests,
        'pendingRequests': pendingRequests,
        'missingDocsRequests': missingDocsRequests,
        'totalPayments': totalPayments,
        'paidPayments': paidPayments,
        'pendingPayments': pendingPayments,
        'totalUniversities': totalUniversities,
      };
    } catch (e) {
      debugPrint('Error getting dashboard stats: $e');
      throw Exception('Failed to get dashboard stats');
    }
  }

  /// Get revenue statistics
  Future<Map<String, dynamic>> getRevenueStats() async {
    try {
      final paymentsSnapshot = await _db.collection('payments').where('status', isEqualTo: 'paid').get();
      
      int totalRevenue = 0;
      for (var doc in paymentsSnapshot.docs) {
        final amount = doc.data()['amount'] as num?;
        if (amount != null) {
          totalRevenue += amount.toInt();
        }
      }

      // Get revenue by month
      final monthlyRevenue = <String, int>{};
      for (var doc in paymentsSnapshot.docs) {
        final submittedAt = doc.data()['submittedAt'] as Timestamp?;
        if (submittedAt != null) {
          final date = submittedAt.toDate();
          final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
          final amount = doc.data()['amount'] as num?;
          if (amount != null) {
            monthlyRevenue[monthKey] = (monthlyRevenue[monthKey] ?? 0) + amount.toInt();
          }
        }
      }

      return {
        'totalRevenue': totalRevenue,
        'monthlyRevenue': monthlyRevenue,
      };
    } catch (e) {
      debugPrint('Error getting revenue stats: $e');
      throw Exception('Failed to get revenue stats');
    }
  }

  /// Get top universities by applications
  Future<List<Map<String, dynamic>>> getTopUniversities({int limit = 10}) async {
    try {
      final applicationsSnapshot = await _db.collection('applications').get();
      
      final universityCounts = <String, int>{};
      for (var doc in applicationsSnapshot.docs) {
        final universityId = doc.data()['universityId']?.toString();
        if (universityId != null) {
          universityCounts[universityId] = (universityCounts[universityId] ?? 0) + 1;
        }
      }

      // Get university details
      final topUniversities = <Map<String, dynamic>>[];
      final sortedUniversities = universityCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      for (var entry in sortedUniversities.take(limit)) {
        final universityDoc = await _db.collection('universities').doc(entry.key).get();
        if (universityDoc.exists) {
          topUniversities.add({
            'id': universityDoc.id,
            'name': universityDoc.data()?['nameAr'] ?? universityDoc.data()?['name'] ?? 'Unknown',
            'applications': entry.value,
          });
        }
      }

      return topUniversities;
    } catch (e) {
      debugPrint('Error getting top universities: $e');
      throw Exception('Failed to get top universities');
    }
  }

  /// Get conversion rate (accepted / total requests)
  Future<double> getConversionRate() async {
    try {
      final requestsSnapshot = await _db.collection('application_requests').get();
      final totalRequests = requestsSnapshot.docs.length;
      
      if (totalRequests == 0) return 0.0;
      
      final acceptedRequests = requestsSnapshot.docs.where((d) => d.data()['status'] == 'accepted').length;
      return (acceptedRequests / totalRequests) * 100;
    } catch (e) {
      debugPrint('Error getting conversion rate: $e');
      throw Exception('Failed to get conversion rate');
    }
  }

  /// Stream for real-time dashboard stats
  Stream<Map<String, dynamic>> streamDashboardStats() {
    return _db.collection('application_requests').snapshots().asyncMap((_) async {
      return await getDashboardStats();
    });
  }
}
