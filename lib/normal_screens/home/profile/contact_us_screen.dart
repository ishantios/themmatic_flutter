import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_style.dart';


class ContactUsScreen extends StatelessWidget {
  final VoidCallback onBack;

  const ContactUsScreen({super.key, required this.onBack});

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// 🔝 HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 20, 20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onBack,
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: dark ? Colors.white : AppStyle.brownDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Contact Us',
                    style: GoogleFonts.cormorant(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: dark ? Colors.white : AppStyle.black,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [

                    /// 📧 EMAIL & CALL CARDS
                    Row(
                      children: [
                        Expanded(
                          child: _ContactCard(
                            title: 'Email Us',
                            subtitle: 'Support@appname.com',
                            buttonText: 'Send Email',
                            icon: 'assets/images/email (3) 1.png',
                            dark: dark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ContactCard(
                            title: 'Call Us',
                            subtitle: '+91 9009 243 230',
                            buttonText: 'Call Now',
                            icon: 'assets/images/phone (4) 1.png',
                            dark: dark,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    /// OR DIVIDER
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: dark
                                ? Colors.white24
                                : Colors.grey.shade300,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'OR',
                            style: GoogleFonts.cormorant(
                              color: dark
                                  ? Colors.white70
                                  : AppStyle.brownDark,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: dark
                                ? Colors.white24
                                : Colors.grey.shade300,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    /// ✉️ FORM
                    _InputField(
                      hint: 'Email Address',
                      dark: dark,
                    ),
                    const SizedBox(height: 14),

                    _InputField(
                      hint: 'Subject',
                      dark: dark,
                    ),
                    const SizedBox(height: 14),

                    _InputField(
                      hint: 'Message',
                      maxLines: 5,
                      dark: dark,
                    ),

                    const SizedBox(height: 24),

                    /// 🔥 SEND BUTTON
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: AppStyle.primaryGradient,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Send Message',
                          style: GoogleFonts.cormorant(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 📦 CONTACT CARD
class _ContactCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonText;
  final String icon;
  final bool dark;

  const _ContactCard({
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.icon,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1E1E1E) : AppStyle.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark ? Colors.grey.shade700 : const Color(0xFFE0E0E0),
        ),
      ),
      child: Column(
        children: [
          Image.asset(icon, width: 30, height: 30),
          const SizedBox(height: 10),

          Text(
            title,
            style: GoogleFonts.cormorant(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: dark ? Colors.white : AppStyle.black,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.cormorant(
              fontSize: 12,
              color: dark ? Colors.white70 : AppStyle.primaryLight,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: AppStyle.primaryGradient,
            ),
            alignment: Alignment.center,
            child: Text(
              buttonText,
              style: GoogleFonts.cormorant(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ✏️ INPUT FIELD
class _InputField extends StatelessWidget {
  final String hint;
  final int maxLines;
  final bool dark;

  const _InputField({
    required this.hint,
    this.maxLines = 1,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      maxLines: maxLines,
      style: GoogleFonts.cormorant(
        fontSize: 16,
        color: dark ? Colors.white : AppStyle.black,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cormorant(
          color: dark ? Colors.white54 : AppStyle.primaryLight,
        ),
        filled: true,
        fillColor: dark ? const Color(0xFF1E1E1E) : AppStyle.white,
        contentPadding:
        const EdgeInsets.symmetric(vertical: 14, horizontal: 16),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: dark
                ? Colors.grey.shade700
                : const Color(0xFFE0E0E0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: dark
                ? Colors.grey.shade700
                : const Color(0xFFE0E0E0),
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
    );
  }
}