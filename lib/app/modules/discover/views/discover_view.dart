import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constant/styles.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/user_controller.dart';
import '../../../../widget/smash.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/discover_controller.dart';

class DiscoverView extends GetView<DiscoverController> {
  const DiscoverView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0XFFFFFFFF),

      /// 🔥 APPBAR
      appBar: AppBar(
        leadingWidth: 56.w,
        titleSpacing: -20,
        backgroundColor: const Color(0XFFFFFFFF),
        title: Text('Smash & Sip', style: SemiPop),
        centerTitle: false,
        toolbarHeight: 56.h,

        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: const Icon(Icons.arrow_back_ios),
        ),

        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /// ➕ ADD STORY
              GestureDetector(
                onTap: () {
                  openCamera();
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline, size: 24.sp),
                    Text(
                      "Add Stories",
                      style: TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 16.w),

              /// 🚪 CHECKOUT + TIMER
              GestureDetector(
                onTap: () {
                  showCheckoutDialog(context);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      "assets/image/check-out.png",
                      width: 24.w,
                      height: 24.h,
                    ),
                    Text(
                      "01:30:59",
                      style: TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 10.w),
            ],
          ),
        ],
      ),

      /// 🔥 BODY
      body: Column(
        children: [
          SizedBox(height: 10.h),

          /// TABS
          Obx(
                () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(controller.tabs.length, (index) {
                bool isSelected = controller.selectedIndex.value == index;

                return GestureDetector(
                  onTap: () {
                    controller.changeTab(index);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 25.h,
                        width: 81.w,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0XFF2F5D62)
                              : Colors.transparent,
                        ),
                        child: Center(
                          child: Text(
                            controller.tabs[index],
                            style: PopBoldPo.copyWith(
                              color: isSelected
                                  ? const Color(0XFFFFFFFF)
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Container(
                        width: 85.w,
                        height: 3.h,
                        color: isSelected
                            ? const Color(0XFF2F5D62)
                            : Colors.transparent,
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),

          SizedBox(height: 15.h),

          /// TAB CONTENT
          Expanded(
            child: Obx(() {
              switch (controller.selectedIndex.value) {
                case 0:
                  return DiscoverTab();

                case 1:
                  return requestTab(controller);

                case 2:
                  return storiesTab(controller);

                case 3:
                  return matchesTab(controller);

                default:
                  return DiscoverTab();
              }
            }),
          ),

          SizedBox(height: 40.h),
        ],
      ),
    );
  }

  /// 📸 CAMERA FUNCTION
  void openCamera() async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
    );

    if (image != null) {
      print("Captured: ${image.path}");
    }
  }

  // Replace your existing showCheckoutDialog with this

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
                    Obx(() => SizedBox(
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

                          // ── Call logout API ──────────────────
                          try {
                            final token = AuthService.to.token.value;
                            await AuthProvider().logout(token);
                          } catch (_) {
                            // Proceed with local logout even if API fails
                          }

                          // ── Clear local state ────────────────
                          UserController.to.clearUser();
                          await AuthService.to.logout(); // clears token from prefs
                          Get.delete<ProfileController>(force: true);

                          // ── Navigate ─────────────────────────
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
                    )),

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
                )
              ],
            ),
          ),
        );
      },
    );
  }
}