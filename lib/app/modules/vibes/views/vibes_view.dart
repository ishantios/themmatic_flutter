import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../home/controllers/home_controller.dart'; // ✅ ADD THIS
import '../controllers/vibes_controller.dart';

class VibesView extends GetView<VibesController> {
  const VibesView({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 60.h,
        automaticallyImplyLeading: false,
        titleSpacing: 16.w,

        // 🔥 UPDATED LOCATION UI
        title: Row(
          children: [
            Icon(Icons.location_on, color: Color(0XFFABAAB3), size: 28.sp),
            SizedBox(width: 6.w),

            Obx(() {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    homeController.cityName.value, // ✅ dynamic
                    style: PopMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      print("Change Location");
                    },
                    child: Row(
                      children: [
                        Text(
                          "Change ",
                          style: PopMdm.copyWith(
                            fontSize: 12.sp,
                            color: Colors.grey,
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 16.sp,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ],
        ),

        // 🔥 ACTIONS SAME
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.favorite_border,
                color: Color(0XFF303C42), size: 24.sp),
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.notifications_none,
                color: Color(0XFF303C42), size: 24.sp),
          ),
          Padding(
            padding: EdgeInsets.only(right: 14.w, left: 4.w),
            child: GestureDetector(
              onTap: () => Get.toNamed(Routes.profile),
              child: Obx(() {
                final profile   = Get.find<ProfileController>();
                final url       = profile.photoUrl.value;
                final localFile = profile.profilePhoto.value;

                return CircleAvatar(
                  radius: 18.r,
                  backgroundImage: url.isNotEmpty
                      ? NetworkImage(url) as ImageProvider
                      : localFile != null
                      ? FileImage(localFile) as ImageProvider
                      : const AssetImage("assets/image/profile_login.jpg"),
                );
              }),
            ),
          ),
        ],
      ),

      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              photoCard(context),
              videoCard(context),
              SizedBox(height: kBottomNavigationBarHeight + 16.h),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────── PHOTO CARD ─────────────────
Widget photoCard(BuildContext context) {
  return SizedBox(
    width: double.infinity,
    height: 650.h,
    child: Stack(
      children: [
        Image.asset(
          "assets/image/person_pic.jpg",
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
        ),
        Positioned(
          top: 15.h,
          left: 15.w,
          child: Row(
            children: [
              Icon(Icons.location_on, color: Color(0xFF43116A), size: 20.sp),
              SizedBox(width: 4.w),
              Text("5Km", style: PopReGu),
            ],
          ),
        ),
        Positioned(
          top: 15.h,
          right: 15.w,
          child: GestureDetector(
            onTap: () => print("Photo"),
            child: Icon(Icons.photo, color: Colors.white, size: 22.sp),
          ),
        ),
        Positioned(
          bottom: 0,
          child: Container(
            width: 1.sw,
            height: 133.h,
            padding: EdgeInsets.symmetric(horizontal: 21.w, vertical: 10.h),
            color: Colors.black.withOpacity(0.6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Arijit Singh -| Am Home India", style: MediumPopiMedi),
                SizedBox(height: 4.h),
                Text("Tour 2025-26 | Indore", style: MediumPopiMedi),
                SizedBox(height: 4.h),
                Text("India", style: MediumPopiMedi),
                SizedBox(height: 4.h),
                Text("Sat, 22 Nov, 7:00PM", style: PopReGu),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

// ───────────────── VIDEO CARD ─────────────────
Widget videoCard(BuildContext context) {
  return SizedBox(
    width: double.infinity,
    height: 650.h,
    child: Stack(
      children: [
        Image.asset(
          "assets/image/venue_1.jpg",
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
        ),
        Positioned(
          top: 15.h,
          left: 15.w,
          child: Row(
            children: [
              Icon(Icons.location_on, color: Color(0xFF43116A), size: 20.sp),
              SizedBox(width: 4.w),
              Text("5Km", style: PopReGu),
            ],
          ),
        ),
        Positioned(
          top: 15.h,
          right: 15.w,
          child: GestureDetector(
            onTap: () => print("video"),
            child: Icon(Icons.photo, color: Colors.white, size: 22.sp),
          ),
        ),
        Positioned(
          bottom: 0,
          child: Container(
            width: 1.sw,
            height: 133.h,
            padding: EdgeInsets.symmetric(horizontal: 21.w, vertical: 10.h),
            color: Colors.black.withOpacity(0.6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Arijit Singh -| Am Home India", style: MediumPopiMedi),
                SizedBox(height: 4.h),
                Text("Tour 2025-26 | Indore", style: MediumPopiMedi),
                SizedBox(height: 4.h),
                Text("India", style: MediumPopiMedi),
                SizedBox(height: 4.h),
                Text("Sat, 22 Nov, 7:00PM", style: PopReGu),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}