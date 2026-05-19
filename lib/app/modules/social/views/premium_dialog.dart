import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';

class PremiumDialog extends StatelessWidget {
  const PremiumDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.08,
        vertical: screenHeight * 0.1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      backgroundColor: Colors.white,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/image/premium.png",
                  height: 32.h,
                  width: 32.w,
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    "Premium Unlocked",
                    style: SemiBoldPop,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Divider(thickness: 1, height: 1),
            SizedBox(height: 16.h),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextRegulaPopBlack,
                children: [
                  const TextSpan(text: "Congrats you got "),
                  TextSpan(
                    text: "free premium",
                    style: TextRegulaPopBlack.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const TextSpan(text: " membership feature"),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            _featureItem("Unlimited Knocks"),
            SizedBox(height: 10.h),
            _featureItem("Unlimited Check-ins"),
            SizedBox(height: 10.h),
            _featureItem("Unlimited Retains"),
            SizedBox(height: 20.h),
            Divider(thickness: 1, height: 1),
            SizedBox(height: 20.h),
            GestureDetector(
              onTap: () => Get.toNamed(Routes.discover),
              child: Container(
                width: double.infinity,
                height: 48.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: const Color(0xFFE07A5F),
                ),
                alignment: Alignment.center,
                child: Text("Continue", style: PopSemibold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureItem(String text) {
    return Row(
      children: [
        Icon(Icons.check_circle, color: Colors.lightGreen, size: 18.sp),
        SizedBox(width: 10.w),
        Flexible(child: Text(text, style: TextRegulaPopBlack)),
      ],
    );
  }
}