import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2F5D62),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 50.h),
            Center(
              child: SvgPicture.asset(
                "assets/image/Tap_Logo.svg",
                colorFilter: const ColorFilter.mode(
                  Color(0xFFFFFFFF),
                  BlendMode.srcIn,
                ),
                height: 67.h,
                width: 75.w,
                fit: BoxFit.fill,
              ),
            ),
            SizedBox(height: 20.h),

            // ── Heading text ──
            Padding(
              padding: EdgeInsets.only(left: 24.w),
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Connect\nfriends\n",
                      style: Caros.copyWith(
                        fontSize: 68.sp,
                        fontWeight: FontWeight.w400,
                        height: 1.15,
                        letterSpacing: 0,
                        shadows: const [
                          Shadow(offset: Offset(-1, -1), color: Colors.black),
                          Shadow(offset: Offset(1, -1), color: Colors.black),
                          Shadow(offset: Offset(1, 1), color: Colors.black),
                          Shadow(offset: Offset(-1, 1), color: Colors.black),
                        ],
                      ),
                    ),
                    TextSpan(
                      text: "easily &\nquickly",
                      style: Caros.copyWith(
                        fontSize: 68.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        letterSpacing: 0,
                        shadows: const [
                          Shadow(offset: Offset(-1, -1), color: Colors.black),
                          Shadow(offset: Offset(1, -1), color: Colors.black),
                          Shadow(offset: Offset(1, 1), color: Colors.black),
                          Shadow(offset: Offset(-1, 1), color: Colors.black),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // ── Description — 14px Poppins, left: 24px ──
            Padding(
              padding: EdgeInsets.only(left: 24.w),
              child: Text(
                "Our Tap app is the perfect way to stay\nconnected with friends and family.",
                style: PopLigh.copyWith(
                  fontSize: 14.sp,
                  height: 26 / 14,
                  letterSpacing: 0,
                  color: const Color(0xFFDEDEDE),
                ),
              ),
            ),

            const Spacer(),

            // ── Buttons ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  // Create an account — filled orange, radius 10
                  SizedBox(
                    height: 48.h,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE07A5F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () => Get.toNamed(Routes.number),
                      child: Text(
                        "Create an account",
                        style: PopMediu.copyWith(fontSize: 18.sp),
                      ),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // I have an account — transparent with white border
                  // I have an account — white background with white border
                  SizedBox(
                    height: 48.h,
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(
                          color: Color(0xFFFFFFFF),
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      onPressed: () => Get.toNamed(Routes.number),
                      child: Text(
                        "I have an account",
                        style: PopMed.copyWith(
                          fontSize: 18.sp,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 30.h),

                  // ── Term & Condition — centered, left: 73px ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Term & Condition , ",
                        style: PopLigh.copyWith(
                          fontSize: 14.sp,
                          height: 1,
                          letterSpacing: 0.1,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {},
                        child: Text(
                          "Privacy Policy",
                          style: PopLigh.copyWith(
                            fontSize: 14.sp,
                            height: 1,
                            letterSpacing: 0.1,
                            color: Colors.white,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}