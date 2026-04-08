import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:tap/app/bottom_nevi/bottom_navi.dart';
import 'package:tap/core/constant/appcolors.dart';
import '../../../../core/constant/styles.dart';
import '../../../../widget/categories_widget.dart';
import '../../../../widget/home_state_widget.dart';
import '../../../routes/app_pages.dart';
import '../../home/views/home_view.dart';
import '../controllers/home_state_controller.dart';

class HomeStateView extends GetView<HomeStateController> {
  const HomeStateView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.colorWhite,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            /// IMAGE APP BAR
            SliverAppBar(
              toolbarHeight: 650.h, // ✅
              backgroundColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: false,
              flexibleSpace: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20.r), // ✅
                ),
                child: Stack(
                  children: [
                    Image.asset(
                      "assets/image/arjit.jpg",
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),

                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.0),
                            Colors.transparent,
                            Colors.white,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),

                    /// Back button
                    Positioned(
                      top: 16.h,
                      left: 16.w,
                      child: GestureDetector(
                        onTap: () {
                          Get.offAll(() => BottomNavView());
                        },
                        child: Container(
                          height: 32.h,
                          width: 32.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withOpacity(0.4),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 18.sp, // adjusted from 28 → responsive
                          ),
                        ),
                      ),
                    ),

                    /// Right icon
                    Positioned(
                      top: 16.h,
                      right: 16.w,
                      child: Container(
                        height: 32.h,
                        width: 32.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 1.w,
                            color: AppColors.colorWhite,
                          ),
                        ),
                        child: Icon(
                          Icons.favorite,
                          color: AppColors.colorWhite,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// CONTENT
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),

                  /// Chips
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _chipButton("Live stats", true),
                      SizedBox(width: 5.w),
                      GestureDetector(
                        onTap: () => Get.toNamed(Routes.review),
                        child: _chipButton("Write Review", false),
                      ),
                      SizedBox(width: 5.w),
                      GestureDetector(
                        onTap: () => Get.toNamed(Routes.addStory),
                        child: _chipButton("Browse Gallery", false),
                      ),
                    ],
                  ),

                  /// Details
                  Padding(
                    padding: EdgeInsets.all(12.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Sat, 22 Nov, 7:00PM ", style: RobMed),
                        SizedBox(height: 6.h),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                "Arijit Singh -| Am Home IndiaTour 2025-26 | Indore",
                                style: PopMedium,
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      height: 20.h,
                                      width: 20.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2F5D62),
                                        borderRadius: BorderRadius.circular(6.r),
                                      ),
                                      child: Icon(
                                        Icons.star,
                                        size: 14.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 5.w),
                                    Padding(
                                      padding: EdgeInsets.only(right: 10.w),
                                      child: Text("4.1", style: PopMedi),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),

                        SizedBox(height: 10.h),
                        Text(
                          "Lorem Ipsum is simply dummy text of the printing and typesetting industry.",
                          style: Regpop,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  /// Check-in button
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 13.w),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0XFFE07A5F),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => _premiumDialog(),
                          );
                        },
                        child: Text("Check In", style: PopMediu),
                      ),
                    ),
                  ),

                  homeState(controller),

                  /// Vibe Indicator
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.only(left: 10.w),
                    child: Text("Vibe Indicator", style: InterBol),
                  ),
                  SizedBox(height: 10.h),
                  Padding(
                    padding: EdgeInsets.only(left: 10.w),
                    child: CategoryChips(),
                  ),

                  /// Other Details
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.only(left: 10.w),
                    child: Text("Other Details", style: InterBol),
                  ),
                  SizedBox(height: 10.h),
                  Padding(
                    padding: EdgeInsets.only(left: 10.w),
                    child: Text(
                      "Lorem Ipsum is simply dummy text...",
                      style: InterReqular,
                    ),
                  ),

                  SizedBox(height: 20.h),

                  /// Map
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 20.r,
                            offset: Offset(0.w, 4.h),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18.r),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 160.h,
                              child: Obx(
                                    () => GoogleMap(
                                  onMapCreated: controller.onMapCreated,
                                  initialCameraPosition: CameraPosition(
                                    target: controller.initialPosition,
                                    zoom: 13,
                                  ),
                                  markers: controller.markers.toSet(),
                                  zoomControlsEnabled: false,
                                  scrollGesturesEnabled: false,
                                  zoomGesturesEnabled: false,
                                  rotateGesturesEnabled: false,
                                  tiltGesturesEnabled: false,
                                  myLocationButtonEnabled: false,
                                  compassEnabled: false,
                                  liteModeEnabled: true,
                                ),
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              color: const Color(0xFFC9735A),
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: Text(
                                'Google Map',
                                textAlign: TextAlign.center,
                                style: PopMedWhi,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Dialog
  Widget _premiumDialog() {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Container(
        width: 350.w,
        height: 300.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          color: const Color(0XFFFFFFFF),
        ),
        child: Column(
          children: [
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/image/premium.png",
                  height: 32.h,
                  width: 32.w,
                ),
                SizedBox(width: 5.w),
                Text("Premium Unlocked", style: SemiBoldPop),
              ],
            ),
            SizedBox(height: 15.h),
            Divider(height: 30.h, thickness: 1),
            Text(
              "Congrats you got free premium membership feature",
              textAlign: TextAlign.center,
              style: TextRegulaPopBlack,
            ),
            SizedBox(height: 20.h),
            featureItem("Unlimited Knocks"),
            featureItem("Unlimited Check-ins"),
            featureItem("Unlimited Retains"),
            Divider(height: 30.h, thickness: 1),
            GestureDetector(
              onTap: () => Get.toNamed(Routes.checkFailed),
              child: Container(
                width: 180.w,
                height: 40.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                  color: const Color(0XFFE07A5F),
                ),
                child: Center(
                  child: Text("Continue", style: PopSemibold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chips
Widget _chipButton(String text, bool selected) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
    decoration: BoxDecoration(
      color: selected ? Colors.black : Colors.transparent,
      borderRadius: BorderRadius.circular(25.r),
      border: Border.all(color: Colors.black, width: 1.w),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12.sp,
        color: selected ? Colors.white : Colors.black,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

/// Feature item
Widget featureItem(String text) {
  return Padding(
    padding: EdgeInsets.only(left: 21.w),
    child: Row(
      children: [
        Icon(Icons.check_circle, color: Colors.lightGreen, size: 14.sp),
        SizedBox(width: 8.w),
        Text(text, style: TextRegulaPopBlack),
      ],
    ),
  );
}