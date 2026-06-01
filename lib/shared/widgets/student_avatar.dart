import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';

/// Student profile photo (Firestore `photoUrl`) or initials fallback.
class StudentAvatar extends StatelessWidget {
  final Map<String, dynamic>? userData;
  final double size;
  final VoidCallback? onTap;
  final bool showBorder;

  const StudentAvatar({
    super.key,
    this.userData,
    this.size = 56,
    this.onTap,
    this.showBorder = true,
  });

  String? get _photoUrl {
    final fromDoc = userData?['photoUrl']?.toString();
    if (fromDoc != null && fromDoc.isNotEmpty) return fromDoc;
    final auth = FirebaseAuth.instance.currentUser?.photoURL;
    if (auth != null && auth.isNotEmpty) return auth;
    return null;
  }

  String get _initials {
    final name = userData?['name']?.toString().trim() ?? '';
    if (name.isEmpty) {
      final email = userData?['email']?.toString() ?? '';
      if (email.isNotEmpty) return email[0].toUpperCase();
      return '?';
    }
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) {
      return parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '?';
    }
    final a = parts.first.isNotEmpty ? parts.first[0] : '';
    final b = parts.last.isNotEmpty ? parts.last[0] : '';
    return '$a$b'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final url = _photoUrl;
    final border = showBorder
        ? BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: kHighlight.withValues(alpha: 0.35), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          )
        : null;

    Widget inner;
    if (url != null) {
      inner = ClipOval(
        child: CachedNetworkImage(
          imageUrl: url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, __) => _initialsCircle(),
          errorWidget: (_, __, ___) => _initialsCircle(),
        ),
      );
    } else {
      inner = _initialsCircle();
    }

    final avatar = Container(
      width: size,
      height: size,
      decoration: border,
      child: inner,
    );

    if (onTap == null) return avatar;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          if (size >= 48)
            Positioned(
              bottom: 0,
              left: 0,
              child: Container(
                padding: EdgeInsets.all(size * 0.06),
                decoration: BoxDecoration(
                  color: kHighlight,
                  shape: BoxShape.circle,
                  border: Border.all(color: kDarkBg, width: 2),
                ),
                child: Icon(Icons.camera_alt_rounded, size: size * 0.2, color: kDarkBg),
              ),
            ),
        ],
      ),
    );
  }

  Widget _initialsCircle() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF2A2A2A), Color(0xFF1A1A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: kHighlight.withValues(alpha: 0.2)),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: GoogleFonts.cairo(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
          color: kTextPrimary,
        ),
      ),
    );
  }
}
