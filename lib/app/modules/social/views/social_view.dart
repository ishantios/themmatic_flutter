// lib/app/modules/social/views/social_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../Model/saocial_model.dart';
import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/social_controller.dart';

class SocialView extends GetView<SocialController> {
  const SocialView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildTabBar(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    final homeController = Get.find<HomeController>();
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      toolbarHeight: 60.h,
      automaticallyImplyLeading: false,
      titleSpacing: 16.w,
      title: Row(
        children: [
          Icon(Icons.location_on, color: const Color(0XFFABAAB3), size: 28.sp),
          SizedBox(width: 6.w),
          Obx(() => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                homeController.cityName.value,
                style: PopMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              GestureDetector(
                onTap: () => debugPrint('Change Location'),
                child: Row(
                  children: [
                    Text('Change ',
                        style: PopMdm.copyWith(
                            fontSize: 12.sp, color: Colors.grey)),
                    Icon(Icons.keyboard_arrow_down,
                        size: 16.sp, color: Colors.grey),
                  ],
                ),
              ),
            ],
          )),
        ],
      ),
      actions: [
        Icon(Icons.favorite_border,
            color: const Color(0xFF303C42), size: 24.sp),
        SizedBox(width: 10.w),
        Icon(Icons.notifications_none,
            color: const Color(0xFF303C42), size: 24.sp),
        SizedBox(width: 10.w),
        Padding(
          padding: EdgeInsets.only(right: 14.w, left: 4.w),
          child: GestureDetector(
            onTap: () => Get.toNamed(Routes.profile),
            child: Obx(() {
              final profile = Get.find<ProfileController>();
              final url = profile.photoUrl.value;
              final localFile = profile.profilePhoto.value;
              return CircleAvatar(
                radius: 18.r,
                backgroundImage: url.isNotEmpty
                    ? NetworkImage(url) as ImageProvider
                    : localFile != null
                    ? FileImage(localFile) as ImageProvider
                    : const AssetImage('assets/image/profile_login.jpg'),
              );
            }),
          ),
        ),
      ],
    );
  }

  // ── Search ────────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: TextField(
        controller: controller.searchController,
        decoration: InputDecoration(
          hintText: 'Search venues...',
          hintStyle: TextStyle(fontSize: 14.sp, color: Colors.grey),
          prefixIcon: Icon(Icons.search, size: 20.sp, color: Colors.grey),
          filled: true,
          fillColor: const Color(0xFFEEEDEF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide.none,
          ),
          contentPadding:
          EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        ),
      ),
    );
  }

  // ── Tabs ──────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Obx(() => Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          _TabChip(
            label: 'All Venues',
            isSelected: controller.currentTab.value == 0,
            onTap: () => controller.switchTab(0),
          ),
          SizedBox(width: 8.w),
          _TabChip(
            label: 'Nearby',
            isSelected: controller.currentTab.value == 1,
            onTap: () => controller.switchTab(1),
          ),
        ],
      ),
    ));
  }

  // ── Body ──────────────────────────────────────────────────────────
  Widget _buildBody() {
    return Obx(() {
      final isLoading = controller.currentTab.value == 0
          ? controller.isLoading.value
          : controller.isNearbyLoading.value;

      if (isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      final list = controller.filteredSocials;

      if (list.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.storefront_outlined, size: 48.sp, color: Colors.grey),
              SizedBox(height: 12.h),
              Text(
                controller.currentTab.value == 1
                    ? 'No venues nearby'
                    : 'No venues found',
                style:
                TextStyle(color: Colors.grey, fontSize: 14.sp),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          if (controller.currentTab.value == 0) {
            await controller.fetchAllSocials();
          } else {
            await controller.fetchNearbySocials();
          }
        },
        child: ListView.separated(
          padding:
          EdgeInsets.only(left: 16.w, right: 16.w, top: 12.h, bottom: 100.h),
          itemCount: list.length,
          separatorBuilder: (_, __) => SizedBox(height: 12.h),
          itemBuilder: (context, index) =>
              _SocialCard(social: list[index], controller: controller),
        ),
      );
    });
  }
}

// ── Tab Chip ──────────────────────────────────────────────────────────
class _TabChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : const Color(0xFFEEEDEF),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ── Social Card ───────────────────────────────────────────────────────
class _SocialCard extends StatelessWidget {
  final SocialModel social;
  final SocialController controller;

  const _SocialCard({required this.social, required this.controller});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        controller.fetchSocialById(social.id);
        controller.fetchActiveUsers(social.id);
        Get.toNamed(Routes.social, arguments: social);
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFEEEDEF),
          borderRadius: BorderRadius.circular(20.r),
        ),
        padding: EdgeInsets.all(14.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Venue icon placeholder
                Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(Icons.storefront, size: 28.sp, color: Colors.black54),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        social.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        social.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12.sp, color: Colors.black54),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(Icons.access_time,
                              size: 12.sp, color: Colors.black45),
                          SizedBox(width: 4.w),
                          Text(
                            social.timings,
                            style: TextStyle(
                                fontSize: 11.sp, color: Colors.black45),
                          ),
                          if (social.distanceKm != null) ...[
                            SizedBox(width: 8.w),
                            Icon(Icons.near_me,
                                size: 12.sp, color: Colors.black45),
                            SizedBox(width: 2.w),
                            Text(
                              social.formattedDistance,
                              style: TextStyle(
                                  fontSize: 11.sp, color: Colors.black45),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (social.vibe.isNotEmpty) ...[
              SizedBox(height: 10.h),
              Wrap(
                spacing: 6.w,
                children: social.vibe
                    .map((v) => _VibeChip(label: v))
                    .toList(),
              ),
            ],

            SizedBox(height: 10.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Amenities summary
                Expanded(
                  child: Text(
                    social.amenities.isEmpty
                        ? 'No amenities listed'
                        : social.amenities.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.sp, color: Colors.black45),
                  ),
                ),
                SizedBox(width: 8.w),
                // Check-In / Check-Out button
                Obx(() {
                  final isCheckedIn = controller.isCheckedInTo(social.id);
                  final isLoading = controller.isCheckingIn.value;
                  return GestureDetector(
                    onTap: isLoading
                        ? null
                        : () => controller.handleCheckIn(social.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(
                          horizontal: 14.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: isCheckedIn ? Colors.green : Colors.black,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: isLoading
                          ? SizedBox(
                        width: 14.w,
                        height: 14.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        isCheckedIn ? 'Check-Out' : 'Check-In',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VibeChip extends StatelessWidget {
  final String label;
  const _VibeChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w500),
      ),
    );
  }
}