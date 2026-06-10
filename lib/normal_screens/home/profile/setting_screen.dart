import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';
import '../../../theme/app_style.dart';
import '../../../utils/app_textstyle.dart' show AppTextStyles;
import 'contact_us_screen.dart';
import 'delete_account_screen.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onBack;

  const SettingsScreen({super.key, required this.onBack});

  static const _menuItems = [
    'About Us',
    'Contact Us',
    'Term & Conditions',
    'Privacy Policy',
    'FAQ',
    'Delete Account',
    'Write a Review',
    'Rate on App Store',
    'Share',
  ];

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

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
                    onTap: widget.onBack,
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: dark ? Colors.white : AppStyle.brownDark,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Settings',
                    style: AppTextStyles.heading(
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
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppStyle.primary,
                    child: ClipOval(
                      child: (userImage != null && userImage!.isNotEmpty)
                          ? CachedNetworkImage(
                        imageUrl: userImage!,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,

                        /// 🔄 LOADER
                        placeholder: (context, url) => const Center(
                          child: SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        /// ❌ ERROR / FALLBACK
                        errorWidget: (context, url, error) => const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 18,
                        ),
                      )
                          : const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    userName!,
                    style: AppTextStyles.base(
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
                itemCount: SettingsScreen._menuItems.length,
                itemBuilder: (context, index) {
                  final item = SettingsScreen._menuItems[index];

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
                                style: AppTextStyles.base(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: dark ? Colors.white : AppStyle.black,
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
                onTap: () async {
                  await AuthApi().logout();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) =>  HomeScreen()),
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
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
                    style: AppTextStyles.base(fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,),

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