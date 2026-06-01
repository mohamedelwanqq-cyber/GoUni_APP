import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants/required_documents.dart';
import '../core/l10n/app_locale.dart';
import '../core/l10n/app_strings.dart';
import 'application_progress_service.dart';
import 'cloudinary_service.dart';

class DocumentService {
  DocumentService._();
  static final DocumentService instance = DocumentService._();

  final _db = FirebaseFirestore.instance;

  static Map<String, String> _docNameFields(RequiredDocumentType req) => {
    'name': req.nameAr,
    'nameAr': req.nameAr,
    'nameEn': req.nameEn,
  };

  Stream<QuerySnapshot<Map<String, dynamic>>> watchStudentDocuments(
    String? uid,
  ) {
    if (uid == null) {
      return const Stream.empty();
    }
    return _db
        .collection('documents')
        .where('studentId', isEqualTo: uid)
        .snapshots();
  }

  /// Creates missing slots for all required document types (legacy, no applicationId).
  Future<void> ensureRequiredDocuments() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final existing = await _db
        .collection('documents')
        .where('studentId', isEqualTo: uid)
        .get();
    final existingTypes = existing.docs
        .map((d) => d.data()['docType'] as String?)
        .whereType<String>()
        .toSet();

    for (final req in kRequiredDocuments) {
      if (existingTypes.contains(req.docType)) continue;
      await _db.collection('documents').add({
        'studentId': uid,
        'docType': req.docType,
        ..._docNameFields(req),
        'emoji': req.emoji,
        'status': 'missing',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Required document slots for an application — one slot per [docType] per student.
  Future<void> ensureRequiredDocumentsForApplication(
    String applicationId,
  ) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final existing = await _db
        .collection('documents')
        .where('studentId', isEqualTo: uid)
        .get();

    for (final req in kRequiredDocuments) {
      QueryDocumentSnapshot<Map<String, dynamic>>? linked;
      QueryDocumentSnapshot<Map<String, dynamic>>? legacy;
      for (final d in existing.docs) {
        if (d.data()['docType'] != req.docType) continue;
        final aid = d.data()['applicationId']?.toString() ?? '';
        if (aid == applicationId) {
          linked = d;
          break;
        }
        if (aid.isEmpty) legacy ??= d;
      }
      final existingDoc = linked ?? legacy;
      if (existingDoc != null) {
        final aid = existingDoc.data()['applicationId']?.toString() ?? '';
        if (aid.isEmpty) {
          await existingDoc.reference.update({'applicationId': applicationId});
        }
        continue;
      }
      await _db.collection('documents').add({
        'studentId': uid,
        'applicationId': applicationId,
        'docType': req.docType,
        ..._docNameFields(req),
        'emoji': req.emoji,
        'status': 'missing',
        'note': app.t(
          'ارفع صورة واضحة للمستند',
          'Upload a clear photo of this document',
        ),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<String> getOrCreateDocId(String docType) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final req = kRequiredDocuments.firstWhere((r) => r.docType == docType);
    final existing = await _db
        .collection('documents')
        .where('studentId', isEqualTo: uid)
        .where('docType', isEqualTo: docType)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return existing.docs.first.id;
    final ref = await _db.collection('documents').add({
      'studentId': uid,
      'docType': docType,
      ..._docNameFields(req),
      'emoji': req.emoji,
      'status': 'missing',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> uploadDocumentFile({
    required String documentId,
    required String fileName,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(AppStrings.notAuthenticated);

    final uploaded = await CloudinaryService.instance.upload(
      bytes: bytes,
      fileName: fileName,
      folder: 'gouni/documents/$uid/$documentId',
      contentType: contentType,
    );

    await _db.collection('documents').doc(documentId).update({
      'fileUrl': uploaded.secureUrl,
      'cloudinaryPublicId': uploaded.publicId,
      'status': 'uploaded',
      'uploadedAt': FieldValue.serverTimestamp(),
    });

    await ApplicationProgressService.instance.syncForStudent(uid);
  }
}
