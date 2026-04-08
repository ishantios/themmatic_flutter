import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/update_personality_controller.dart';

class UpdatePersonalityView extends StatelessWidget {
  final UpdatePersonalityController controller =
  Get.put(UpdatePersonalityController());
  UpdatePersonalityView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back_ios, color: Colors.black),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 22.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 5.h),
              Text(
                "What's Your Personality?",
                style: PopSemiBol.copyWith(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                "You can change this later. It'll show on your profile.",
                style: popLWC.copyWith(
                  fontSize: 14.sp,
                  height: 1.5,
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(height: 35.h),
              Row(
                children: [
                  Personality(
                    title: "introvert",
                    image: "assets/image/introvert.png",
                    controller: controller,
                  ),
                  SizedBox(width: 14.w),
                  Personality(
                    title: "extrovert",
                    image: "assets/image/extrovert.png",
                    controller: controller,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
          child: GestureDetector(
            onTap: () => controller.updatePersonality(),
            child: Container(
              height: 48.h,
              decoration: BoxDecoration(
                color: const Color(0XFFE07A5F),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: Text(
                  "Update",
                  style: PopMediu.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Personality extends StatelessWidget {
  final String title;
  final String image;
  final UpdatePersonalityController controller;

  const Personality({
    super.key,
    required this.title,
    required this.image,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bool sel = controller.selectedPersonal.value == title;
      return Expanded(
        child: GestureDetector(
          onTap: () => controller.selectPersonal(title),
          child: Container(
            height: 150.h,
            decoration: BoxDecoration(
              color: sel ? Colors.white : const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: sel ? const Color(0xFF2F5D62) : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(image, width: 40.w, height: 40.h),
                SizedBox(height: 10.h),
                Text(
                  title,
                  style: PopSemiBol.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}