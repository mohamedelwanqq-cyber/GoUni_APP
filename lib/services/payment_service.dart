import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/l10n/app_strings.dart';
import 'cloudinary_service.dart';

class PaymentService {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> watchStudentPayments(
    String? uid,
  ) {
    if (uid == null) return const Stream.empty();
    return _db
        .collection('payments')
        .where('studentId', isEqualTo: uid)
        .snapshots();
  }

  Future<void> submitPayment({
    required String paymentDocId,
    required String paymentMethod,
    required String paymentReference,
    String? paymentNote,
    Uint8List? receiptBytes,
    String? receiptFileName,
    String? receiptContentType,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(AppStrings.notAuthenticated);

    final updates = <String, dynamic>{
      'paymentMethod': paymentMethod,
      'paymentReference': paymentReference,
      'status': 'pending_verification',
      'submittedAt': FieldValue.serverTimestamp(),
    };
    if (paymentNote != null && paymentNote.isNotEmpty) {
      updates['paymentNote'] = paymentNote;
    }

    if (receiptBytes != null && receiptFileName != null) {
      final uploaded = await CloudinaryService.instance.upload(
        bytes: receiptBytes,
        fileName: receiptFileName,
        folder: 'gouni/receipts/$uid/$paymentDocId',
        contentType: receiptContentType,
      );
      updates['receiptUrl'] = uploaded.secureUrl;
      updates['receiptCloudinaryId'] = uploaded.publicId;
    }

    await _db.collection('payments').doc(paymentDocId).update(updates);
  }

  Future<void> uploadReceipt({
    required String paymentDocId,
    required String fileName,
    required Uint8List bytes,
    required String contentType,
  }) async {
    await submitPayment(
      paymentDocId: paymentDocId,
      paymentMethod: 'manual',
      paymentReference: '',
      receiptBytes: bytes,
      receiptFileName: fileName,
      receiptContentType: contentType,
    );
  }

  Future<void> submitVisaPayment({
    required String paymentDocId,
    required String cardLast4,
    required bool otpVerified,
    String? cardholderName,
  }) async {
    await _db.collection('payments').doc(paymentDocId).update({
      'paymentMethod': 'visa',
      'cardLast4': cardLast4,
      'cardholderName': cardholderName ?? '',
      'otpVerified': otpVerified,
      'status': 'pending_verification',
      'submittedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> verifyPayment(
    String paymentDocId, {
    required bool approved,
  }) async {
    await _db.collection('payments').doc(paymentDocId).update({
      'status': approved ? 'paid' : 'rejected',
      'verifiedAt': FieldValue.serverTimestamp(),
    });
  }
}
