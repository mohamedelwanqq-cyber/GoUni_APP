import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/auth_service.dart';
import '../router/app_routes.dart';

/// Routes user after email login based on role.
void navigateAfterAuth(BuildContext context, Map<String, dynamic> data) {
  if (data['role'] == 'admin') {
    context.go(AppRoutes.admin);
    return;
  }
  if (!AuthService.hasPasswordSet(data)) {
    context.go(AppRoutes.setPassword);
    return;
  }
  final name = data['name']?.toString().trim() ?? '';
  if (name.isNotEmpty || data['profileComplete'] == true) {
    context.go(AppRoutes.student, extra: data);
    return;
  }
  context.go(
    AppRoutes.completeProfile,
    extra: {'phoneE164': data['phoneE164']?.toString() ?? ''},
  );
}

Future<Map<String, dynamic>> resolveUserAfterLogin({
  required String uid,
}) async {
  final data = await AuthService.instance.getUserProfile(uid);
  if (data != null) return data;
  throw Exception('User profile not found');
}
