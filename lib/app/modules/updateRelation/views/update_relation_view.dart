import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/update_relation_controller.dart';

class UpdateRelationView extends GetView<UpdateRelationController> {
  const UpdateRelationView({super.key});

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
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10.h),
              Icon(Icons.favorite, size: 38.sp, color: const Color(0xFF3D6B6E)),
              SizedBox(height: 18.h),
              Text("Update Your Relationship Status",
                  style: PopSemiBol.copyWith(fontSize: 26.sp, fontWeight: FontWeight.bold, height: 1.25, color: Colors.black)),
              SizedBox(height: 30.h),
              Text("You can change this later. It'll show on your profile.",
                  style: popLWC.copyWith(fontSize: 15.sp, color: Colors.black54, height: 1.5)),
              SizedBox(height: 35.h),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 14.h,
                  crossAxisSpacing: 14.w,
                  childAspectRatio: 1.0,
                ),
                itemCount: controller.relationshipList.length,
                itemBuilder: (context, index) {
                  final item = controller.relationshipList[index];
                  return GestureDetector(
                    onTap: () => controller.selectRelation(item['title']),
                    child: Obx(() {
                      final isSelected = controller.selectedRelation.value == item['title'];
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : const Color(0xFFF0F0F0),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                              color: isSelected ? const Color(0xFF3D6B6E) : Colors.transparent, width: 2),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              item['image']!,
                              width: 28.w,
                              height: 28.h,
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              item['title']!,
                              style: PopSemiBol.copyWith(
                                fontSize: 12.sp,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                color: Colors.black,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }),
                  );
                },
              ),
              SizedBox(height: 40.h),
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
              onPressed: () => controller.updateRelation(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE07A5F),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                elevation: 0,
              ),
              child: Text("Update",
                  style: PopSemiBol.copyWith(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }
}