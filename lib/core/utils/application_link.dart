import 'package:cloud_firestore/cloud_firestore.dart';

import '../l10n/localized_field.dart';

/// Links documents/payments to applications; supports legacy rows without applicationId.
abstract final class ApplicationLink {
  static List<QueryDocumentSnapshot<Map<String, dynamic>>> sortApplications(
    Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final list = docs.toList();
    list.sort((a, b) {
      final ta = a.data()['createdAt'];
      final tb = b.data()['createdAt'];
      if (ta is Timestamp && tb is Timestamp) return ta.compareTo(tb);
      return 0;
    });
    return list;
  }

  /// Legacy docs/payments without applicationId attach to the student's oldest application.
  static String? legacyApplicationId(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> applications,
  ) {
    if (applications.isEmpty) return null;
    return sortApplications(applications).first.id;
  }

  static bool matchesApplication(
    Map<String, dynamic> item,
    String applicationId,
    String? legacyApplicationId,
  ) {
    final aid = item['applicationId']?.toString();
    if (aid != null && aid.isNotEmpty) return aid == applicationId;
    return legacyApplicationId == applicationId;
  }

  static List<QueryDocumentSnapshot<Map<String, dynamic>>> filterDocuments(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> allDocs,
    String applicationId,
    String? legacyId,
  ) {
    return allDocs
        .where((d) => matchesApplication(d.data(), applicationId, legacyId))
        .toList();
  }

  static List<QueryDocumentSnapshot<Map<String, dynamic>>> filterPayments(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> allPayments,
    String applicationId,
    String? legacyId,
  ) {
    return allPayments
        .where((d) => matchesApplication(d.data(), applicationId, legacyId))
        .toList();
  }

  static String applicationLabel(Map<String, dynamic> app) {
    final uni = L10n.applicationUniversity(app);
    final major = L10n.applicationMajor(app);
    if (uni.isNotEmpty && major.isNotEmpty) return '$uni — $major';
    if (uni.isNotEmpty) return uni;
    return major;
  }
}
