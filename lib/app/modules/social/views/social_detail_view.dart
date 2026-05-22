import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tap/app/modules/social/views/premium_dialog.dart';
import '../../../../Model/saocial_model.dart';
import '../../../../Model/social_photos_model.dart';
import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../controllers/social_controller.dart';

class SocialDetailView extends StatefulWidget {
  const SocialDetailView({super.key});

  @override
  State<SocialDetailView> createState() => _SocialDetailViewState();
}

class _SocialDetailViewState extends State<SocialDetailView> {
  final SocialController controller = Get.find<SocialController>();
  late final SocialModel social;

  @override
  void initState() {
    super.initState();
    social = Get.arguments as SocialModel;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchSocialPhotos(social.id);
      controller.fetchActiveUsers(social.id);
      controller.initMapMarker(social);
      controller.fetchSocialMeta(social.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 650.h,
            pinned: false,
            floating: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: ClipRRect(
                borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(20.r)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Obx(() {
                      final photos = controller.socialPhotos.value;
                      final isLoading = controller.isPhotosLoading.value;
                      if (isLoading) {
                        return Container(
                          color: const Color(0xFFEEEDEF),
                          child: const Center(
                              child: CircularProgressIndicator()),
                        );
                      }
                      final coverUrl = photos?.cover?.photoUrl;
                      if (coverUrl != null && coverUrl.isNotEmpty) {
                        return Image.network(coverUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _placeholderCover());
                      }
                      return _placeholderCover();
                    }),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.0),
                            Colors.transparent,
                            Colors.white,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 16.h + MediaQuery.of(context).padding.top,
                      left: 16.w,
                      child: GestureDetector(
                        onTap: () => Get.toNamed(Routes.BottomNavView),
                        child: Container(
                          height: 32.h,
                          width: 32.w,
                          child: Icon(Icons.arrow_back_ios_new,
                              color: Colors.white, size: 20.sp),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 16.h + MediaQuery.of(context).padding.top,
                      right: 16.w,
                      child: Container(
                        height: 32.h,
                        width: 32.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                          Border.all(width: 1, color: Colors.white),
                        ),
                        child: Icon(Icons.favorite,
                            color: Colors.white, size: 20.sp),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _chipButton("Live stats", true, () {}),
                    SizedBox(width: 5.w),
                    _chipButton("Write Review", false, () {
                      Get.to(
                            () => SocialReviewScreen(social: social),
                        transition: Transition.rightToLeft,
                      );
                    }),
                    SizedBox(width: 5.w),
                    _chipButton("Browse Gallery", false, () {
                      Get.to(
                            () => SocialGalleryScreen(
                          social: social,
                          controller: controller,
                        ),
                        transition: Transition.rightToLeft,
                      );
                    }),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        social.distanceKm != null
                            ? "${social.timings} • ${social.formattedDistance}"
                            : social.timings,
                        style: PopMedium?.copyWith(fontSize: 12.sp),
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(social.name,
                                style:
                                PopMedium?.copyWith(fontSize: 14.sp)),
                          ),
                          Obx(() {
                            final meta = controller.socialMeta.value;
                            final ratings = meta?['ratings']
                            as Map<String, dynamic>? ??
                                {};
                            final double avg =
                            (ratings['average_rating'] ?? 0)
                                .toDouble();
                            final String displayRating =
                            avg > 0 ? avg.toStringAsFixed(1) : '';
                            return Row(
                              children: [
                                Container(
                                  height: 20.h,
                                  width: 20.w,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2F5D62),
                                    borderRadius:
                                    BorderRadius.circular(6.r),
                                  ),
                                  child: Icon(Icons.star,
                                      size: 14.sp, color: Colors.white),
                                ),
                                SizedBox(width: 5.w),
                                Padding(
                                  padding: EdgeInsets.only(right: 10.w),
                                  child: Text(displayRating,
                                      style: PopMedium?.copyWith(
                                          fontSize: 12.sp)),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Text(social.description,
                          style: Regpop?.copyWith(fontSize: 14.sp)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 13.w),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildCheckInButton(),
                SizedBox(height: 20.h),
                _buildLiveCrowd(),
                SizedBox(height: 20.h),
                if (social.vibe.isNotEmpty) ...[
                  Text('Vibe Indicator',
                      style: PopMedium?.copyWith(fontSize: 16.sp)),
                  SizedBox(height: 10.h),
                  _buildVibeRow(),
                  SizedBox(height: 20.h),
                ],
                if (social.amenities.isNotEmpty) ...[
                  _buildAmenities(),
                  SizedBox(height: 20.h),
                ],
                _buildMapSection(),
                SizedBox(height: 30.h),
              ]),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  // ── Check-In Button ────────────────────────────────────────────────

  Widget _buildCheckInButton() {
    return Obx(() {
      final isCheckedIn = controller.isCheckedInTo(social.id);
      final isLoading = controller.isCheckingIn.value;

      // Already checked in — green non-tappable button
      if (isCheckedIn) {
        return GestureDetector(
          onTap: () => Get.toNamed(Routes.discover),
          child: Container(
            width: double.infinity,
            height: 48.h,
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(10.r),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Checked In ✓",
                  style: PopMediu?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        );
      }

      // Not checked in — orange tappable button
      return SizedBox(
        width: double.infinity,
        height: 48.h,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE07A5F),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r)),
            elevation: 0,
          ),
          onPressed: isLoading
              ? null
              : () async {
            final result = await controller.handleCheckIn(social.id);
            if (result && context.mounted) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const PremiumDialog(),
              );
            }
          },
          child: isLoading
              ? SizedBox(
              height: 20.h,
              width: 20.h,
              child: const CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2))
              : Text("Check In",
              style: PopMediu?.copyWith(color: Colors.white)),
        ),
      );
    });
  }

  // ── Live Crowd Insights ────────────────────────────────────────────

  Widget _buildLiveCrowd() {
    return Obx(() {
      final isLoading = controller.isMetaLoading.value;

      if (isLoading) {
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF5FF),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFE8D5F5), width: 1),
          ),
          child: SizedBox(
            height: 120.h,
            child: const Center(child: CircularProgressIndicator()),
          ),
        );
      }

      final meta = controller.socialMeta.value;
      final liveActivity =
          meta?['live_activity'] as Map<String, dynamic>? ?? {};
      final demographics =
          meta?['demographics'] as Map<String, dynamic>? ?? {};
      final peakTimes =
          meta?['peak_times'] as Map<String, dynamic>? ?? {};

      final int totalActive = liveActivity['active_users'] as int? ??
          controller.activeUsers.length;

      final genderDist =
          demographics['gender_distribution'] as Map<String, dynamic>? ??
              {};
      final int male = (genderDist['male'] as num?)?.toInt() ?? 0;
      final int female = (genderDist['female'] as num?)?.toInt() ?? 0;
      final int other = (genderDist['other'] as num?)?.toInt() ?? 0;

      final ageGroupsMap =
          demographics['age_groups'] as Map<String, dynamic>? ?? {};
      final int age1824 = (ageGroupsMap['18-24'] as num?)?.toInt() ?? 0;
      final int age2534 = (ageGroupsMap['25-34'] as num?)?.toInt() ?? 0;
      final int age3544 = (ageGroupsMap['35-44'] as num?)?.toInt() ?? 0;
      final int age45p = (ageGroupsMap['45+'] as num?)?.toInt() ?? 0;
      final int totalInGroups = age1824 + age2534 + age3544 + age45p;

      int pct(int count) =>
          totalInGroups > 0 ? ((count / totalInGroups) * 100).round() : 0;

      final String busiestDay =
          peakTimes['busiest_day'] as String? ?? '';
      final String busiestHour =
          peakTimes['busiest_hour'] as String? ?? '';

      final ageGroups = [
        {
          'label': '18-24',
          'pct': pct(age1824),
          'count': age1824,
          'color': const Color(0xFFE8A598)
        },
        {
          'label': '25-34',
          'pct': pct(age2534),
          'count': age2534,
          'color': const Color(0xFFD4816E)
        },
        {
          'label': '35-44',
          'pct': pct(age3544),
          'count': age3544,
          'color': const Color(0xFFF2C4B8)
        },
        {
          'label': '45+',
          'pct': pct(age45p),
          'count': age45p,
          'color': const Color(0xFFB0BEC5)
        },
      ];

      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF5FF),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFE8D5F5), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Live Crowd Insights",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    letterSpacing: -0.5.sp,
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.people, size: 16.sp, color: Colors.black),
                    SizedBox(width: 4.w),
                    Text("Active ", style: TextStyle(fontSize: 13.sp)),
                    Text(
                      "$totalActive",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2E9D6F),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7A9B63),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 3.sp, color: Colors.white),
                      SizedBox(width: 4.w),
                      Text(
                        "LIVE",
                        style: TextStyle(
                            fontSize: 8.sp, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  busiestDay.isNotEmpty
                      ? 'Busiest: $busiestDay'
                      '${busiestHour.isNotEmpty ? " at $busiestHour" : ""}'
                      : 'Updated live',
                  style: TextStyle(
                      fontSize: 8.sp, color: Colors.grey.shade500),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      Text("Gender Distribution",
                          style: TextStyle(fontSize: 13.sp)),
                      SizedBox(height: 12.h),
                      (male == 0 && female == 0 && other == 0)
                          ? _emptyChart()
                          : SizedBox(
                        height: 110.h,
                        child: CustomPaint(
                          painter: _DonutChartPainter(
                              male: male,
                              female: female,
                              other: other),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _genderLegend(
                              'Male', const Color(0xFF7B9EA6), male),
                          SizedBox(width: 8.w),
                          _genderLegend(
                              'Female', const Color(0xFFE8A598), female),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _genderLegend(
                              'Other', const Color(0xFFB0BEC5), other),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Age Groups',
                          style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600)),
                      SizedBox(height: 10.h),
                      totalInGroups == 0
                          ? Text('No data yet',
                          style: TextStyle(
                              fontSize: 11.sp, color: Colors.black38))
                          : Column(
                        children: ageGroups
                            .map((g) => Padding(
                          padding:
                          EdgeInsets.only(bottom: 8.h),
                          child: _ageGroupRow(
                            label: g['label'] as String,
                            pct: g['pct'] as int,
                            count: g['count'] as int,
                            color: g['color'] as Color,
                          ),
                        ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ── Map Section ────────────────────────────────────────────────────

  Widget _buildMapSection() {
    if (social.latitude == 0 && social.longitude == 0) {
      return const SizedBox.shrink();
    }
    final initialPos = LatLng(social.latitude, social.longitude);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 20.r,
            offset: Offset(0.w, 4.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 160.h,
              child: Obx(
                    () => GoogleMap(
                  onMapCreated: controller.onMapCreated,
                  initialCameraPosition:
                  CameraPosition(target: initialPos, zoom: 15),
                  markers: controller.mapMarkers.toSet(),
                  zoomControlsEnabled: false,
                  scrollGesturesEnabled: false,
                  zoomGesturesEnabled: false,
                  rotateGesturesEnabled: false,
                  tiltGesturesEnabled: false,
                  myLocationButtonEnabled: false,
                  compassEnabled: false,
                  liteModeEnabled: true,
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: const Color(0xFFE07A5F),
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Text(social.name,
                  textAlign: TextAlign.center,
                  style: PopMedium?.copyWith(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────

  Widget _placeholderCover() => Container(
    color: const Color(0xFFEEEDEF),
    child: Center(
        child: Icon(Icons.broken_image,
            size: 64.sp, color: Colors.black26)),
  );

  Widget _buildVibeRow() => Wrap(
    spacing: 8.w,
    runSpacing: 6.h,
    children: social.vibe
        .map((v) => _SocialChip(label: v, icon: Icons.mood))
        .toList(),
  );

  Widget _buildAmenities() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Amenities', style: PopMedium?.copyWith(fontSize: 16.sp)),
      SizedBox(height: 10.h),
      Wrap(
        spacing: 8.w,
        runSpacing: 6.h,
        children: social.amenities
            .map((a) => _SocialChip(label: a, icon: _amenityIcon(a)))
            .toList(),
      ),
    ],
  );

  Widget _emptyChart() => SizedBox(
    height: 110.h,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline,
              size: 32.sp, color: Colors.black26),
          SizedBox(height: 4.h),
          Text('No data yet',
              style: TextStyle(
                  fontSize: 11.sp, color: Colors.black38)),
        ],
      ),
    ),
  );

  Widget _genderLegend(String label, Color color, int count) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
          width: 8.w,
          height: 8.h,
          decoration:
          BoxDecoration(color: color, shape: BoxShape.circle)),
      SizedBox(width: 3.w),
      Text('$label $count',
          style:
          TextStyle(fontSize: 10.sp, color: Colors.black54)),
    ],
  );

  Widget _ageGroupRow({
    required String label,
    required int pct,
    required int count,
    required Color color,
  }) =>
      Row(
        children: [
          SizedBox(
            width: 36.w,
            child: Text(label,
                style:
                TextStyle(fontSize: 11.sp, color: Colors.black54)),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: LinearProgressIndicator(
                value: pct / 100,
                minHeight: 18.h,
                backgroundColor: color.withOpacity(0.25),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          SizedBox(width: 6.w),
          SizedBox(
            width: 22.w,
            child: Text('$count',
                style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87)),
          ),
        ],
      );

  Widget _chipButton(String text, bool selected, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
          EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: selected ? Colors.black : Colors.transparent,
            borderRadius: BorderRadius.circular(25.r),
            border: Border.all(color: Colors.black, width: 1.w),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.sp,
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

  IconData _amenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'wifi':
        return Icons.wifi;
      case 'parking':
        return Icons.local_parking;
      case 'ac':
        return Icons.ac_unit;
      case 'music':
      case 'live music':
        return Icons.music_note;
      default:
        return Icons.star_outline;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WRITE REVIEW SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class SocialReviewScreen extends StatefulWidget {
  final SocialModel social;
  const SocialReviewScreen({super.key, required this.social});

  @override
  State<SocialReviewScreen> createState() => _SocialReviewScreenState();
}

class _SocialReviewScreenState extends State<SocialReviewScreen> {
  int _selectedRating = 0;
  final TextEditingController _reviewController = TextEditingController();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 56.w,
        titleSpacing: -15,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: const Icon(Icons.arrow_back_ios, color: Colors.black),
          ),
        ),
        title: Text(
          "Review",
          style: PopSemiBol.copyWith(fontSize: 20.sp, color: Colors.black),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 40.h),
            Row(
              children: List.generate(5, (i) {
                final filled = i < _selectedRating;
                return GestureDetector(
                  onTap: () => setState(() => _selectedRating = i + 1),
                  child: Padding(
                    padding: EdgeInsets.only(right: 7.w),
                    child: Icon(
                      filled
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 38.sp,
                      color:
                      filled ? const Color(0xFFFFC107) : Colors.grey,
                    ),
                  ),
                );
              }),
            ),
            SizedBox(height: 20.h),
            TextField(
              controller: _reviewController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Write your reviews',
                hintStyle: Regpop,
                contentPadding: EdgeInsets.all(14.r),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide:
                  const BorderSide(color: Color(0xFF525252)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(
                      color: Color(0xFF525252), width: 1),
                ),
              ),
            ),
            SizedBox(height: 25.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE07A5F),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r)),
                  elevation: 0,
                ),
                onPressed: () {
                  if (_selectedRating == 0) {
                    Get.snackbar(
                        'Rating required', 'Please select a star rating',
                        snackPosition: SnackPosition.TOP,
                        backgroundColor: Colors.black87,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 2));
                    return;
                  }
                  if (_reviewController.text.trim().isEmpty) {
                    Get.snackbar(
                        'Review required', 'Please write your review',
                        snackPosition: SnackPosition.TOP,
                        backgroundColor: Colors.black87,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 2));
                    return;
                  }
                  Get.snackbar('Review Submitted! ⭐',
                      'Thank you for your feedback',
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: const Color(0xFFE07A5F),
                      colorText: Colors.white,
                      duration: const Duration(seconds: 2));
                  _reviewController.clear();
                  setState(() => _selectedRating = 0);
                  Get.back();
                },
                child: Text('Review',
                    style: PopMediu?.copyWith(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BROWSE GALLERY SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class SocialGalleryScreen extends StatelessWidget {
  final SocialModel social;
  final SocialController controller;
  const SocialGalleryScreen(
      {super.key, required this.social, required this.controller});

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
        title: Text(
          "Gallery",
          style: PopSemiBol.copyWith(fontSize: 20.sp, color: Colors.black),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          final photos = controller.socialPhotos.value;
          final isLoading = controller.isPhotosLoading.value;

          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final gallery = photos?.gallery ?? [];

          if (gallery.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_outlined,
                      size: 80.sp, color: Colors.grey[400]),
                  SizedBox(height: 16.h),
                  Text("Pictures are not available",
                      style: Regpop?.copyWith(
                          color: Colors.grey[600], fontSize: 16.sp)),
                ],
              ),
            );
          }

          final col1 = <SocialPhoto>[];
          final col2 = <SocialPhoto>[];
          final col3 = <SocialPhoto>[];
          for (int i = 0; i < gallery.length; i++) {
            if (i % 3 == 0) col1.add(gallery[i]);
            else if (i % 3 == 1) col2.add(gallery[i]);
            else col3.add(gallery[i]);
          }

          Widget buildCol(List<SocialPhoto> items) => Expanded(
            child: Column(
              children: items.map((photo) {
                final index = gallery.indexOf(photo);
                return Padding(
                  padding: EdgeInsets.only(bottom: 2.h),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      PageRouteBuilder(
                        opaque: false,
                        barrierColor: Colors.black,
                        pageBuilder: (_, __, ___) => _PhotoViewer(
                            photos: gallery, initialIndex: index),
                        transitionsBuilder:
                            (_, animation, __, child) =>
                            FadeTransition(
                                opacity: animation, child: child),
                        transitionDuration:
                        const Duration(milliseconds: 250),
                      ),
                    ),
                    child: SizedBox(
                      height: 200.h,
                      width: double.infinity,
                      child: Image.network(
                        photo.photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFEEEDEF),
                          child: Icon(Icons.broken_image,
                              color: Colors.black26, size: 28.sp),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );

          return Padding(
            padding: EdgeInsets.all(2.r),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildCol(col1),
                SizedBox(width: 2.w),
                buildCol(col2),
                SizedBox(width: 2.w),
                buildCol(col3),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FULL-SCREEN PHOTO VIEWER
// ─────────────────────────────────────────────────────────────────────────────

class _PhotoViewer extends StatefulWidget {
  final List<SocialPhoto> photos;
  final int initialIndex;
  const _PhotoViewer({required this.photos, required this.initialIndex});

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final PageController _pageController;
  late int _currentIndex;
  final TransformationController _transformationController =
  TransformationController();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (context, index) {
              return GestureDetector(
                onDoubleTap: () {
                  final isIdentity = _transformationController.value ==
                      Matrix4.identity();
                  if (isIdentity) {
                    final size = MediaQuery.of(context).size;
                    _transformationController.value = Matrix4.identity()
                      ..translate(-size.width * 0.75, -size.height * 0.75)
                      ..scale(2.5);
                  } else {
                    _transformationController.value = Matrix4.identity();
                  }
                },
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: 1.0,
                  maxScale: 5.0,
                  child: Center(
                    child: Image.network(
                      widget.photos[index].photoUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image,
                          color: Colors.white38,
                          size: 64),
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close,
                    color: Colors.white, size: 20),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 18,
            right: 16,
            child: Text(
              '${_currentIndex + 1} / ${widget.photos.length}',
              style:
              const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _SocialChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _SocialChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEDEF),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: Colors.black54),
          SizedBox(width: 4.w),
          Text(label,
              style:
              TextStyle(fontSize: 12.sp, color: Colors.black87)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DONUT CHART PAINTER
// ─────────────────────────────────────────────────────────────────────────────

class _DonutChartPainter extends CustomPainter {
  final int male;
  final int female;
  final int other;

  _DonutChartPainter(
      {required this.male, required this.female, required this.other});

  @override
  void paint(Canvas canvas, Size size) {
    final total = (male + female + other).toDouble();
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius =
    size.width < size.height ? size.width / 2 : size.height / 2;
    final strokeWidth = radius * 0.38;
    final rect =
    Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final segments = [
      {'value': male / total, 'color': const Color(0xFF7B9EA6)},
      {'value': female / total, 'color': const Color(0xFFE8A598)},
      {'value': other / total, 'color': const Color(0xFFB0BEC5)},
    ];

    double startAngle = -math.pi / 2;
    const gap = 0.04;

    for (final seg in segments) {
      final value = seg['value'] as double;
      if (value <= 0) continue;
      final sweepAngle = value * 2 * math.pi - gap;
      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = seg['color'] as Color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
      startAngle += sweepAngle + gap;
    }

    double labelStart = -math.pi / 2;
    final labelSegs = [
      {'value': male / total, 'label': '$male'},
      {'value': female / total, 'label': '$female'},
      {'value': other / total, 'label': '$other'},
    ];

    for (final d in labelSegs) {
      final value = d['value'] as double;
      if (value <= 0) {
        labelStart += value * 2 * math.pi;
        continue;
      }
      final sweepAngle = value * 2 * math.pi - gap;
      final midAngle = labelStart + sweepAngle / 2;
      final offset = Offset(
        center.dx + (radius - strokeWidth / 2) * math.cos(midAngle),
        center.dy + (radius - strokeWidth / 2) * math.sin(midAngle),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: d['label'] as String,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas,
          Offset(offset.dx - tp.width / 2, offset.dy - tp.height / 2));
      labelStart += sweepAngle + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter old) =>
      old.male != male || old.female != female || old.other != other;
}