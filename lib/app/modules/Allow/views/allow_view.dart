import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constant/appcolors.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/allow_controller.dart';

class AllowView extends GetView<AllowController> {
  const AllowView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.colorWhite,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: controller.pageController,
                physics: NeverScrollableScrollPhysics(),
                children: [
                  notificationPage(),
                  locationPage(),
                ],
              ),
            ),
            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }

  Widget notificationPage() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset("assets/image/bell.png", height: 150.h, width: 150.w),
                  SizedBox(height: 30.h),
                  Text("Don't miss a beat, or a match", style: PopSemiBol),
                  SizedBox(height: 20.h),
                  Text(
                    "Turn on your notifications so we can let you know when you have new Knocks, retain, or messages.",
                    style: popLWC,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0XFFE07A5F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              onPressed: controller.nextPage,
              child: Text("Allow notification", style: PopMediu),
            ),
          ),
          SizedBox(height: 10.h),
          TextButton(
            onPressed: controller.skip,
            child: Text("Not now", style: PopMedium),
          ),
          SizedBox(height: 30.h),
        ],
      ),
    );
  }

  Widget locationPage() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset("assets/image/map.png", height: 150.h, width: 150.w),
                  SizedBox(height: 30.h),
                  Text(
                    "Allow location to discover matches and moments happening close to you.",
                    style: PopSemiBol,
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    "Turn on your location so we can \nfind nearby matches. Your location \nis never shared.",
                    style: popLWC,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0XFFE07A5F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              onPressed: controller.nextPage,
              child: Text("Allow notification", style: PopMediu),
            ),
          ),
          SizedBox(height: 10.h),
          TextButton(
            onPressed: controller.skip,
            child: Text("Not now", style: PopMedium),
          ),
          SizedBox(height: 30.h),
        ],
      ),
    );
  }
}