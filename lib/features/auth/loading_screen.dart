import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_navigation.dart';
import '../../core/router/app_routes.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/auth_service.dart';
import '../../shared/widgets/cyber_ui.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) context.go(AppRoutes.login);
      return;
    }
    try {
      final data = await AuthService.instance.getUserProfile(user.uid);
      if (!mounted) return;
      if (data == null) {
        await FirebaseAuth.instance.signOut();
        if (mounted) context.go(AppRoutes.login);
        return;
      }
      navigateAfterAuth(context, data);
    } catch (_) {
      if (mounted) context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CyberBackground(
        child: CyberLoading(
          message: app.t('جاري تحميل مساحتك...', 'Loading your workspace...'),
        ),
      ),
    );
  }
}
