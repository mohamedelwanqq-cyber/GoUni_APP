import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'package:google_fonts/google_fonts.dart';



import '../../core/auth/auth_navigation.dart';

import '../../core/constants/app_colors.dart';

import '../../core/l10n/app_locale.dart';

import '../../core/router/app_routes.dart';

import '../../services/auth_service.dart';

import '../../shared/widgets/cyber_ui.dart';

import '../../shared/widgets/scene_3d.dart';



class SplashScreen extends StatefulWidget {

  const SplashScreen({super.key});



  @override

  State<SplashScreen> createState() => _SplashScreenState();

}



class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {

  late AnimationController _logoCtrl;

  late AnimationController _textCtrl;

  late Animation<double> _logoFade;

  late Animation<double> _textFade;



  @override

  void initState() {

    super.initState();

    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

    _textCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

    _logoFade = Tween<double>(begin: 0, end: 1).animate(_logoCtrl);

    _textFade = Tween<double>(begin: 0, end: 1).animate(_textCtrl);

    _logoCtrl.forward().then((_) => _textCtrl.forward());

    _navigateWhenReady();

  }



  Future<void> _navigateWhenReady() async {

    final minSplash = Future<void>.delayed(const Duration(milliseconds: 900));

    final user = FirebaseAuth.instance.currentUser;



    Map<String, dynamic>? profile;

    if (user != null) {

      try {

        profile = await AuthService.instance.getUserProfile(user.uid);

      } catch (_) {

        profile = null;

      }

    }



    await minSplash;

    if (!mounted) return;



    if (user == null) {

      context.go(AppRoutes.login);

      return;

    }



    if (profile == null) {

      context.go(AppRoutes.loading);

      return;

    }



    navigateAfterAuth(context, profile);

  }



  @override

  void dispose() {

    _logoCtrl.dispose();

    _textCtrl.dispose();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: kVoidBlack,

      body: CyberBackground(

        child: Center(

          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              FadeTransition(

                opacity: _logoFade,

                child: const Hero3DModel(width: 240, height: 200),

              ),

              const SizedBox(height: 32),

              FadeTransition(

                opacity: _textFade,

                child: Column(

                  children: [

                    Text(

                      'GoUni',

                      style: GoogleFonts.cairo(

                        fontSize: 42,

                        fontWeight: FontWeight.w800,

                        color: kTextPrimary,

                        letterSpacing: 1.2,

                      ),

                    ),

                    const SizedBox(height: 10),

                    Text(

                      app.t('منصة التقديم للجامعات', 'University Application Platform'),

                      style: GoogleFonts.cairo(fontSize: 15, color: kTextSecondary),

                    ),

                  ],

                ),

              ),

              const SizedBox(height: 48),

              FadeTransition(

                opacity: _textFade,

                child: SizedBox(

                  width: 32,

                  height: 32,

                  child: CircularProgressIndicator(

                    color: kHighlight.withValues(alpha: 0.7),

                    strokeWidth: 2,

                  ),

                ),

              ),

            ],

          ),

        ),

      ),

    );

  }

}


