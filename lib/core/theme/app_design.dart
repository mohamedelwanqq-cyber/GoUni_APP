import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Shared radii, motion, 3D depth & glass for GoUni.
abstract final class AppDesign {
  static const radiusCard = 20.0;
  static const radiusButton = 14.0;
  static const radiusBadge = 10.0;
  static const radiusNav = 28.0;
  static const duration = Duration(milliseconds: 380);
  static const curve = Curves.easeOutCubic;

  static List<BoxShadow> depthShadow({double lift = 12}) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.75),
          blurRadius: lift,
          offset: Offset(0, lift * 0.5),
        ),
        BoxShadow(
          color: kHighlight.withValues(alpha: 0.04),
          blurRadius: 1,
          offset: const Offset(0, -1),
        ),
      ];

  static List<BoxShadow> glowShadow(Color color, {double blur = 24}) =>
      depthShadow(lift: blur * 0.5);

  static List<BoxShadow> cardShadow = depthShadow(lift: 16);

  static BoxDecoration cardDecoration({Color? borderColor}) => BoxDecoration(
        color: kSurface3D,
        borderRadius: BorderRadius.circular(radiusCard),
        border: Border.all(color: borderColor ?? kDarkBorder),
        boxShadow: cardShadow,
      );

  static BoxDecoration glassDecoration({
    double radius = radiusCard,
    Color? borderColor,
  }) =>
      BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: (borderColor ?? kHighlight).withValues(alpha: 0.14),
        ),
        color: kSurface3D.withValues(alpha: 0.92),
        boxShadow: depthShadow(lift: 10),
      );

  static const gradientHeader = LinearGradient(
    colors: [Color(0xFF121212), kVoidBlack],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  static LinearGradient get headerGradient => gradientHeader;

  static Widget glass({
    required Widget child,
    double radius = radiusCard,
    double blur = 12,
    EdgeInsetsGeometry? padding,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: glassDecoration(radius: radius),
          child: child,
        ),
      ),
    );
  }
}
