import 'package:flutter/material.dart' show IconData, Icons;

import '../l10n/app_locale.dart';

/// Fixed document slots — shown immediately when student opens أوراقي.
class RequiredDocumentType {
  final String docType;
  final String emoji;
  final IconData icon;

  const RequiredDocumentType(this.docType, this.emoji, this.icon);

  String get nameAr {
    switch (docType) {
      case 'birth_cert':
        return 'شهادة الميلاد';
      case 'personal_photo':
        return 'الصورة الشخصية';
      case 'national_id':
        return 'البطاقة الشخصية';
      case 'guardian_id':
        return 'بطاقة ولي الأمر';
      case 'thanaweya':
        return 'شهادة الثانوية';
      default:
        return docType;
    }
  }

  String get nameEn {
    switch (docType) {
      case 'birth_cert':
        return 'Birth Certificate';
      case 'personal_photo':
        return 'Personal Photo';
      case 'national_id':
        return 'National ID';
      case 'guardian_id':
        return 'Guardian ID';
      case 'thanaweya':
        return 'High School Certificate';
      default:
        return docType;
    }
  }

  String get name => app.t(nameAr, nameEn);
}

const kRequiredDocuments = [
  RequiredDocumentType('birth_cert', '📋', Icons.assignment_outlined),
  RequiredDocumentType('personal_photo', '📷', Icons.face_outlined),
  RequiredDocumentType('national_id', '🪪', Icons.badge_outlined),
  RequiredDocumentType('guardian_id', '👨‍👩‍👧', Icons.family_restroom_outlined),
  RequiredDocumentType('thanaweya', '🎓', Icons.school_outlined),
];
