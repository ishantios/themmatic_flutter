import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/appcolors.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/update_vibes_controllers.dart';

class UpdateVibesView extends GetView<UpdateVibesController> {
  const UpdateVibesView({super.key});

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
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 5.h),
            Text(
              "Update your vibes",
              style: PopSemiBol.copyWith(
                fontSize: 24.sp,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              "Select the vibes you enjoy being around.",
              style: popLWC.copyWith(
                fontSize: 14.sp,
                height: 1.5,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 20.h),
            Expanded(
              child: SingleChildScrollView(
                child: Obx(() => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: controller.vibeCategories.entries.map((entry) {
                    final label = entry.key == 'Calm' ? 'Calm' : entry.key;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: PopSemiBol.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Wrap(
                          spacing: 10.w,
                          runSpacing: 10.h,
                          children: entry.value.map((vibe) {
                            final sel = controller.selectedVibes.contains(vibe);
                            return GestureDetector(
                              onTap: () => controller.toggleVibe(vibe),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 9.h,
                                ),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? const Color(0xFFE8F4F2)
                                      : const Color(0xFFF1F1F1),
                                  borderRadius: BorderRadius.circular(30.r),
                                  border: Border.all(
                                    color: sel
                                        ? AppColors.colorGLColor
                                        : Colors.transparent,
                                    width: 1.2,
                                  ),
                                ),
                                child: Text(
                                  vibe,
                                  style: PopSemiBol.copyWith(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                    color: sel
                                        ? AppColors.colorGLColor
                                        : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 20.h),
                      ],
                    );
                  }).toList(),
                )),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 25.h),
          child: SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: () => controller.updateVibes(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE07A5F),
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