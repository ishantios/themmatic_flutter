import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constant/styles.dart';
import '../modules/home/controllers/home_controller.dart';

class CustomBottomNav extends StatelessWidget {
  CustomBottomNav({super.key});

  final controller = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90.h,
      color: Colors.transparent,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: 65.h,
            padding: EdgeInsets.only(bottom: 4.h),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFF2F2F7), width: 1.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                // Social
                _navItem(
                  asset: "assets/image/social_1.png",
                  label: "Social Spot",
                  index: 0,
                  imgSize: 22,
                ),

                // Chat
                _navItem(
                  asset: "assets/image/Message_1.png", // ✅ FIXED NAME
                  label: "Chat",
                  index: 1,
                  imgSize: 22,
                ),

                SizedBox(width: 70.w),

                // Vibes
                _navItem(
                  asset: "assets/image/vibes 1.png", // ✅ FIXED NAME
                  label: "Vibes",
                  index: 3,
                  imgSize: 20,
                ),

                // Map
                _navItem(
                  icon: Icons.map_outlined,
                  label: "Map view",
                  index: 4,
                ),
              ],
            ),
          ),

          // 🔥 Center Home Button
          Positioned(
            top: 5.h,
            child: GestureDetector(
              onTap: () => controller.changeIndex(2),
              child: Obx(() {
                final isHomeSelected =
                    controller.currentIndex.value == 2;

                return Container(
                  padding: EdgeInsets.all(5.r),
                  decoration: BoxDecoration(
                    color: isHomeSelected
                        ? const Color(0xFFDDE6E8)
                        : const Color(0xFFF2F2F7),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    height: 57.43.h,
                    width: 57.43.w,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2E4A52),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: SizedBox(
                        height: 30.h,
                        width: 30.w,
                        child: Image.asset(
                          "assets/image/home_1.png",
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 UPDATED NAV ITEM (ICON + IMAGE SUPPORT)
  Widget _navItem({
    IconData? icon,
    String? asset,
    required String label,
    required int index,
    double? imgSize,
  }) {
    return Obx(() {
      final isSelected = controller.currentIndex.value == index;

      return GestureDetector(
        onTap: () => controller.changeIndex(index),
        child: SizedBox(
          width: 75.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // IMAGE OR ICON
              if (asset != null)
                SizedBox(
                  height: (imgSize ?? 26).h,
                  width: (imgSize ?? 22).w,
                  child: Image.asset(
                    asset,
                    fit: BoxFit.contain,
                    color: isSelected
                        ? const Color(0xFF2E4A52)
                        : Colors.black54,
                  ),
                )
              else
                Icon(
                  icon,
                  size: 24.sp,
                  color: isSelected
                      ? const Color(0xFF2E4A52)
                      : Colors.black54,
                ),

              SizedBox(height: 6.h),

              Text(
                label,
                textAlign: TextAlign.center,
                style: PopMdm.copyWith(
                  fontSize: 10.sp,
                  fontWeight:
                  isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFF2E4A52)
                      : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
