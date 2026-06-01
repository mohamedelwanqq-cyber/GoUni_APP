import 'package:flutter/material.dart';

// —— Professional black 3D palette ——
const kVoidBlack = Color(0xFF000000);
const kDeepBlack = Color(0xFF080808);
const kSurface3D = Color(0xFF141414);
const kElevated = Color(0xFF1C1C1C);
const kHighlight = Color(0xFFE8E8E8);
const kAccentSilver = Color(0xFF9CA3AF);
const kShadowDeep = Color(0xFF000000);

// Legacy aliases (used across the app — mapped to monochrome 3D)
const kNeonPurple = kHighlight;
const kNeonPurpleLight = Color(0xFFF5F5F5);
const kElectricBlue = kAccentSilver;
const kCyanGlow = kAccentSilver;
const kMagentaAccent = kHighlight;

const kNavy = Color(0xFF0A0A0A);
const kNavyLight = Color(0xFF141414);
const kGold = kHighlight;
const kGoldLight = Color(0xFFFFFFFF);
const kGray = Color(0xFF0A0A0A);
const kGreen = Color(0xFF22C55E);
const kOrange = Color(0xFFF59E0B);
const kRed = Color(0xFFEF4444);
const kDarkBg = kVoidBlack;
const kDarkCard = kSurface3D;
const kDarkBorder = Color(0xFF2E2E2E);
const kTextPrimary = Color(0xFFF5F5F5);
const kTextSecondary = Color(0xFF8A8A8A);

/// Subtle metallic gradient (no neon).
const kCyberGradient = LinearGradient(
  colors: [Color(0xFF3A3A3A), Color(0xFF1A1A1A)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const kCyberGradientVertical = LinearGradient(
  colors: [Color(0xFF2A2A2A), kVoidBlack],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);
