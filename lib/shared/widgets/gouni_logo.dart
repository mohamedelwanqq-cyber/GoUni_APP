import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class GouniLogo extends StatelessWidget {
  final double size;
  final double fontSize;

  const GouniLogo({super.key, this.size = 80, this.fontSize = 28});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kGold, kGoldLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: kGold.withValues(alpha: 0.4),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Center(
        child: Text(
          'GU',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: kNavy,
          ),
        ),
      ),
    );
  }
}
