import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/utils/app_textstyle.dart';

import '../../../theme/app_style.dart';


class ContactUsScreen extends StatefulWidget {
  final VoidCallback onBack;

   ContactUsScreen({super.key, required this.onBack});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  final subjectController = TextEditingController();

  final messageController = TextEditingController();

  final mobileController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadMobile();
  }

  Future<void> loadMobile() async {
    final mobile = await PrefService.getMobile();
    mobileController.text = mobile ?? "";
  }

  @override
  void dispose() {
    subjectController.dispose();
    messageController.dispose();
    mobileController.dispose();
    super.dispose();
  }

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
                    onTap: widget.onBack,
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: dark ? Colors.white : AppStyle.brownDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Contact Us',
                    style: AppTextStyles.heading()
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
                            style: AppTextStyles.label(
                              color: dark ? Colors.white70 : AppStyle.brownDark,
                            )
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
                      hint: 'Mobile Number',
                      controller: mobileController,
                      readOnly: true,
                      maxLength: 10,
                      dark: dark,
                    ),
                    const SizedBox(height: 14),

                    _InputField(
                      hint: 'Subject',
                      controller: subjectController,
                      maxLength: 100,
                      dark: dark,
                    ),
                    const SizedBox(height: 14),

                    _InputField(
                      hint: 'Message',
                      controller: messageController,
                      maxLines: 5,
                      maxLength: 500,
                      dark: dark,
                    ),

                    const SizedBox(height: 24),

                    /// 🔥 SEND BUTTON
                    GestureDetector(
                      onTap: submitForm,
                      child: Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: AppStyle.primaryGradient,
                        ),
                        alignment: Alignment.center,
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                          'Send Message',
                          style: AppTextStyles.button()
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
  Future<void> submitForm() async {
    final subject = subjectController.text.trim();
    final message = messageController.text.trim();
    final mobile = mobileController.text.trim();

    if (subject.isEmpty) {
      _showMsg("Enter subject");
      return;
    }

    if (message.isEmpty) {
      _showMsg("Enter message");
      return;
    }

    if (mobile.isEmpty) {
      _showMsg("Mobile number missing");
      return;
    }

    setState(() => isLoading = true);

    try {
      final res = await AuthApi().contactEnquiry(
        subject: subject,
        message: message,
        mobile: mobile,
      );

      if (res['status'] == true) {
        _showMsg("Message sent successfully ✅");

        /// CLEAR FORM
        subjectController.clear();
        messageController.clear();
      } else {
        _showMsg(res['message'] ?? "Something went wrong");
      }
    } catch (e) {
      _showMsg("Failed to send message");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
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
            style: AppTextStyles.bodyBold(
              color: dark ? Colors.white : AppStyle.black,
            )
          ),

          const SizedBox(height: 4),

          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption(
              color: dark ? Colors.white70 : AppStyle.primaryLight,
            )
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
              style: AppTextStyles.captionBold()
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
  final TextEditingController controller;
  final bool readOnly;
  final int? maxLength;

  const _InputField({
    required this.hint,
    this.maxLines = 1,
    required this.dark,
    required this.controller,
    this.readOnly = false,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      maxLines: maxLines,
      maxLength: maxLength,

      style: AppTextStyles.body(
        color: dark ? Colors.white : AppStyle.black,
      ),

      decoration: InputDecoration(
        counterText: "", // hide counter if needed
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
          borderSide: const BorderSide(color: AppStyle.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppStyle.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppStyle.primary),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppStyle.primary),
        ),
      ),
    );
  }
}

