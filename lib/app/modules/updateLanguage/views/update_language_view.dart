import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tap/core/constant/appcolors.dart';

import '../../../../core/constant/styles.dart';
import '../controllers/update_language_controller.dart';

class UpdateLanguageView extends GetView<UpdateLanguageController> {
  const UpdateLanguageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Icon(Icons.arrow_back_ios),
        ),
        backgroundColor: Color(0xFFFFFFFF),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 5.h),
              Text("Language You Know?",
                  style: PopSemiBol.copyWith(fontSize: 24.sp, fontWeight: FontWeight.w600, height: 1.3)),
              SizedBox(height: 12.h),
              Text("You can change this later. It'll show on your profile.",
                  style: popLWC.copyWith(fontSize: 14.sp, height: 1.4, color: Colors.grey.shade600)),
              SizedBox(height: 24.h),
              TextField(
                style: PopSemiBol.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade200,
                  hintText: "Select Language",
                  hintStyle: popLWC.copyWith(color: Colors.black54, fontSize: 14.sp),
                  prefixIcon: Icon(Icons.search, color: Colors.black54, size: 20.sp),
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: const BorderSide(color: Colors.black, width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: const BorderSide(color: Colors.black, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide(color: AppColors.colorGLColor, width: 1.5),
                  ),
                ),
                onChanged: (val) => controller.searchText.value = val,
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: Obx(() {
                  final filtered = controller.filteredLanguages;
                  return ListView.builder(
                    itemCount: filtered.length,
                    padding: EdgeInsets.only(bottom: 20.h),
                    itemBuilder: (context, index) {
                      final lang = filtered[index];
                      final originalIndex = controller.languages.indexOf(lang);
                      return Obx(() {
                        final selected = controller.selectedLanguages.contains(originalIndex);
                        return GestureDetector(
                          onTap: () => controller.toggleLanguage(originalIndex),
                          child: Container(
                            margin: EdgeInsets.only(bottom: 12.h),
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            height: 40.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(lang["name"]!, style: TextRegular),
                                ),
                                Image.asset(lang["flag"]!, height: 28.h, width: 28.w),
                                SizedBox(width: 12.w),
                                Container(
                                  height: 28.h,
                                  width: 22.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.grey),
                                    color: selected ? Color(0xff2DBE7F) : Colors.transparent,
                                  ),
                                  child: selected
                                      ? Icon(Icons.check, size: 15.sp, color: Colors.white)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      });
                    },
                  );
                }),
              ),
              GestureDetector(
                onTap: () => controller.updateLanguage(),
                child: Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: Color(0xffD87B5A),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Center(
                    child: Text(
                      "Update",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}