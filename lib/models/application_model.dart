import 'package:cloud_firestore/cloud_firestore.dart';

class StudentApplication {
  final String id;
  final String firstName;
  final String lastName;
  final String rollNumber;
  final String phoneNumber;
  final String studentId;
  final String selectedUniversity;
  final DateTime timestamp;
  final String status;

  StudentApplication({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.rollNumber,
    required this.phoneNumber,
    required this.studentId,
    required this.selectedUniversity,
    required this.timestamp,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'rollNumber': rollNumber,
      'phoneNumber': phoneNumber,
      'studentId': studentId,
      'selectedUniversity': selectedUniversity,
      'timestamp': timestamp,
      'status': status,
    };
  }

  factory StudentApplication.fromMap(Map<String, dynamic> map, String docId) {
    return StudentApplication(
      id: docId,
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      rollNumber: map['rollNumber'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      studentId: map['studentId'] ?? '',
      selectedUniversity: map['selectedUniversity'] ?? '',
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: map['status'] ?? 'pending',
    );
  }
}

class AdminNotification {
  final String id;
  final String studentName;
  final String university;
  final String rollNumber;
  final DateTime timestamp;
  final bool read;
  final String type;

  AdminNotification({
    required this.id,
    required this.studentName,
    required this.university,
    required this.rollNumber,
    required this.timestamp,
    this.read = false,
    this.type = 'new_application',
  });

  Map<String, dynamic> toMap() {
    return {
      'studentName': studentName,
      'university': university,
      'rollNumber': rollNumber,
      'timestamp': timestamp,
      'read': read,
      'type': type,
    };
  }

  factory AdminNotification.fromMap(Map<String, dynamic> map, String docId) {
    return AdminNotification(
      id: docId,
      studentName: map['studentName'] ?? '',
      university: map['university'] ?? '',
      rollNumber: map['rollNumber'] ?? '',
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      read: map['read'] ?? false,
      type: map['type'] ?? 'new_application',
    );
  }
}
