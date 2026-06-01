import '../constants/required_documents.dart';
import '../l10n/app_locale.dart';
import '../l10n/localized_field.dart';

/// Localized document title from Firestore row.
String documentDisplayTitle(Map<String, dynamic> data) {
  final localized = L10n.documentName(data);
  if (localized.isNotEmpty) return localized;
  final name = data['name']?.toString().trim();
  if (name != null && name.isNotEmpty) return name;
  final docType = data['docType']?.toString();
  if (docType != null) {
    for (final req in kRequiredDocuments) {
      if (req.docType == docType) return req.name;
    }
  }
  return app.t('مستند', 'Document');
}
