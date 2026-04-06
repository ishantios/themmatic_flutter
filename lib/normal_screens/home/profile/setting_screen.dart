import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_style.dart';
import 'contact_us_screen.dart';
import 'delete_account_screen.dart';

class SettingsScreen extends StatelessWidget {
  final VoidCallback onBack;

  const SettingsScreen({super.key, required this.onBack});

  static const _menuItems = [
    'Change Password',
    'About Us',
    'Contact Us',
    'Term & Conditions',
    'Privacy Policy',
    'FAQ',
    'Invite Friends',
    'Delete Account',
    'Write a Review',
    'Rate on App Store',
    'Share',
  ];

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
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Settings',
                    style: GoogleFonts.cormorant(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: dark ? Colors.white : AppStyle.black,
                    ),
                  ),
                ],
              ),
            ),

            /// 👤 USER INFO
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
              child: Row(
                children: [
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: dark
                            ? Colors.grey.shade700
                            : AppStyle.primaryLight,
                        width: 1.5,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/profile_couple.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Ashish Trivedi',
                    style: GoogleFonts.cormorant(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: dark ? Colors.white : AppStyle.primary,
                    ),
                  ),
                ],
              ),
            ),

            /// 📋 MENU
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final item = _menuItems[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        if (item == 'Contact Us') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ContactUsScreen(
                                onBack: () => Navigator.pop(context),
                              ),
                            ),
                          );
                        } else if (item == 'Delete Account') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DeleteAccountScreen(
                                onBack: () => Navigator.pop(context),
                              ),
                            ),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: dark
                              ? const Color(0xFF1E1E1E)
                              : AppStyle.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: dark
                                ? Colors.grey.shade700
                                : const Color(0xFFE0E0E0),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item,
                                style: GoogleFonts.cormorant(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: dark
                                      ? Colors.white
                                      : AppStyle.black,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: dark
                                  ? Colors.white70
                                  : Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            /// 🔥 LOGOUT BUTTON
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
              child: GestureDetector(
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
                    'Logout',
                    style: GoogleFonts.cormorant(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}