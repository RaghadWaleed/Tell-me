import 'package:flutter/material.dart';

/// App color palette reflecting the "Anti-Cliché Travel Palette":
/// Fiery Coral (#FF5B3A), Deep Charcoal (#252525), Warm Ivory (#FAF8F5).
class AppColors {
  // Brand & Accent
  static const Color fieryCoral = Color(0xFFFF5B3A);
  static const Color fieryCoralLight = Color(0xFFFF7A5C);
  static const Color fieryCoralDark = Color(0xFFE04322);
  static const Color warmMarigold = Color(0xFFF59E0B);
  static const Color warmMarigoldLight = Color(0xFFFEF3C7);

  // Background & Surfaces
  static const Color warmIvory = Color(0xFFFAF8F5);
  static const Color warmIvoryDarker = Color(0xFFF3EEE6);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color borderStone = Color(0xFFEBE6DF);
  static const Color borderLight = Color(0xFFF0ECE6);

  // Ink & Typography
  static const Color deepCharcoal = Color(0xFF252525);
  static const Color charcoalLight = Color(0xFF3F3F3F);
  static const Color charcoalMuted = Color(0xFF71717A);
  static const Color charcoalSubtle = Color(0xFFA1A1AA);

  // Semantic Status: Boarded / Safe
  static const Color sageEmerald = Color(0xFF16A34A);
  static const Color mintTint = Color(0xFFDCFCE7);
  static const Color mintBorder = Color(0xFF86EFAC);

  // Semantic Status: Rest Stop Active / Countdown
  static const Color peachTint = Color(0xFFFFF1EE);
  static const Color peachBorder = Color(0xFFFFD5CC);

  // Semantic Status: Urgent / Time Expired
  static const Color crimsonAlert = Color(0xFFDC2626);
  static const Color roseTint = Color(0xFFFEE2E2);
  static const Color roseBorder = Color(0xFFFCA5A5);

  // Missing / Late
  static const Color amberLate = Color(0xFFD97706);
  static const Color amberTint = Color(0xFFFEF3C7);

  // Gradients
  static const LinearGradient coralHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [fieryCoral, fieryCoralLight],
  );

  static const LinearGradient charcoalCommandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepCharcoal, Color(0xFF333333)],
  );

  static const LinearGradient urgentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [crimsonAlert, Color(0xFFEF4444)],
  );

  // Shadows
  static List<BoxShadow> coralShadow = [
    BoxShadow(
      color: fieryCoral.withValues(alpha: 0.28),
      blurRadius: 18,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: deepCharcoal.withValues(alpha: 0.04),
      blurRadius: 14,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: deepCharcoal.withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: deepCharcoal.withValues(alpha: 0.08),
      blurRadius: 20,
      offset: const Offset(0, 10),
      spreadRadius: -2,
    ),
  ];
}
