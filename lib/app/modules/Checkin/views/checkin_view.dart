import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constant/styles.dart';
import '../controllers/checkin_controller.dart';

class CheckinView extends GetView<CheckinController> {
  const CheckinView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 400.h,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRRect(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
          child: Stack(
            children: [
              Image.asset(
                "assets/image/arjit.jpg",
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
              Positioned(
                top: 40.h,
                left: 10.w,
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(Icons.arrow_back_outlined, color: Colors.white, size: 28.sp),
                ),
              ),
              Positioned(
                top: 40.h,
                right: 10.w,
                child: Container(
                  height: 32.h,
                  width: 32.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(width: 1, color: Color(0xFFFFBB1D)),
                  ),
                  child: Icon(Icons.star, color: Color(0xFFFFBB1D), size: 20.sp),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black.withOpacity(0.0), Colors.transparent, Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _chipButton("Live stats", true),
              SizedBox(width: 5.w),
              _chipButton("Write Review", false),
              SizedBox(width: 5.w),
              _chipButton("Browse Gallery", false),
              SizedBox(height: 20.h),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(12.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Sat, 22 Nov, 7:00PM ", style: RobMed),
                    SizedBox(height: 6.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text("Arijit Singh -| Am Home IndiaTour\n2025-26 | Indore", style: PopMedium),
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
                                    color: Color(0xFF43116A),
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: Icon(Icons.star, size: 14.sp, color: Colors.white),
                                ),
                                SizedBox(width: 5.w),
                                Padding(
                                  padding: EdgeInsets.only(right: 10.w),
                                  child: Text("4.1".toString(), style: PopMedi),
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
            ],
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: 330.17.w,
            height: 48.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: () {},
              child: Text("Check In", style: PopMediu),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _chipButton(String text, bool selected) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
    decoration: BoxDecoration(
      color: selected ? Colors.black : Colors.transparent,
      borderRadius: BorderRadius.circular(17.r),
      border: Border.all(color: Colors.black),
    ),
    child: Text(
      text,
      style: TextStyle(color: selected ? Colors.white : Colors.black, fontWeight: FontWeight.w500),
    ),
  );
}