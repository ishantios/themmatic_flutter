import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/appcolors.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/update_gender_controller.dart';

class UpdateGenderView extends GetView<UpdateGenderController> {
  const UpdateGenderView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black, size: 28.sp),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),
            Text(
              "Update your gender",
              style: PopSemiBol.copyWith(fontSize: 26.sp, color: Colors.black),
            ),
            SizedBox(height: 40.h),
            Text(
              "We love that you're here. pick the gender that best describes you, then add more about it if you like.",
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF525252),
                height: 22 / 14,
                letterSpacing: 0,
              ),
            ),
            SizedBox(height: 50.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GenderCard(
                  title: "Man",
                  imagePath: "assets/image/Male.svg",
                  controller: controller,
                ),
                GenderCard(
                  title: "Woman",
                  imagePath: "assets/image/Female.svg",
                  controller: controller,
                ),
                GenderCard(
                  title: "Non Binary",
                  imagePath: "assets/image/other.svg",
                  controller: controller,
                ),
              ],
            ),
            SizedBox(height: 40.h),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14.sp,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: "You can always update this later. ",
                    style: TextStyle(
                      color: Colors.black.withOpacity(0.7),
                      fontSize: 14.sp,
                    ),
                  ),
                  TextSpan(
                    text: "A note about gender on Tap.",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 25.h),
          child: SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: () => controller.updateGender(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0XFFE07A5F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                "Update",
                style: PopMediu.copyWith(
                  color: Colors.white,
                  fontSize: 18.sp,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ✅ Single GenderCard — only imagePath, no IconData conflict
class GenderCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final UpdateGenderController controller;

  const GenderCard({
    super.key,
    required this.title,
    required this.imagePath,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bool isSelected = controller.selectedGender.value == title;
      return GestureDetector(
        onTap: () => controller.selectGender(title),
        child: Container(
          width: 100.w,
          height: 110.h,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : const Color(0xFFEEEEEE),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isSelected ? AppColors.colorGLColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                imagePath,
                width: 66.w,
                height: 36.h,
              ),
              SizedBox(height: 6.h),
              Text(
                title,
                style: PopSemiBol.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}