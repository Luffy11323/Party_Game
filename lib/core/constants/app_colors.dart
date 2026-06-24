import 'package:flutter/material.dart';

class AppColors {
  // Brand
  static const Color primary = Color(0xFF6C3AFF);
  static const Color primaryLight = Color(0xFF9B72FF);
  static const Color accent = Color(0xFFFF5C8D);

  // Backgrounds
  static const Color bgDark = Color(0xFF0E0B1E);
  static const Color bgCard = Color(0xFF1A1535);
  static const Color bgSurface = Color(0xFF231E42);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0A8D9);
  static const Color textMuted = Color(0xFF6B6490);

  // Game colours — each game owns one gradient
  static const Color spyColor = Color(0xFF00D2A8);
  static const Color wyrColor = Color(0xFFFF9F43);
  static const Color nhieColor = Color(0xFFFF5C8D);

  // Semantic
  static const Color success = Color(0xFF00C48C);
  static const Color danger = Color(0xFFFF4D4D);

  // ── Gradients ────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF6C3AFF), Color(0xFFFF5C8D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient spyGradient = LinearGradient(
    colors: [Color(0xFF00D2A8), Color(0xFF0082A0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient wyrGradient = LinearGradient(
    colors: [Color(0xFFFF9F43), Color(0xFFFF6B6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient nhieGradient = LinearGradient(
    colors: [Color(0xFFFF5C8D), Color(0xFF9B72FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Free gradients for future games ─────────────────────────
  // Assign one per new game in app_strings.dart + home_screen.dart
  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF34D399), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF60A5FA), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient yellowGradient = LinearGradient(
    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
