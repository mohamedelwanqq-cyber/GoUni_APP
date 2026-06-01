import 'package:flutter/material.dart';

PageRoute<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (_, _, _) => Material(
        type: MaterialType.transparency,
        child: page,
      ),
      transitionsBuilder: (_, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 500),
    );

PageRoute<T> slideRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (_, _, _) => Material(
        type: MaterialType.transparency,
        child: page,
      ),
      transitionsBuilder: (_, anim, _, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
      transitionDuration: const Duration(milliseconds: 400),
    );
