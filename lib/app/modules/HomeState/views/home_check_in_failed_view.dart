import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../controllers/home_state_controller.dart';

class CheckInView extends GetView<HomeStateController> {
  const CheckInView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        leadingWidth: 56.w,
        titleSpacing: -20,
        leading: GestureDetector(
          onTap: () => Get.offAllNamed(Routes.homeState),
          child: Padding(
            padding: EdgeInsets.only(left: 8.w), // optional fine tuning
            child: const Icon(Icons.arrow_back_ios, color: Colors.black),
          ),
        ),
        title: Text(
          "An Home IndiaTour 2025-26",
          style: PopSemiBol.copyWith(color: Colors.black),
      ),
      ),
      // appBar: AppBar(
      //   backgroundColor: Colors.white,
      //   elevation: 0,
      //   automaticallyImplyLeading: false,
      //   title: Row(
      //     children: [
      //       Icon(Icons.location_on, color: Color(0XFFABAAB3), size: 24.sp),
      //       SizedBox(width: 8.w),
      //       Column(
      //         crossAxisAlignment: CrossAxisAlignment.start,
      //         children: [
      //           Text("Indore India",
      //               style: TextStyle(color: Colors.black, fontSize: 16.sp, fontWeight: FontWeight.bold)),
      //           GestureDetector(
      //             onTap: () => print("Change location"),
      //             child: Row(
      //               children: [
      //                 Text("Change", style: TextStyle(color: Color(0XFF8E8E93), fontSize: 12.sp)),
      //                 Icon(Icons.keyboard_arrow_down, size: 16.sp, color: Color(0XFF8E8E93)),
      //               ],
      //             ),
      //           ),
      //         ],
      //       ),
      //     ],
      //   ),
      //   actions: [
      //     IconButton(icon: Icon(Icons.favorite_border, color: Colors.black), onPressed: () {}),
      //     Padding(
      //       padding: EdgeInsets.only(right: 16.w, left: 8.w),
      //       child: GestureDetector(
      //         onTap: () => Get.toNamed(Routes.profile),
      //         child: CircleAvatar(
      //           radius: 20.r,
      //           backgroundImage: const AssetImage("assets/image/profile_login.jpg"),
      //         ),
      //       ),
      //     ),
      //   ],
      // ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 10.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(24.r),
                child: Image.asset("assets/image/smash.png", height: 280.h, width: double.infinity, fit: BoxFit.cover),
              ),
              SizedBox(height: 30.h),
              Image.asset("assets/image/exclamation.png", height: 48.h, width: 48.w),
              SizedBox(height: 5.h),
              Text("Check-In Failed",
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600, color: Colors.black)),
              SizedBox(height: 5.h),
              Text("You need to be at Smash & Sip check in!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14.sp, color: Color(0XFF8E8E93))),
              SizedBox(height: 70.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  onPressed: () => Get.toNamed(Routes.discover),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0XFFE07A5F),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                    elevation: 0,
                  ),
                  child: Text("Try Again",
                      style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500)),
                ),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: OutlinedButton(
                  onPressed: () => Get.offAllNamed(Routes.homeState),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.black),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                  ),
                  child: Text("Cancel",
                      style: TextStyle(color: Colors.black, fontSize: 16.sp, fontWeight: FontWeight.w500)),
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                "Having trouble? Check it your location services are enabled",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.sp, color: Colors.black, height: 1.5, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}