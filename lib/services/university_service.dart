import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/l10n/app_locale.dart';
import 'firebase_storage_service.dart';

class UniversityService {
  UniversityService._();
  static final UniversityService instance = UniversityService._();

  Future<String> uploadImage({
    required String uniId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final url = await FirebaseStorageService.instance.uploadFile(
      folder: 'universities/$uniId',
      fileName: fileName,
      bytes: bytes,
      contentType: 'image/jpeg',
    );
    return url;
  }

  /// Student qualifies if at least one college/major accepts their score.
  static bool matchesStudentScore(Map<String, dynamic> uni, int studentScore) {
    final majors = List<Map<String, dynamic>>.from(uni['majors'] ?? []);
    if (majors.isEmpty) {
      final legacy = uni['minScore'];
      if (legacy == null) return true;
      final n = legacy is num
          ? legacy.toDouble()
          : double.tryParse(legacy.toString());
      return n == null || studentScore >= n;
    }
    return majors.any((m) {
      final min = m['minScore'];
      if (min == null) return true;
      final n = min is num ? min.toDouble() : double.tryParse(min.toString());
      return n == null || studentScore >= n;
    });
  }

  static int? parsePercent(dynamic v) {
    if (v == null) return null;
    final n = v is num ? v.toInt() : int.tryParse(v.toString());
    if (n == null || n < 0 || n > 100) return null;
    return n;
  }

  static int? parseMoney(dynamic v) {
    if (v == null) return null;
    final n = v is num ? v.toInt() : int.tryParse(v.toString());
    if (n == null || n < 0 || n > 9999999) return null;
    return n;
  }

  static int? lowestMajorMinScore(Map<String, dynamic> uni) {
    final majors = List<Map<String, dynamic>>.from(uni['majors'] ?? []);
    int? lowest;
    for (final m in majors) {
      final n = parsePercent(m['minScore']);
      if (n == null) continue;
      if (lowest == null || n < lowest) lowest = n;
    }
    return lowest;
  }

  static (int?, int?) tuitionRange(Map<String, dynamic> uni) {
    final majors = List<Map<String, dynamic>>.from(uni['majors'] ?? []);
    if (majors.isEmpty) {
      return (uni['tuitionMin'] as int?, uni['tuitionMax'] as int?);
    }
    int? minF;
    int? maxF;
    for (final m in majors) {
      final n = parseMoney(m['fees']);
      if (n == null) continue;
      minF = minF == null ? n : (n < minF ? n : minF);
      maxF = maxF == null ? n : (n > maxF ? n : maxF);
    }
    return (minF, maxF);
  }

  Future<bool> addUniversity({
    required String name,
    required String nameEn,
    required String imageUrl,
    required String type,
    required List<Map> faculties,
  }) async {
    try {
      // Validate inputs
      if (name.isEmpty || imageUrl.isEmpty) {
        throw Exception(
          app.t('البيانات المطلوبة ناقصة', 'Required data is missing'),
        );
      }

      final db = FirebaseFirestore.instance;
      final adminId = FirebaseAuth.instance.currentUser?.uid;

      final universityRef = db.collection('universities').doc();

      await universityRef
          .set({
            'id': universityRef.id,
            'name': name,
            'nameEn': nameEn,
            'imageUrl': imageUrl,
            'type': type,
            'majors': faculties,
            'createdAt': FieldValue.serverTimestamp(),
            'createdBy': adminId,
            'active': true,
          })
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw TimeoutException(
              app.t('انتهت مهلة الانتظار', 'Request timed out'),
            ),
          );

      return true;
    } on TimeoutException {
      rethrow;
    } catch (e) {
      throw Exception(app.t('فشل الحفظ: $e', 'Failed to save: $e'));
    }
  }
}
