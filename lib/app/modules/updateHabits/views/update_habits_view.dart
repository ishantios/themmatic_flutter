// ─────────────────────────────────────────────
// update_habits_view.dart
// ─────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/update_habits_controller.dart';

class UpdateHabitsView extends GetView<UpdateHabitsController> {
  const UpdateHabitsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black, size: 22.sp),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10.h),
              Text("Update your Habits", style: PopSemiBol.copyWith(fontSize: 26.sp)),
              SizedBox(height: 25.h),
              Text("Do their habits match yours? You go first.",
                  style: TextStyle(fontSize: 16.sp, color: Colors.black.withOpacity(0.5))),
              SizedBox(height: 35.h),
              Text("How often do you drink?",
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600)),
              SizedBox(height: 15.h),
              Obx(() => Wrap(
                spacing: 12.w,
                runSpacing: 12.h,
                children: controller.drinkOptions
                    .map((option) => optionWidget(option: option, selectedValue: controller.selectedDrink))
                    .toList(),
              )),
              SizedBox(height: 35.h),
              Text("How often do you Smoke?",
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600)),
              SizedBox(height: 15.h),
              Obx(() => Wrap(
                spacing: 12.w,
                runSpacing: 12.h,
                children: controller.smokeOptions
                    .map((option) => optionWidget(option: option, selectedValue: controller.selectedSmoke))
                    .toList(),
              )),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 20.h),
          child: SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: () => controller.updateHabits(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0XFFE07A5F),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
              ),
              child: Text("Update", style: PopMediu.copyWith(color: Colors.white, fontSize: 18.sp)),
            ),
          ),
        ),
      ),
    );
  }

  Widget optionWidget({required String option, required RxString selectedValue}) {
    bool isSelected = selectedValue.value == option;
    return GestureDetector(
      onTap: () => selectedValue.value = option,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 12.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.r),
          color: isSelected ? const Color(0XFFE6F3F4) : const Color(0XFFF2F2F2),
          border: Border.all(color: isSelected ? const Color(0XFFD1E8EA) : const Color(0XFFE0E0E0), width: 1),
        ),
        child: Text(option,
            style: TextStyle(fontSize: 15.sp, color: Colors.black.withOpacity(0.8),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
      ),
    );
  }
}