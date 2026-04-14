import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/social_controller.dart';
import '../../../../Model/event_model.dart';

class SocialView extends GetView<SocialController> {
  const SocialView({super.key});

  @override
  Widget build(BuildContext context) {
    final double availableHeight =
        1.sh - 60.h - MediaQuery.of(context).padding.top - 16.h;

    final double cardHeight =
    (availableHeight / 7).clamp(80.h, 140.h);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),

      // ✅ Reactive UI
        body: ListView.separated(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 12.h,
            bottom: 100.h, // 👈 IMPORTANT FIX
          ),
          itemCount: controller.events.length,
          separatorBuilder: (_, __) => SizedBox(height: 12.h),
          itemBuilder: (context, index) {
            return _EventCheckInCard(
              event: controller.events[index],
              cardHeight: cardHeight,
            );
          },
        ),
    );
  }

  // ✅ AppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      toolbarHeight: 60.h,
      automaticallyImplyLeading: false,
      titleSpacing: 16.w,
      title: Row(
        children: [
          Icon(Icons.location_on,
              color: const Color(0xFFABAAB3), size: 28.sp),
          SizedBox(width: 6.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Indore India",
                style: PopMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  Text("Change",
                      style:
                      PopMdm.copyWith(fontSize: 12.sp, color: Colors.grey)),
                  Icon(Icons.keyboard_arrow_down,
                      size: 16.sp, color: Colors.grey),
                ],
              ),
            ],
          ),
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
    );
  }
}

class _EventCheckInCard extends StatelessWidget {
  final EventModel event;
  final double cardHeight;

  const _EventCheckInCard({
    required this.event,
    required this.cardHeight,
  });

  @override
  Widget build(BuildContext context) {
    final double imageSize = cardHeight * 0.7;

    return Container(
      constraints: BoxConstraints(minHeight: cardHeight),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEDEF),
        borderRadius: BorderRadius.circular(20.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Row(
        children: [
          // LEFT
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.date,
                    style: PopMe.copyWith(
                        fontSize: 10.sp, color: Colors.black54)),

                SizedBox(height: 3.h),

                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PopiBol.copyWith(
                    fontSize: 12.sp,
                    height: 1.2,
                  ),
                ),

                SizedBox(height: 2.h),

                Text(event.location,
                    style: PopM.copyWith(
                        fontSize: 10.sp, color: Colors.black54)),

                SizedBox(height: 5.h),

                Container(
                  padding:
                  EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    "Check-In",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 10.w),

          // RIGHT IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.asset(
              event.image,
              height: imageSize,
              width: imageSize,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}