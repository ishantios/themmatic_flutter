import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/map_controller.dart';

class MapView extends StatelessWidget {
  MapView({super.key});

  final MapController controller = Get.put(MapController());
  final GlobalKey buttonKey = GlobalKey();

  void _showFilterDropdown(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) {
        return Stack(
          children: [
            Positioned(
              left: 60.w,
              top: 121.h,
              child: Material(
                elevation: 3,
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  width: 150.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(width: 1.w, color: Colors.white),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: controller.filters
                        .asMap()
                        .entries
                        .map((entry) {
                      final index = entry.key;
                      final filter = entry.value;
                      final isLast =
                          index == controller.filters.length - 1;

                      return GestureDetector(
                        onTap: () {
                          // ── This triggers ever() in controller ──
                          controller.selectedFilter.value = filter;
                          Navigator.pop(context);
                        },
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(filter, style: PopReBla),
                              ),
                            ),
                            if (!isLast)
                              Divider(
                                height: 1.h,
                                color: Colors.grey.shade300,
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 60.h,
        titleSpacing: 16.w,
        title: Row(
          children: [
            Icon(Icons.location_on, color: Color(0XFFABAAB3), size: 28.sp),
            SizedBox(width: 6.w),
            Obx(() {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    homeController.cityName.value, // ✅ dynamic
                    style: PopMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      print("Change Location");
                    },
                    child: Row(
                      children: [
                        Text(
                          "Change ",
                          style: PopMdm.copyWith(
                            fontSize: 12.sp,
                            color: Colors.grey,
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 16.sp,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.favorite_border,
                color: const Color(0XFF303C42), size: 24.sp),
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.notifications_none,
                color: const Color(0XFF303C42), size: 24.sp),
          ),
          Padding(
            padding: EdgeInsets.only(right: 14.w, left: 4.w),
            child: GestureDetector(
              onTap: () => Get.toNamed(Routes.profile),
              child: Obx(() {
                final profile    = Get.find<ProfileController>();
                final url        = profile.photoUrl.value;
                final localFile  = profile.profilePhoto.value;
                return CircleAvatar(
                  radius: 18.r,
                  backgroundImage: url.isNotEmpty
                      ? NetworkImage(url)  as ImageProvider
                      : localFile != null
                      ? FileImage(localFile) as ImageProvider
                      : const AssetImage("assets/image/profile_login.jpg"),
                );
              }),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── MAP ─────────────────────────────────────────────────────────
          Obx(() {
            final pos = controller.currentPosition.value;

            if (pos.latitude == 0 && pos.longitude == 0) {
              return const Center(child: CircularProgressIndicator());
            }

            return GoogleMap(
              initialCameraPosition: CameraPosition(
                target: pos,
                zoom: 12,
              ),
              markers: controller.markers,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              onMapCreated: (mapCtrl) {
                controller.mapController = mapCtrl;
              },
            );
          }),

          // ── FILTER BUTTON ────────────────────────────────────────────────
          Positioned(
            top: 20.h,
            left: 28.w,
            child: Obx(
                  () => GestureDetector(
                onTap: () => _showFilterDropdown(context),
                child: Container(
                  key: buttonKey,
                  width: 90.w,
                  height: 40.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                        offset: Offset(0, 3.h),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        "assets/image/filter.png",
                        height: 24.sp,
                        width: 24.sp,
                      ),
                      SizedBox(width: 0.w),
                      Expanded(
                        child: Text(
                          controller.selectedFilter.value,
                          style: PopMd,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}