import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

String? normalizeImageUrl(dynamic value) {
  if (value == null) return null;
  final s = value.toString().trim();
  if (s.isEmpty || !s.startsWith('http')) return null;
  return s;
}

/// Firebase Storage image with loading + error fallback.
class UniNetworkImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;

  const UniNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = normalizeImageUrl(url);
    final fallback = placeholder ??
        Container(
          width: width,
          height: height,
          color: kNavy.withValues(alpha: 0.08),
          child: const Icon(Icons.school_rounded, color: kNavy, size: 40),
        );

    if (resolved == null) return fallback;

    return SizedBox(
      width: width,
      height: height,
      child: CachedNetworkImage(
        imageUrl: resolved,
        fit: fit,
        width: width,
        height: height,
        placeholder: (_, __) => Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          color: kNavy.withValues(alpha: 0.06),
          child: const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(color: kNavy, strokeWidth: 2),
          ),
        ),
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}
