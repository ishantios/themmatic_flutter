import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_style.dart';

class AppInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? prefixIcon;
  final bool obscure;
  final TextInputType keyboardType;
  final Widget? suffixIcon;

  // 🔥 ADD THIS
  final String? Function(String?)? validator;

  const AppInputField({
    super.key,
    required this.controller,
    required this.hint,
    this.prefixIcon,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.suffixIcon,
    this.validator, // 🔥 ADD HERE
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextFormField(   // 🔥 CHANGE THIS (IMPORTANT)
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,

        validator: validator, // 🔥 ADD THIS

        style: GoogleFonts.cormorant(
          color: AppStyle.primary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),

        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.cormorant(
            color: AppStyle.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),

          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: AppStyle.primary)
              : null,

          suffixIcon: suffixIcon,

          filled: true,
          fillColor: AppStyle.white,

          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 20,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFFE0E0E0),
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFFE0E0E0),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppStyle.primary,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}