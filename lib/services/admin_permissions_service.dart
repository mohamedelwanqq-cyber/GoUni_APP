import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// صلاحيات لوحة الأدمن: super (كامل) | agent (موظف استقبال) | staff (أوراق فقط).
class AdminPermissions {
  final String role; // 'super', 'agent', 'staff'

  const AdminPermissions({this.role = 'staff'});

  bool get isSuperAdmin => role == 'super';
  bool get isAgent => role == 'agent';
  bool get isStaff => role == 'staff';

  bool get canManageUniversities => isSuperAdmin;
  bool get canAddStudents => isSuperAdmin || isAgent;
  bool get canAddApplications => isSuperAdmin || isAgent;
  bool get canManageTeam => isSuperAdmin;
  bool get canViewStudents => true;
  bool get canViewChat => true;
  bool get canVerifyPayments => isSuperAdmin;
  bool get canTakeRequests => isSuperAdmin || isAgent;

  static AdminPermissions fromUserData(Map<String, dynamic>? data) {
    if (data == null || data['role'] != 'admin') {
      return const AdminPermissions(role: 'staff');
    }
    final level = data['adminRole']?.toString() ?? 'super';
    return AdminPermissions(role: level);
  }

  static Future<AdminPermissions> loadCurrent() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const AdminPermissions(role: 'staff');
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return fromUserData(doc.data());
  }

  static Stream<AdminPermissions> watchCurrent() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value(const AdminPermissions(role: 'staff'));
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((s) => fromUserData(s.data()));
  }
}
