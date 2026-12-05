import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VaultTypography {
  // Monospace - for money, percentages, dates, and metric data
  static TextStyle mono({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = const Color(0xFF141413),
    double? letterSpacing,
    TextDecoration? decoration,
    List<Shadow>? shadows,
  }) {
    return GoogleFonts.ibmPlexMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      decoration: decoration,
      shadows: shadows,
    );
  }

  // Sans (Inter) - for UI labels, titles, and body content
  static TextStyle sans({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = const Color(0xFF141413),
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    List<Shadow>? shadows,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      decoration: decoration,
      shadows: shadows,
    );
  }

  // Pre-configured text styles matching Vantis Vault
  static TextStyle get sectionTitle => sans(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.01,
  );

  static TextStyle get cardLabel => sans(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: Color(0xFF141413),
  );

  static TextStyle get cardSub => sans(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: Color(0xFF73716A),
  );

  static TextStyle get badgeLabel => mono(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: Color(0xFF16A34A),
  );
}
