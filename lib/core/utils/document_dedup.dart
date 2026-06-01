import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/required_documents.dart';

/// One row per [docType] for UI — keeps the best copy when Firestore has duplicates.
List<QueryDocumentSnapshot<Map<String, dynamic>>> uniqueDocumentsByType(
  List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
) {
  final winners = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
  final extras = <QueryDocumentSnapshot<Map<String, dynamic>>>[];

  for (final doc in docs) {
    final type = doc.data()['docType']?.toString();
    if (type == null || type.isEmpty) {
      extras.add(doc);
      continue;
    }
    final current = winners[type];
    if (current == null ||
        _documentPriority(doc.data()) > _documentPriority(current.data())) {
      winners[type] = doc;
    }
  }

  final ordered = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
  for (final req in kRequiredDocuments) {
    final picked = winners.remove(req.docType);
    if (picked != null) ordered.add(picked);
  }
  ordered.addAll(winners.values);
  ordered.addAll(extras);
  return ordered;
}

int _documentPriority(Map<String, dynamic> data) {
  var score = 0;
  final url = data['fileUrl']?.toString();
  if (url != null && url.isNotEmpty) score += 1000;
  switch (data['status']?.toString()) {
    case 'done':
      score += 100;
    case 'uploaded':
      score += 80;
    case 'review':
      score += 60;
    default:
      break;
  }
  final uploaded = data['uploadedAt'];
  final created = data['createdAt'];
  final ts = uploaded is Timestamp
      ? uploaded
      : (created is Timestamp ? created : null);
  if (ts != null) score += ts.millisecondsSinceEpoch % 1000000;
  return score;
}
