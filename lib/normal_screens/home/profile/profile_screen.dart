import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/normal_screens/home/profile/praposal_screen.dart';
import 'package:thematic_events/normal_screens/home/profile/setting_screen.dart';
import '../../../theme/app_style.dart';
import 'edit_profile_screen.dart';
import 'favorite_screen.dart';

// ✅ ADD THESE IMPORTS (IMPORTANT)


class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.white,
      body: SafeArea(
        child: Column(
          children: [

            /// 🔝 HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const SizedBox(width: 36),

                  Expanded(
                    child: Center(
                      child: Text(
                        'Profile',
                        style: GoogleFonts.cormorant(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: AppStyle.black,
                        ),
                      ),
                    ),
                  ),

                  /// ⚙️ SETTINGS
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SettingsScreen(
                            onBack: () => Navigator.pop(context),
                          ),
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/images/Setting.png',
                      width: 24,
                      height: 24,
                      color: AppStyle.primary,
                    ),
                  ),
                ],
              ),
            ),

            /// 👤 PROFILE IMAGE
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppStyle.primaryLight,
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/profile_couple.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// 🧑 NAME
            Text(
              'Riya & Ashish',
              style: GoogleFonts.cormorant(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppStyle.primary,
              ),
            ),

            const SizedBox(height: 4),

            /// 💎 PACKAGE
            Text(
              'Gold Wedding Package',
              style: GoogleFonts.cormorant(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppStyle.brownDark,
              ),
            ),

            const SizedBox(height: 30),

            /// 📋 MENU LIST
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [

                  /// 🧾 MY PROPOSAL
                  _ProfileMenuCard(
                    icon: 'assets/images/icon_calendar.png',
                    title: 'My Proposal',
                    subtitle: 'Valid till 30 Dec 2026',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SavedProposalScreen(
                            onBack: () => Navigator.pop(context),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  /// ❤️ MY FAVORITES
                  _ProfileMenuCard(
                    icon: 'assets/images/icon_heart.png',
                    title: 'My Favorites',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MyFavouritesScreen(
                            onBack: () => Navigator.pop(context),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  /// ✏️ EDIT PROFILE
                  _ProfileMenuCard(
                    icon: 'assets/images/Edit Profile.png',
                    title: 'Edit Profile',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const EditProfileScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////////
/// 🔹 REUSABLE MENU CARD
////////////////////////////////////////////////////////////////

class _ProfileMenuCard extends StatelessWidget {
  final String icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _ProfileMenuCard({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: AppStyle.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE0E0E0),
          ),
        ),
        child: Row(
          children: [

            /// ICON
            Image.asset(
              icon,
              width: 26,
              height: 26,
              color: AppStyle.primary,
            ),

            const SizedBox(width: 14),

            /// TEXT
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.cormorant(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppStyle.black,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: GoogleFonts.cormorant(
                        fontSize: 14,
                        color: AppStyle.primary,
                      ),
                    ),
                ],
              ),
            ),

            /// ARROW
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}