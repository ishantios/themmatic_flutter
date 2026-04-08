import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/home_state_controller.dart';

class AddStoryView extends GetView<HomeStateController> {
  const AddStoryView({super.key});

  final List<Map<String, dynamic>> _images = const [
    {'path': 'assets/image/nagarjun.jpg', 'tall': true},
    {'path': 'assets/image/kartik.jpg', 'tall': true},
    {'path': 'assets/image/imraan.jpg', 'tall': true},
    {'path': 'assets/image/event1.jpg', 'tall': false},
    {'path': 'assets/image/event2.jpg', 'tall': false},
    {'path': 'assets/image/event3.jpg', 'tall': false},
  ];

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
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back_ios, color: Colors.black),
        ),
        title: Text("Gallery", style: PopSemiBol.copyWith(fontSize: 20.sp, color: Colors.black)),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(2.r),
          child: _buildStaggeredGrid(context),
        ),
      ),
    );
  }

  Widget _buildStaggeredGrid(BuildContext context) {
    final col1 = [_images[0], _images[3]];
    final col2 = [_images[1], _images[4]];
    final col3 = [_images[2], _images[5]];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildColumn(col1)),
        SizedBox(width: 2.w),
        Expanded(child: _buildColumn(col2)),
        SizedBox(width: 2.w),
        Expanded(child: _buildColumn(col3)),
      ],
    );
  }

  Widget _buildColumn(List<Map<String, dynamic>> items) {
    return Column(
      children: items.map((item) {
        return Padding(
          padding: EdgeInsets.only(bottom: 2.h),
          child: ClipRRect(
            borderRadius: BorderRadius.zero,
            child: SizedBox(
              height: 200.h,
              width: double.infinity,
              child: Image.asset(item['path'] as String, fit: BoxFit.cover),
            ),
          ),
        );
      }).toList(),
    );
  }
}