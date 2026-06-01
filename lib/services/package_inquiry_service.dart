import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/application_fees.dart';
import '../core/constants/gouni_packages.dart';
import '../core/l10n/app_locale.dart';
import 'chat_service.dart';

class PackageInquiryResult {
  final String requestId;
  final String? paymentId;
  final int? amount;

  const PackageInquiryResult({
    required this.requestId,
    this.paymentId,
    this.amount,
  });
}

/// Student selects a GoUni service package — notify office + optional payment row.
class PackageInquiryService {
  PackageInquiryService._();
  static final PackageInquiryService instance = PackageInquiryService._();

  final _db = FirebaseFirestore.instance;

  int? _packageAmount(GoUniPackage package) {
    if (package.priceAmount != null) return package.priceAmount;
    if (package.id == GoUniPackageId.vip) return 7499;
    return null;
  }

  Future<PackageInquiryResult> selectPackage({
    required GoUniPackage package,
    required String studentName,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null)
      throw StateError(app.t('يجب تسجيل الدخول', 'Please sign in'));

    final amount = _packageAmount(package);
    final packageName = package.name;

    final reqRef = await _db.collection('application_requests').add({
      'studentId': uid,
      'studentName': studentName,
      'requestType': 'package',
      'packageId': package.id.name,
      'packageName': packageName,
      'packageNameAr': package.nameAr,
      'packageNameEn': package.nameEn,
      'packageAmount': amount,
      'message': app.t(
        'طلب اختيار باقة: $packageName',
        'Package selection: $packageName',
      ),
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
    });

    String? paymentId;
    if (amount != null && amount > 0) {
      final label = app.t(
        'باقة GoUni — $packageName',
        'GoUni package — $packageName',
      );
      final payRef = await _db.collection('payments').add({
        'studentId': uid,
        'label': label,
        'labelAr': 'باقة GoUni — ${package.nameAr}',
        'labelEn': 'GoUni package — ${package.nameEn}',
        'amount': amount,
        'status': 'required',
        'type': 'gouni_package',
        'packageId': package.id.name,
        'requestId': reqRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
      paymentId = payRef.id;
    }

    await ChatService.instance.sendStudentMessage(
      threadId: uid,
      senderId: uid,
      studentName: studentName,
      text: app.t(
        '🎁 اختيار باقة: $packageName${amount != null ? '\n${ApplicationFees.formatAmount(amount)}' : ''}',
        '🎁 Package selected: $packageName${amount != null ? '\n${ApplicationFees.formatAmount(amount)}' : ''}',
      ),
    );

    return PackageInquiryResult(
      requestId: reqRef.id,
      paymentId: paymentId,
      amount: amount,
    );
  }
}
