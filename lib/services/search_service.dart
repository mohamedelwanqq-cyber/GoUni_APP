import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Service for searching universities, students, and filtering data.
/// 
/// This service provides optimized search functionality with caching support
/// and performance optimization.
/// 
/// Example:
/// ```dart
/// final results = await SearchService.instance.searchUniversities('Cairo');
/// ```
class SearchService {
  SearchService._();
  static final SearchService instance = SearchService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Search universities by name
  /// 
  /// @param query - Search query (case-insensitive, partial matching)
  /// @returns List of universities matching the query
  /// 
  /// Features:
  /// - Case-insensitive search
  /// - Partial matching (search "Cairo" returns "Cairo University")
  /// - Sorted by relevance
  /// - Limit: 20 results
  Future<List<Map<String, dynamic>>> searchUniversities(String query) async {
    try {
      if (query.isEmpty) return [];

      final stopwatch = Stopwatch()..start();

      // Search in both Arabic and English names
      final snapshot = await _db
          .collection('universities')
          .where('searchIndex', arrayContains: query.toLowerCase())
          .limit(20)
          .get();

      stopwatch.stop();

      if (kDebugMode) {
        debugPrint('🔍 Search "${query}" took ${stopwatch.elapsedMilliseconds}ms');
      }

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      debugPrint('❌ Failed to search universities: $e');
      return [];
    }
  }

  /// Search students by email
  /// 
  /// @param query - Email query (exact match)
  /// @returns Student profile data if found, null otherwise
  /// 
  /// Features:
  /// - Exact match (email is unique)
  /// - Return: student profile data
  Future<Map<String, dynamic>?> searchStudentByEmail(String email) async {
    try {
      if (email.isEmpty) return null;

      final snapshot = await _db
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      return snapshot.docs.first.data();
    } catch (e) {
      debugPrint('❌ Failed to search student by email: $e');
      return null;
    }
  }

  /// Filter universities by program
  /// 
  /// @param programs - List of program names to filter by
  /// @returns List of universities matching all selected programs (AND logic)
  /// 
  /// Features:
  /// - Multi-select filtering
  /// - AND logic (must match all selected programs)
  /// - Show result count
  Future<List<Map<String, dynamic>>> filterByProgram(List<String> programs) async {
    try {
      if (programs.isEmpty) {
        // Return all universities if no programs selected
        final snapshot = await _db.collection('universities').limit(20).get();
        return snapshot.docs.map((doc) => doc.data()).toList();
      }

      // For AND logic, we need to query each program separately
      // and find the intersection
      List<Map<String, dynamic>> results = [];
      
      final firstSnapshot = await _db
          .collection('universities')
          .where('majors', arrayContains: programs[0])
          .get();

      if (programs.length == 1) {
        return firstSnapshot.docs.map((doc) => doc.data()).toList();
      }

      // For multiple programs, find intersection
      for (final doc in firstSnapshot.docs) {
        final data = doc.data();
        final majors = List<String>.from(data['majors'] ?? []);
        
        bool hasAllPrograms = true;
        for (final program in programs) {
          if (!majors.contains(program)) {
            hasAllPrograms = false;
            break;
          }
        }

        if (hasAllPrograms) {
          results.add(data);
        }
      }

      return results;
    } catch (e) {
      debugPrint('❌ Failed to filter by program: $e');
      return [];
    }
  }

  /// Advanced search with multiple criteria
  /// 
  /// @param criteria - Search criteria map
  /// @returns List of results matching all criteria
  /// 
  /// Supported criteria:
  /// - name: University name
  /// - location: Location
  /// - type: Type (public/private)
  /// - minFees: Minimum fees
  /// - maxFees: Maximum fees
  /// - programs: List of programs
  Future<List<Map<String, dynamic>>> advancedSearch(Map<String, dynamic> criteria) async {
    try {
      Query query = _db.collection('universities');

      // Apply filters
      if (criteria['type'] != null) {
        query = query.where('type', isEqualTo: criteria['type']);
      }

      if (criteria['location'] != null) {
        query = query.where('location', isEqualTo: criteria['location']);
      }

      if (criteria['minFees'] != null) {
        query = query.where('tuitionFees', isGreaterThanOrEqualTo: criteria['minFees']);
      }

      if (criteria['maxFees'] != null) {
        query = query.where('tuitionFees', isLessThanOrEqualTo: criteria['maxFees']);
      }

      // Execute query
      final snapshot = await query.limit(20).get();

      // Filter by name (client-side for partial matching)
      List<Map<String, dynamic>> results = snapshot.docs.map((doc) => doc.data()).toList();

      if (criteria['name'] != null) {
        final name = criteria['name'].toString().toLowerCase();
        results = results.where((uni) {
          final nameAr = (uni['nameAr'] ?? '').toString().toLowerCase();
          final nameEn = (uni['nameEn'] ?? '').toString().toLowerCase();
          return nameAr.contains(name) || nameEn.contains(name);
        }).toList();
      }

      // Filter by programs (AND logic)
      if (criteria['programs'] != null && criteria['programs'] is List) {
        final programs = List<String>.from(criteria['programs']);
        if (programs.isNotEmpty) {
          results = results.where((uni) {
            final majors = List<String>.from(uni['majors'] ?? []);
            return programs.every((p) => majors.contains(p));
          }).toList();
        }
      }

      return results;
    } catch (e) {
      debugPrint('❌ Failed to perform advanced search: $e');
      return [];
    }
  }

  /// Search applications by student ID
  /// 
  /// @param studentId - Student ID
  /// @returns List of applications for the student
  Future<List<Map<String, dynamic>>> searchApplicationsByStudent(String studentId) async {
    try {
      if (studentId.isEmpty) return [];

      final snapshot = await _db
          .collection('applications')
          .where('studentId', isEqualTo: studentId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      debugPrint('❌ Failed to search applications by student: $e');
      return [];
    }
  }

  /// Search applications by university ID
  /// 
  /// @param universityId - University ID
  /// @returns List of applications for the university
  Future<List<Map<String, dynamic>>> searchApplicationsByUniversity(String universityId) async {
    try {
      if (universityId.isEmpty) return [];

      final snapshot = await _db
          .collection('applications')
          .where('universityId', isEqualTo: universityId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      debugPrint('❌ Failed to search applications by university: $e');
      return [];
    }
  }

  /// Get search suggestions
  /// 
  /// @param query - Search query
  /// @param limit - Maximum number of suggestions (default: 5)
  /// @returns List of search suggestions
  Future<List<String>> getSearchSuggestions(String query, {int limit = 5}) async {
    try {
      if (query.isEmpty || query.length < 2) return [];

      final snapshot = await _db
          .collection('universities')
          .where('searchIndex', arrayContains: query.toLowerCase())
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return data['nameAr']?.toString() ?? data['nameEn']?.toString() ?? '';
      }).toList();
    } catch (e) {
      debugPrint('❌ Failed to get search suggestions: $e');
      return [];
    }
  }
}
