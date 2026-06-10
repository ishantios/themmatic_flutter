import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/normal_screens/home/profile/praposal_screen.dart';
import 'package:thematic_events/normal_screens/home/profile/saved_screen.dart';
import 'package:thematic_events/normal_screens/home/profile/setting_screen.dart';
import 'package:thematic_events/normal_screens/home/profile_gate_screen.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import '../../../theme/app_style.dart';
import 'edit_profile_screen.dart';
import 'favorite_screen.dart';

// ✅ ADD THESE IMPORTS (IMPORTANT)

class ProfileScreen extends StatefulWidget {
  final dynamic profileData;
  final VoidCallback onOpenSavedPlans;

  const ProfileScreen({
    super.key,
    required this.profileData,
    required this.onOpenSavedPlans,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? userImage;
  String? userName;

  @override
  void initState() {
    super.initState();
    loadDataInit();
  }

  Future<void> loadDataInit() async
  {
    final image = await PrefService.getImage();
    final name = await PrefService.getName();
    setState(() {
      userImage = image;
      userName = name;
    });
  }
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
                        style: AppTextStyles.title(
                          color: AppStyle.black,
                        ).copyWith(fontSize: 22),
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
            GestureDetector(
              onTap: () async {
                final userImage = await PrefService.getImage();
                final userName = await PrefService.getName();
                final userMobile = await PrefService.getMobile();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateProfileScreen(
                      mobile: userMobile ?? "",
                      isEdit: true,
                      initialName: userName,
                      initialImage: userImage,
                      onDone: (data) {
                        loadDataInit();
                      },
                    ),
                  ),
                );
              },
              child: CircleAvatar(
                radius: 80,
                backgroundColor: AppStyle.primary,
                child: ClipOval(
                  child: (userImage != null && userImage!.isNotEmpty)
                      ? CachedNetworkImage(
                    imageUrl: userImage!,
                    width: 160,
                    height: 160,
                    fit: BoxFit.cover,

                    /// 🔄 LOADER
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),

                    /// ❌ ERROR
                    errorWidget: (context, url, error) => const Icon(
                      Icons.person,
                      size: 60,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(
                    Icons.person,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              )
            ),

            const SizedBox(height: 16),

            /// 🧑 NAME
            Text(
              userName ??"",
              style: AppTextStyles.title(
                color: AppStyle.primary,
              ).copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 4),

            /// 💎 PACKAGE
            Text(
              'Gold Wedding Package',
              style: AppTextStyles.body(
                color: AppStyle.brownDark,
              ).copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w500,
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
                    onTap: () {
                      widget.onOpenSavedPlans(); // 🔥 go to HomeScreen state
                    },
                  ),

                  const SizedBox(height: 14),
                  _ProfileMenuCard(
                    icon: 'assets/images/Save.png',
                    title: 'My Saved Moments',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SavedScreen(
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
                    title: 'My Favorites Moments',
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
                    onTap: () async {
                      final userImage = await PrefService.getImage();
                      final userName = await PrefService.getName();
                      final userMobile = await PrefService.getToken();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                           CreateProfileScreen(
                            mobile: userMobile!,
                            isEdit: true,
                            initialName: userName,
                            initialImage: userImage,
                             onDone: (data) {
                               loadDataInit();
                             },
                          )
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
            vertical: 12, horizontal: 12),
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
              width: 20,
              height: 20,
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
                    style: AppTextStyles.title(color: AppStyle.black),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.subtitle(color: AppStyle.primary),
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