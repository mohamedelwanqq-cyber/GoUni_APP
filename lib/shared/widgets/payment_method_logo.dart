import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/payment_methods.dart';

/// Official-style logo for Egyptian payment methods (asset image or SVG).
class PaymentMethodLogo extends StatelessWidget {
  final PaymentMethodInfo method;
  final double size;

  const PaymentMethodLogo({
    super.key,
    required this.method,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final path = method.logoAsset;
    if (path == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: kNavy.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kGold.withValues(alpha: 0.3), width: 1),
        ),
        child: Center(
          child: Text(method.icon, style: TextStyle(fontSize: size * 0.65)),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: kNavy.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kGold.withValues(alpha: 0.3), width: 1),
      ),
      padding: EdgeInsets.all(size * 0.1),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: path.endsWith('.svg')
            ? SvgPicture.asset(
                path,
                fit: BoxFit.contain,
                semanticsLabel: method.label,
                colorFilter: ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              )
            : Image.asset(
                path,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                color: Colors.white,
                colorBlendMode: BlendMode.modulate,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(method.icon, style: TextStyle(fontSize: size * 0.5)),
                ),
              ),
      ),
    );
  }
}
