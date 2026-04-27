// lib/app/modules/social/views/social_detail_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../Model/saocial_model.dart';
import '../../../../Model/social_photos_model.dart';
import '../controllers/social_controller.dart';

class SocialDetailView extends GetView<SocialController> {
  const SocialDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final SocialModel social = Get.arguments as SocialModel;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchSocialPhotos(social.id);
      controller.fetchActiveUsers(social.id);
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(social),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(social),
                  SizedBox(height: 16.h),
                  _buildVibeRow(social),
                  SizedBox(height: 16.h),
                  _buildDescription(social),
                  SizedBox(height: 16.h),
                  _buildAmenities(social),
                  SizedBox(height: 20.h),
                  _buildGallery(context),
                  SizedBox(height: 20.h),
                  _buildActiveUsers(social),
                  SizedBox(height: 32.h),
                  _buildCheckInButton(social),
                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(SocialModel social) {
    return SliverAppBar(
      expandedHeight: 260.h,
      pinned: true,
      backgroundColor: Colors.white,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          margin: EdgeInsets.all(8.w),
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Obx(() {
          final photos = controller.socialPhotos.value;
          final isLoading = controller.isPhotosLoading.value;
          if (isLoading) {
            return Container(
              color: const Color(0xFFEEEDEF),
              child: const Center(child: CircularProgressIndicator()),
            );
          }
          final coverUrl = photos?.cover?.photoUrl;
          if (coverUrl != null && coverUrl.isNotEmpty) {
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.network(coverUrl, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholderCover()),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.35)],
                    ),
                  ),
                ),
              ],
            );
          }
          return _placeholderCover();
        }),
      ),
    );
  }

  Widget _placeholderCover() {
    return Container(
      color: const Color(0xFFEEEDEF),
      child: Center(child: Icon(Icons.storefront, size: 64.sp, color: Colors.black26)),
    );
  }

  Widget _buildHeader(SocialModel social) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(social.name,
            style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold)),
        SizedBox(height: 6.h),
        Row(children: [
          Icon(Icons.access_time, size: 14.sp, color: Colors.grey),
          SizedBox(width: 4.w),
          Text(social.timings,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey)),
          if (social.distanceKm != null) ...[
            SizedBox(width: 12.w),
            Icon(Icons.near_me, size: 14.sp, color: Colors.grey),
            SizedBox(width: 4.w),
            Text(social.formattedDistance,
                style: TextStyle(fontSize: 13.sp, color: Colors.grey)),
          ],
        ]),
      ],
    );
  }

  Widget _buildVibeRow(SocialModel social) {
    if (social.vibe.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8.w,
      runSpacing: 6.h,
      children: social.vibe.map((v) => _Chip(label: v, icon: Icons.mood)).toList(),
    );
  }

  Widget _buildDescription(SocialModel social) {
    return Text(social.description,
        style: TextStyle(fontSize: 14.sp, color: Colors.black87, height: 1.6));
  }

  Widget _buildAmenities(SocialModel social) {
    if (social.amenities.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Amenities',
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
        SizedBox(height: 10.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 6.h,
          children: social.amenities
              .map((a) => _Chip(label: a, icon: _amenityIcon(a)))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildGallery(BuildContext context) {
    return Obx(() {
      final photos = controller.socialPhotos.value;
      final isLoading = controller.isPhotosLoading.value;

      if (isLoading) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gallery',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 10.h),
            SizedBox(height: 110.h,
                child: const Center(child: CircularProgressIndicator())),
          ],
        );
      }

      final gallery = photos?.gallery ?? [];
      if (gallery.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gallery',
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
          SizedBox(height: 10.h),
          SizedBox(
            height: 110.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: gallery.length,
              separatorBuilder: (_, __) => SizedBox(width: 10.w),
              itemBuilder: (ctx, index) {
                final photo = gallery[index];
                return GestureDetector(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          _PhotoViewer(photos: gallery, initialIndex: index))),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.network(
                      photo.photoUrl,
                      width: 110.w,
                      height: 110.h,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 110.w,
                        height: 110.h,
                        color: const Color(0xFFEEEDEF),
                        child: Icon(Icons.broken_image,
                            color: Colors.black26, size: 28.sp),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildActiveUsers(SocialModel social) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('People Here Now',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
            GestureDetector(
              onTap: () => controller.fetchActiveUsers(social.id),
              child: Text('Refresh',
                  style: TextStyle(fontSize: 12.sp, color: Colors.blue)),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Obx(() {
          final users = controller.activeUsers;
          if (users.isEmpty) {
            return Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: const Color(0xFFEEEDEF),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(children: [
                Icon(Icons.people_outline, size: 20.sp, color: Colors.black45),
                SizedBox(width: 8.w),
                Text('No one checked in yet — be the first!',
                    style: TextStyle(fontSize: 13.sp, color: Colors.black45)),
              ]),
            );
          }
          return Text('${users.length} people are here now',
              style: TextStyle(fontSize: 13.sp));
        }),
      ],
    );
  }

  Widget _buildCheckInButton(SocialModel social) {
    return Obx(() {
      final isCheckedIn = controller.isCheckedInTo(social.id);
      final isLoading = controller.isCheckingIn.value;
      return SizedBox(
        width: double.infinity,
        height: 52.h,
        child: ElevatedButton(
          onPressed: isLoading ? null : () => controller.handleCheckIn(social.id),
          style: ElevatedButton.styleFrom(
            backgroundColor: isCheckedIn ? Colors.green : Colors.black,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r)),
          ),
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(
            isCheckedIn ? '✓  Checked In — Tap to Check Out' : 'Check In',
            style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
        ),
      );
    });
  }

  IconData _amenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'wifi': return Icons.wifi;
      case 'parking': return Icons.local_parking;
      case 'rooftop': return Icons.roofing;
      case 'ac': return Icons.ac_unit;
      case 'live music': return Icons.music_note;
      case 'music': return Icons.headphones;
      default: return Icons.star_outline;
    }
  }
}

// ── Full-Screen Photo Viewer ──────────────────────────────────────────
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

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('${_currentIndex + 1} / ${widget.photos.length}',
            style: const TextStyle(color: Colors.white, fontSize: 14)),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.photos.length,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: Center(
              child: Image.network(
                widget.photos[index].photoUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image, color: Colors.white38, size: 64),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Chip ──────────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _Chip({required this.label, required this.icon});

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
          Text(label, style: TextStyle(fontSize: 12.sp, color: Colors.black87)),
        ],
      ),
    );
  }
}