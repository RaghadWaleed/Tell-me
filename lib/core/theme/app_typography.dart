import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  static TextStyle getDisplayFont(bool isArabic, {
    double fontSize = 32,
    FontWeight fontWeight = FontWeight.w800,
    Color color = AppColors.deepCharcoal,
    double? height,
    List<FontFeature>? fontFeatures,
  }) {
    if (isArabic) {
      return GoogleFonts.cairo(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.25,
        fontFeatures: fontFeatures,
      );
    } else {
      return GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.25,
        fontFeatures: fontFeatures,
      );
    }
  }

  static TextStyle getBodyFont(bool isArabic, {
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.deepCharcoal,
    double? height,
    List<FontFeature>? fontFeatures,
  }) {
    if (isArabic) {
      return GoogleFonts.cairo(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.45,
        fontFeatures: fontFeatures,
      );
    } else {
      return GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.45,
        fontFeatures: fontFeatures,
      );
    }
  }

  /// Rock-steady tabular figures for timers and numbers
  static TextStyle getTimerFont(bool isArabic, {
    double fontSize = 48,
    FontWeight fontWeight = FontWeight.w900,
    Color color = AppColors.fieryCoral,
  }) {
    final features = [const FontFeature.tabularFigures()];
    if (isArabic) {
      return GoogleFonts.cairo(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        fontFeatures: features,
        letterSpacing: 1.5,
      );
    } else {
      return GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        fontFeatures: features,
        letterSpacing: 2.0,
      );
    }
  }
}
