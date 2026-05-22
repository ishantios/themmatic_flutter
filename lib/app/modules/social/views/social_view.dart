import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tap/app/modules/social/views/premium_dialog.dart';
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
          Icon(Icons.location_on, color: Color(0XFFABAAB3), size: 28.sp),
          SizedBox(width: 6.w),
          Flexible(
            child: Obx(() {
              return Column(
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
          ),
        ],
      ),
      actions: [
        Obx(() {
          final socialController = Get.find<SocialController>();

          // ✅ If user checked-in anywhere
          final bool hasCheckedIn =
              socialController.activeCheckInSocialId.value.isNotEmpty;

          // ❌ Hide icon if not checked-in
          if (!hasCheckedIn) {
            return const SizedBox();
          }

          // ✅ Show icon if checked-in
          return GestureDetector(
            onTap: () async {
              final socialId =
                  socialController.activeCheckInSocialId.value;

              if (socialId.isNotEmpty) {
                await socialController.doCheckOut(socialId);
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/image/check-out.png",
                  width: 23.w,
                  height: 23.h,
                ),
              ],
            ),
          );
        }),
        SizedBox(width: 6.w),
        GestureDetector(
          onTap: () {},
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 0.w),
            child: Icon(
              Icons.favorite_border,
              color: const Color(0xFF303C42),
              size: 25.sp,
            ),
          ),
        ),

        GestureDetector(
          onTap: () {},
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Icon(
              Icons.notifications_none,
              color: const Color(0xFF303C42),
              size: 25.sp,
            ),
          ),
        ),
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
                style: TextStyle(color: Colors.grey, fontSize: 14.sp),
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
          padding: EdgeInsets.only(
              left: 16.w, right: 16.w, top: 12.h, bottom: 100.h),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── LEFT: Info Column ──────────────────────────────────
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
                  SizedBox(height: 4.h),
                  Text(
                    social.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                    TextStyle(fontSize: 12.sp, color: Colors.black54),
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(Icons.access_time,
                          size: 12.sp, color: Colors.black45),
                      SizedBox(width: 4.w),
                      Text(
                        social.timings,
                        style: TextStyle(
                            fontSize: 10.sp, color: Colors.black45),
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
                  SizedBox(height: 8.h),
                  if (social.vibe.isNotEmpty)
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 4.h,
                      children: social.vibe
                          .map((v) => _VibeChip(label: v))
                          .toList(),
                    ),
                  SizedBox(height: 8.h),
                  Text(
                    social.amenities.isEmpty
                        ? 'No amenities listed'
                        : social.amenities.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                    TextStyle(fontSize: 11.sp, color: Colors.black45),
                  ),
                ],
              ),
            ),

            SizedBox(width: 12.w),

            // ── RIGHT: Image + Check-In Button ────────────────────
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Cover Image
                Obx(() {
                  final url = controller.socialCoverUrls[social.id] ?? '';
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(14.r),
                    child: url.isNotEmpty
                        ? Image.network(
                      url,
                      width: 80.w,
                      height: 80.w,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _iconFallback(),
                    )
                        : _iconFallback(),
                  );
                }),

                SizedBox(height: 10.h),

                // ✅ FIX: Per-venue check-in button — only THIS card's
                // button shows a loader, others stay interactive
                // Obx(() {
                //   final isCheckedIn =
                //   controller.isCheckedInTo(social.id);
                //
                //   // ✅ Only show loader for THIS venue, not all venues
                //   final isThisLoading =
                //   controller.isVenueLoading(social.id);
                //
                //   return GestureDetector(
                //     onTap: isThisLoading
                //         ? null
                //         : () async {
                //       final result = await controller
                //           .handleCheckIn(social.id);
                //       if (result && context.mounted) {
                //         showDialog(
                //           context: context,
                //           barrierDismissible: false,
                //           builder: (context) =>
                //           const PremiumDialog(),
                //         );
                //       }
                //     },
                //     child: AnimatedContainer(
                //       duration: const Duration(milliseconds: 200),
                //       width: 80.w,
                //       padding: EdgeInsets.symmetric(vertical: 7.h),
                //       decoration: BoxDecoration(
                //         color: isCheckedIn ? Colors.green : Colors.black,
                //         borderRadius: BorderRadius.circular(10.r),
                //       ),
                //       child: isThisLoading
                //           ? Center(
                //         child: SizedBox(
                //           width: 14.w,
                //           height: 14.w,
                //           child: const CircularProgressIndicator(
                //             strokeWidth: 2,
                //             color: Colors.white,
                //           ),
                //         ),
                //       )
                //           : Text(
                //         isCheckedIn ? 'Check-Out' : 'Check-In',
                //         textAlign: TextAlign.center,
                //         style: TextStyle(
                //           color: Colors.white,
                //           fontSize: 11.sp,
                //           fontWeight: FontWeight.bold,
                //         ),
                //       ),
                //     ),
                //   );
                // }),
                GestureDetector(
                  onTap: () {
                    controller.fetchSocialById(social.id);
                    controller.fetchActiveUsers(social.id);
                    Get.toNamed(Routes.social, arguments: social);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 80.w,
                    padding: EdgeInsets.symmetric(vertical: 7.h),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      'View',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconFallback() {
    return Container(
      width: 80.w,
      height: 80.w,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Icon(Icons.storefront, size: 32.sp, color: Colors.black54),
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