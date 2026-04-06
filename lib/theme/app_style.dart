import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppStyle {
  /// 🎨 COLORS
  static const Color primary = Color(0xFFFA6180);
  static const Color brownDark = Color(0xFF3B1F0A);
  static const Color tabdeselect = Color(0xFFF5E6EF);
  static const Color primaryLight = Color(0xFFEDC2CB);
  static const Color subtitlePink = Color(0xFFB06A7A);
  static const Color subtitleBrown = Color(0xFF8C6F5A);
  static const Color background = Color(0xFFFEF7FB);
  static const Color listtextColor = Color(0xFF1F2937);
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  /// 🌈 BUTTON GRADIENT
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFF76482),
      Color(0xFFFC8AA0),
      Color(0xFFFC8AA0),
      Color(0xFFF76482),
    ],
  );

  /// 🔤 FONTS (Titles)
  static TextStyle titleStyle({
    Color color = brownDark,
    String fontFamily = 'Playfair Display',
    double fontSize = 38, // ✅ ADD THIS
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.getFont(
      fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.2,
    );
  }

  /// 🔤 SUBTITLE
  static TextStyle subtitleStyle({
    Color color = primary,
    String fontFamily = 'Playfair Display',
    double fontSize = 20, // ✅ ADD THIS
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.3,
    );
  }

  /// 🔘 BUTTON TEXT
  static const TextStyle buttonText = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 1.2,
  );
}