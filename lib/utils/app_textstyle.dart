import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  /// 🔤 Base font (change here anytime)
  static TextStyle base({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = Colors.black,
    fontFamily =  'AirbnbCereal',
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      fontFamily: fontFamily,
    );
  }

  static TextStyle txt(double size,
      {FontWeight weight = FontWeight.w400,
        Color color = Colors.black}) {
    return base(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  /// 🧾 Title
  static TextStyle title({Color? color}) {
    return base(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: color ?? Colors.black,
      fontFamily: 'AirbnbCereal',
    );
  }

  /// 🧾 Subtitle
  static TextStyle subtitle({Color? color}) {
    return base(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: color ?? Colors.grey,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle heading({Color color = Colors.black}) {
    return base(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle small({
    Color color = const Color(0xFF4A3A3A),
  }) {
    return base(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle semiTitle({
    Color color = Colors.black,
  }) {
    return base(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle headingLarge({
    Color color = Colors.black,
  }) {
    return base(
      fontSize: 26,
      fontWeight: FontWeight.w600,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle headingMedium({
    Color color = Colors.black,
  }) {
    return base(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }


  static TextStyle headingSmall({
    Color color = Colors.black,
  }) {
    return base(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle bodyMedium({
    Color color = Colors.black,
  }) {
    return base(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }



  static TextStyle body({
    Color color = const Color(0xFF4A3A3A),
  }) {
    return base(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle bodyBold({
    Color color = Colors.black,
  }) {
    return base(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle caption({
    Color color = Colors.grey,
  }) {
    return base(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle captionBold({
    Color color = Colors.white,
  }) {
    return base(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle button({
    Color color = Colors.white,
  }) {
    return base(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }

  static TextStyle label({
    Color color = Colors.grey,
  }) {
    return base(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: color,
      fontFamily: 'AirbnbCereal',
    );
  }
}