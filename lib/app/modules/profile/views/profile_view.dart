import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tap/app/modules/profile/controllers/profile_controller.dart';
import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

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
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: 18.sp,
                    color: Colors.black,
                  ),
                ),
                SizedBox(width: 10.w),
                Text(
                  'Profile',
                  style: PopSemiBol.copyWith(color: Colors.black),
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.settings, color: Colors.black, size: 24.sp),
            ),
            SizedBox(width: 8.w),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 0.h),
                Stack(
                  children: [
                    Container(
                      height: 380.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, spreadRadius: 2)],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: Obx(() {
                          final profile  = Get.find<ProfileController>();
                          final url       = profile.photoUrl.value;
                          final localFile = profile.profilePhoto.value;

                          return url.isNotEmpty
                              ? Image.network(url, fit: BoxFit.cover)
                              : localFile != null
                              ? Image.file(localFile, fit: BoxFit.cover)
                              : Image.asset("assets/image/person_pic.jpg", fit: BoxFit.cover);
                        }),
                      ),
                    ),
                    Obx(() => controller.isVerified.value
                        ? const SizedBox()
                        : Positioned(
                      bottom: 0.h,
                      left: 0.w,
                      right: 0.w,
                      child: GestureDetector(
                        onTap: () => controller.isVerified.value = true,
                        child: Container(
                          height: 54.h,
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: const Color(0XFF2F5D62),
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Verified your profile",
                                style: PopSemibold.copyWith(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                ),
                              ),
                              Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18.sp,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ))
                  ],
                ),
                SizedBox(height: 25.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Obx(() => Text(
                                "${controller.name.value}, ${controller.ageObs.value}",
                                style: PopSemiBol.copyWith(fontSize: 24.sp, color: Colors.black),
                              )),
                              SizedBox(width: 8.w),
                              Obx(() => controller.isVerified.value
                                  ? Image.asset("assets/image/verified.png", height: 22.h, width: 22.w)
                                  : const SizedBox()),
                            ],
                          ),
                          SizedBox(height: 4.h),
                          Obx(() => Text(
                            controller.profession.value,
                            style: RegReg.copyWith(fontSize: 16.sp, color: Colors.grey[1000]),
                          )),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.toNamed(Routes.editProfile),
                      child: Container(
                        height: 52.h,
                        width: 52.w,
                        decoration: const BoxDecoration(color: Color(0XFF2F5D62), shape: BoxShape.circle),
                        child: Center(
                          child: Image.asset(
                            "assets/image/Edit.png",
                            height: 22.h,
                            width: 22.w,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // ── Attributes Row ─────────────────────────────────
                Obx(() {
                  final hasGender       = controller.gender.value.isNotEmpty;
                  final hasRelationship = controller.relationship.value.isNotEmpty;
                  final hasPersonality  = controller.personality.value.isNotEmpty;

                  final relationshipImage = controller.relationshipList
                      .firstWhere(
                        (r) => r['title'] == controller.relationship.value,
                    orElse: () => <String, dynamic>{'image': 'assets/image/relationship.png'},
                  )['image'] as String;

                  // ✅ FIXED: orElse now returns Map<String, dynamic>
                  final genderImage = controller.genderList
                      .firstWhere(
                        (g) => g['title']== controller.gender.value,
                    orElse: () => <String, dynamic>{'image': 'assets/image/Male.png'},
                  )['image'] as String;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      if (hasGender) ...[
                        _attributeItem(null, controller.gender.value, imagePath: genderImage),
                        SizedBox(width: 25.w),
                      ],
                      if (hasRelationship) ...[
                        _attributeItem(null, controller.relationship.value, imagePath: relationshipImage),
                        SizedBox(width: 25.w),
                      ],
                      if (hasPersonality)
                        _attributeItem(null, controller.personality.value, imagePath: 'assets/image/introvert.png'),
                    ],
                  );
                }),

                SizedBox(height: 15.h),
                const Divider(thickness: 1),

                // ── About Me (constant) ────────────────────────────
                SizedBox(height: 15.h),
                Text("About Me", style: PopMed.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                SizedBox(height: 8.h),
                Text(
                  "i am a good listener who enjoy meaningful conversation to understand and appreciate each other perspectives.",
                  style: RegReg.copyWith(fontSize: 15.sp, color: Colors.black87, fontWeight: FontWeight.w400, height: 1.5),
                ),
                SizedBox(height: 15.h),
                const Divider(thickness: 1),

                // ── Vibes ──────────────────────────────────────────
                // ✅ Always show heading, only show chips if not empty
                SizedBox(height: 15.h),
                Text("Vibes", style: PopMed.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                Obx(() {
                  final vibes = controller.vibes
                      .where((v) => v.trim().isNotEmpty)
                      .toList();
                  if (vibes.isEmpty) {
                    return SizedBox(height: 15.h);
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: vibes.map((vibe) => _chipItem(vibe)).toList(),
                      ),
                      SizedBox(height: 15.h),
                    ],
                  );
                }),
                const Divider(thickness: 1),

                // ── Language Known ─────────────────────────────────
                // ✅ Always show heading, only show chips if not empty
                SizedBox(height: 15.h),
                Text("Language Known", style: PopMed.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                Obx(() {
                  final langs = controller.language
                      .where((l) => l.trim().isNotEmpty)
                      .toList();
                  if (langs.isEmpty) {
                    return SizedBox(height: 15.h);
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: langs.map((lang) => _chipItem(lang)).toList(),
                      ),
                      SizedBox(height: 15.h),
                    ],
                  );
                }),
                const Divider(thickness: 1),

                // ── Smoke ──────────────────────────────────────────
                // ✅ Always show heading, only show chip if not empty
                SizedBox(height: 15.h),
                Text("Smoke", style: PopMed.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                Obx(() {
                  if (controller.smoke.value.trim().isEmpty) {
                    return SizedBox(height: 15.h);
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12.h),
                      _chipItem(controller.smoke.value),
                      SizedBox(height: 15.h),
                    ],
                  );
                }),
                const Divider(thickness: 1),

                // ── Drink ──────────────────────────────────────────
                // ✅ Always show heading, only show chip if not empty
                SizedBox(height: 15.h),
                Text("Drink", style: PopMed.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                Obx(() {
                  if (controller.drink.value.trim().isEmpty) {
                    return SizedBox(height: 15.h);
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12.h),
                      _chipItem(controller.drink.value),
                      SizedBox(height: 15.h),
                    ],
                  );
                }),
                const Divider(thickness: 1),

                // ── Social Media (constant) ────────────────────────
                SizedBox(height: 15.h),
                Text("Social Media", style: PopMed.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _socialIcon(Icons.facebook),
                    SizedBox(width: 20.w),
                    _socialImage("assets/image/insta.png"),
                    SizedBox(width: 20.w),
                    _socialImage("assets/image/in.png"),
                    SizedBox(width: 20.w),
                    _socialImage("assets/image/X.png"),
                  ],
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _attributeItem(
      IconData? icon,
      String label, {
        String? imagePath,
        double? imageWidth,
        double? imageHeight,
        double? iconSize,
      }) {
    return Row(
      children: [
        if (imagePath != null)
          Image.asset(
            imagePath,
            width: imageWidth ?? 16.w,
            height: imageHeight ?? 16.h,
            fit: BoxFit.contain,
          )
        else if (icon != null)
          Icon(icon, size: iconSize ?? 16.sp, color: Colors.black54),
        SizedBox(width: 4.w),
        Text(label, style: PopMed.copyWith(fontSize: 12.sp)),
      ],
    );
  }

  Widget _chipItem(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F5),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(label, style: RegReg.copyWith(fontSize: 14.sp, color: Colors.black87)),
    );
  }

  Widget _socialIcon(IconData icon) {
    return Container(
      height: 44.h,
      width: 44.w,
      decoration: const BoxDecoration(color: Color(0xFF2F5D62), shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 20.sp),
    );
  }

  Widget _socialImage(String asset) {
    return Container(
      height: 44.h,
      width: 44.w,
      padding: EdgeInsets.all(12.r),
      decoration: const BoxDecoration(color: Color(0xFF2F5D62), shape: BoxShape.circle),
      child: Image.asset(asset, color: Colors.white, fit: BoxFit.contain),
    );
  }
}