// lib/core/constants/app_colors.dart

import 'package:flutter/material.dart';

class AppColors {
  // ── Primary Palette ──────────────────────────────────────────
  static const Color background    = Color(0xFF0B0B2A);  // Deep navy
  static const Color surfaceDark   = Color(0xFF13133A);  // Slightly lighter
  static const Color surface       = Color(0xFF1C1C4E);  // Card background
  
  // ── Accent ───────────────────────────────────────────────────
  static const Color primary       = Color(0xFF7B4FFF);  // Vivid purple
  static const Color primaryLight  = Color(0xFFA87BFF);  // Lighter purple
  static const Color secondary     = Color(0xFF4FFFD4);  // Teal/mint glow
  static const Color accent        = Color(0xFFFFD700);  // Gold stars
  
  // ── Glass ────────────────────────────────────────────────────
  static const Color glass         = Color(0x1AFFFFFF);  // 10% white
  static const Color glassBorder   = Color(0x33FFFFFF);  // 20% white
  
  // ── Text ─────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B8D4);
  static const Color textMuted     = Color(0xFF6B7498);
  
  // ── Gradient ─────────────────────────────────────────────────
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0B0B2A), Color(0xFF1A0A3E), Color(0xFF0B1A3A)],
    stops: [0.0, 0.5, 1.0],
  );
  
  static const LinearGradient purpleGlow = LinearGradient(
    colors: [Color(0xFF7B4FFF), Color(0xFF4A2FBB)],
  );
  
  // ── Dynamic Sound Themes ─────────────────────────────────────
  // Each sound has its own color scheme
  static const Map<String, List<Color>> soundPalettes = {
    'rain':   [Color(0xFF1A3A5C), Color(0xFF0D2137), Color(0xFF4A8FBF)],
    'fire':   [Color(0xFF3D1500), Color(0xFF7A2800), Color(0xFFFF6B00)],
    'ocean':  [Color(0xFF003D5C), Color(0xFF005F8F), Color(0xFF00B4D8)],
    'forest': [Color(0xFF0A1F0A), Color(0xFF1A3D1A), Color(0xFF4CAF50)],
    'wind':   [Color(0xFF1A1A2E), Color(0xFF2D2D5A), Color(0xFF9B9BFF)],
    'night':  [Color(0xFF0B0B2A), Color(0xFF1C1C4E), Color(0xFF7B4FFF)],
  };
}