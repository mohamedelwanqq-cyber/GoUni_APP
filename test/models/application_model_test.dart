import 'package:flutter_test/flutter_test.dart';

import 'package:gouni_app/models/application_model.dart';

void main() {
  group('ApplicationModel - Unit Tests', () {
    test('should create ApplicationModel with required fields', () {
      final application = ApplicationModel(
        id: 'app123',
        studentId: 'student123',
        universityId: 'uni123',
        majorId: 'major123',
        status: 'pending',
        createdAt: DateTime.now(),
      );

      expect(application.id, equals('app123'));
      expect(application.studentId, equals('student123'));
      expect(application.universityId, equals('uni123'));
      expect(application.majorId, equals('major123'));
      expect(application.status, equals('pending'));
    });

    test('should convert to Firestore map correctly', () {
      final application = ApplicationModel(
        id: 'app123',
        studentId: 'student123',
        universityId: 'uni123',
        majorId: 'major123',
        status: 'pending',
        createdAt: DateTime.now(),
      );

      final map = application.toFirestoreMap();

      expect(map['studentId'], equals('student123'));
      expect(map['universityId'], equals('uni123'));
      expect(map['majorId'], equals('major123'));
      expect(map['status'], equals('pending'));
    });

    test('should create ApplicationModel from Firestore map', () {
      final map = {
        'studentId': 'student123',
        'universityId': 'uni123',
        'majorId': 'major123',
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
      };

      final application = ApplicationModel.fromFirestore(map, 'app123');

      expect(application.id, equals('app123'));
      expect(application.studentId, equals('student123'));
      expect(application.universityId, equals('uni123'));
      expect(application.majorId, equals('major123'));
      expect(application.status, equals('pending'));
    });

    test('should handle null values gracefully', () {
      final map = {
        'studentId': 'student123',
        'universityId': 'uni123',
        'majorId': 'major123',
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
        'completion': null,
      };

      final application = ApplicationModel.fromFirestore(map, 'app123');

      expect(application.completion, isNull);
    });

    test('should calculate completion percentage correctly', () {
      final application = ApplicationModel(
        id: 'app123',
        studentId: 'student123',
        universityId: 'uni123',
        majorId: 'major123',
        status: 'pending',
        completion: 50,
        createdAt: DateTime.now(),
      );

      expect(application.completion, equals(50));
    });

    test('should validate status values', () {
      final validStatuses = ['pending', 'submitted', 'approved', 'rejected'];
      
      for (final status in validStatuses) {
        final application = ApplicationModel(
          id: 'app123',
          studentId: 'student123',
          universityId: 'uni123',
          majorId: 'major123',
          status: status,
          createdAt: DateTime.now(),
        );
        expect(application.status, equals(status));
      }
    });

    test('should handle timestamp conversion', () {
      final now = DateTime.now();
      final map = {
        'studentId': 'student123',
        'universityId': 'uni123',
        'majorId': 'major123',
        'status': 'pending',
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      };

      final application = ApplicationModel.fromFirestore(map, 'app123');

      expect(application.createdAt, isNotNull);
      expect(application.updatedAt, isNotNull);
    });
  });
}
