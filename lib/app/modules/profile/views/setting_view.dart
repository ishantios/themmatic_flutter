import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/styles.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/user_controller.dart';
import '../../../routes/app_pages.dart';
import '../controllers/profile_controller.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool _isDarkTheme = false;
  bool _isNotificationOn = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(56.h),
        child: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          title: Padding(
            padding: EdgeInsets.only(left: 16.w),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(Icons.arrow_back_ios_new,
                      size: 18.sp, color: Colors.black),
                ),
                SizedBox(width: 10.w),
                Text('Settings',
                    style: PopSemiBol.copyWith(color: Colors.black)),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Expanded(
            //   child: SingleChildScrollView(
            //     padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         // ── Preferences Section ──────────────────────────
            //         _sectionHeader('Preferences'),
            //         SizedBox(height: 8.h),
            //         _buildCard(
            //           children: [
            //             _toggleTile(
            //               icon: Icons.dark_mode_outlined,
            //               title: 'Dark Theme',
            //               subtitle: 'Switch to dark mode',
            //               value: _isDarkTheme,
            //               onChanged: (val) {
            //                 setState(() => _isDarkTheme = val);
            //                 // TODO: implement actual theme switching
            //               },
            //             ),
            //             _divider(),
            //             _toggleTile(
            //               icon: Icons.notifications_outlined,
            //               title: 'Notifications',
            //               subtitle: 'Receive push notifications',
            //               value: _isNotificationOn,
            //               onChanged: (val) {
            //                 setState(() => _isNotificationOn = val);
            //                 // TODO: implement notification toggle
            //               },
            //             ),
            //           ],
            //         ),
            //
            //         SizedBox(height: 20.h),
            //
            //         // ── Information Section ──────────────────────────
            //         _sectionHeader('Information'),
            //         SizedBox(height: 8.h),
            //         _buildCard(
            //           children: [
            //             _navTile(
            //               icon: Icons.info_outline,
            //               title: 'About Us',
            //               onTap: () {},
            //             ),
            //             _divider(),
            //             _navTile(
            //               icon: Icons.description_outlined,
            //               title: 'Terms & Conditions',
            //               onTap: () {},
            //             ),
            //           ],
            //         ),
            //
            //         SizedBox(height: 20.h),
            //
            //         // ── Account Section ──────────────────────────────
            //         _sectionHeader('Account'),
            //         SizedBox(height: 8.h),
            //         _buildCard(
            //           children: [
            //             _navTile(
            //               icon: Icons.delete_outline,
            //               title: 'Delete Account',
            //               titleColor: Colors.red.shade400,
            //               iconColor: Colors.red.shade400,
            //               onTap: () =>(),
            //             ),
            //           ],
            //         ),
            //
            //         SizedBox(height: 30.h),
            //       ],
            //     ),
            //   ),
            // ),

            // ── Logout Button (pinned at bottom) ────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
              child: GestureDetector(
                onTap: () => showCheckoutDialog(context),
                child: Container(
                  height: 52.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Color(0xFFE07A5F),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout, color: Colors.white, size: 20.sp),
                      SizedBox(width: 10.w),
                      Text(
                        'Logout',
                        style: PopSemiBol.copyWith(
                            color: Colors.white, fontSize: 16.sp),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Reusable Widgets ─────────────────────────────────────────────

  Widget _sectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w),
      child: Text(
        title,
        style: PopMed.copyWith(
          fontSize: 13.sp,
          color: Colors.grey[500],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _toggleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Container(
            height: 38.h,
            width: 38.w,
            decoration: BoxDecoration(
              color: const Color(0xFF2F5D62).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: const Color(0xFF2F5D62), size: 20.sp),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: PopMed.copyWith(
                        fontSize: 15.sp, color: Colors.black87)),
                Text(subtitle,
                    style: RegReg.copyWith(
                        fontSize: 12.sp, color: Colors.grey[500])),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF2F5D62),
          ),
        ],
      ),
    );
  }

  Widget _navTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? titleColor,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              height: 38.h,
              width: 38.w,
              decoration: BoxDecoration(
                color: (iconColor ?? const Color(0xFF2F5D62)).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon,
                  color: iconColor ?? const Color(0xFF2F5D62), size: 20.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                title,
                style: PopMed.copyWith(
                  fontSize: 15.sp,
                  color: titleColor ?? Colors.black87,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 14.sp, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Divider(
    height: 1,
    thickness: 1,
    color: Colors.grey[100],
    indent: 16.w,
    endIndent: 16.w,
  );

  // ── Dialogs ──────────────────────────────────────────────────────

  // void _showLogoutDialog() {
  //   Get.dialog(
  //     AlertDialog(
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
  //       title: Text('Logout',
  //           style: PopSemiBol.copyWith(fontSize: 18.sp, color: Colors.black)),
  //       content: Text('Are you sure you want to logout?',
  //           style: RegReg.copyWith(fontSize: 14.sp, color: Colors.black54)),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(),
  //           child: Text('Cancel',
  //               style: PopMed.copyWith(
  //                   fontSize: 14.sp, color: Colors.grey[600])),
  //         ),
  //         TextButton(
  //           onPressed: () => showCheckoutDialog(context),
  //           child: Text('Logout',
  //               style: PopSemiBol.copyWith(
  //                   fontSize: 14.sp, color: const Color(0xFF2F5D62))),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  void showCheckoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        final RxBool isLoading = false.obs;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          elevation: 0,
          backgroundColor: Colors.white,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Are you sure you want to logout?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 30.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    /// YES BUTTON
                    Obx(
                          () => SizedBox(
                        width: 100.w,
                        height: 45.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                          ),
                          onPressed: isLoading.value
                              ? null
                              : () async {
                            isLoading.value = true;
                            try {
                              final token = AuthService.to.token.value;
                              await AuthProvider().logout(token);
                            } catch (_) {}
                            UserController.to.clearUser();
                            await AuthService.to.logout();
                            Get.delete<ProfileController>(force: true);
                            Get.offAllNamed(Routes.onboarding);
                          },
                          child: isLoading.value
                              ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                              : Text(
                            "Yes",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18.sp,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 20.w),

                    /// NO BUTTON
                    SizedBox(
                      width: 100.w,
                      height: 45.h,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.black, width: 1.5.w),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.r),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          "No",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 18.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}