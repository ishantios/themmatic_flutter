import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tap/app/modules/HomeState/controllers/home_state_controller.dart';
import '../../../../core/constant/styles.dart';

class Review extends GetView<HomeStateController> {
  const Review({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        leadingWidth: 56.w,
        titleSpacing: -15,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Padding(
            padding: EdgeInsets.only(left: 8.w), // optional fine tuning
            child: const Icon(Icons.arrow_back_ios, color: Colors.black),
          ),
        ),

        title: Text(
          "Review",
          style: PopSemiBol.copyWith(fontSize: 20.sp, color: Colors.black)),
        ),

      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 40.h),
            Row(
              children: const [
                Icon(Icons.star, color: Colors.yellow,),
                SizedBox(width: 7),
                Icon(Icons.star, color: Colors.yellow),
                SizedBox(width: 7),
                Icon(Icons.star, color: Colors.yellow),
                SizedBox(width: 7),
                Icon(Icons.star, color: Colors.grey),
                SizedBox(width: 7),
                Icon(Icons.star, color: Colors.grey),
              ],
            ),
            SizedBox(height: 20.h),
            TextField(
              controller: controller.reviewController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: "Write your reviews",
                hintStyle: RegReg,
                contentPadding: EdgeInsets.all(14.r),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide:  BorderSide(color: Color(0xFF525252)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide:  BorderSide(color: Color(0xFF525252), width: 1),
                ),
              ),
            ),
            SizedBox(height: 25.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0XFFE07A5F),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                  elevation: 0,
                ),
                onPressed: () => print(controller.reviewController.text),
                child: Text("Review", style: PopMediu.copyWith(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}