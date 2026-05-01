import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Model/saocial_model.dart';
import '../../../../Model/social_photos_model.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/social_controller.dart';
import 'checked_in_users_sheet.dart';

class SocialDetailView extends StatefulWidget {
  const SocialDetailView({super.key});

  @override
  State<SocialDetailView> createState() => _SocialDetailViewState();
}

class _SocialDetailViewState extends State<SocialDetailView> {
  // GetX controller access
  final SocialController controller = Get.find<SocialController>();
  late final SocialModel social;

  // Local state for tabs: 0: Live stats, 1: Write Review, 2: Browse Gallery
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    social = Get.arguments as SocialModel;

    // API calls on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchSocialPhotos(social.id);
      controller.fetchActiveUsers(social.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(social),

          // Persistent Tab Bar and Header Info
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10.h),
                // Chips Row with tap functionality
                _buildTabChips(),
                SizedBox(height: 20.h),

                // Static Info section (always visible above tab content)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderAndTitle(social),
                      SizedBox(height: 16.h),
                      _buildDescription(social),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Dynamic Content based on selected tab
          _buildTabContent(),

          // Bottom Padding to prevent content being cut off by button/navbar
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      // Keep Check-in button fixed at bottom for Live Stats and Reviews
      bottomSheet: _selectedTabIndex != 2 ? Container(
          color: Colors.white,
          padding: EdgeInsets.only(bottom: 20.h, left: 16.w, right: 16.w, top: 10.h),
          child: _buildCheckInButton(social)
      ) : null,
    );
  }

  // --- UI Methods ---

  Widget _buildSliverHeader(SocialModel social) {
    return SliverAppBar(
      expandedHeight: 400.h,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          margin: EdgeInsets.all(8.w),
          child: Icon(Icons.arrow_back_outlined, color: Colors.white, size: 28.sp),
        ),
      ),
      actions: [
        Container(
          margin: EdgeInsets.only(right: 16.w, top: 8.h, bottom: 8.h),
          height: 32.h,
          width: 32.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(width: 1, color: Colors.white),
          ),

          child: Icon(Icons.favorite, color: Colors.white, size: 20.sp),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: ClipRRect(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Obx(() {
                final photos = controller.socialPhotos.value;
                final isLoading = controller.isPhotosLoading.value;
                if (isLoading) {
                  return Container(color: const Color(0xFFEEEDEF), child: const Center(child: CircularProgressIndicator()));
                }
                final coverUrl = photos?.cover?.photoUrl;
                if (coverUrl != null && coverUrl.isNotEmpty) {
                  return Image.network(coverUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholderCover());
                }
                return _placeholderCover();
              }),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black.withOpacity(0.4), Colors.transparent, Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderCover() {
    return Container(color: const Color(0xFFEEEDEF), child: Center(child: Icon(Icons.broken_image, size: 64.sp, color: Colors.black26)));
  }

  Widget _buildTabChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          _chipButton("Live stats", _selectedTabIndex == 0, () => setState(() => _selectedTabIndex = 0)),
          SizedBox(width: 5.w),
          _chipButton("Write Review", _selectedTabIndex == 1, () => setState(() => _selectedTabIndex = 1)),
          SizedBox(width: 5.w),
          _chipButton("Browse Gallery", _selectedTabIndex == 2, () => setState(() => _selectedTabIndex = 2)),
        ],
      ),
    );
  }

  Widget _buildHeaderAndTitle(SocialModel social) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(social.distanceKm != null ? "${social.timings} • ${social.formattedDistance}" : social.timings, style: RobMed),
        SizedBox(height: 6.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(social.name, style: PopMedium)),
            Row(
              children: [
                Container(
                  height: 20.h, width: 20.w,
                  decoration: BoxDecoration(color: const Color(0xFF43116A), borderRadius: BorderRadius.circular(4.r)),
                  child: Icon(Icons.star, size: 14.sp, color: Colors.white),
                ),
                SizedBox(width: 5.w),
                Text("4.1", style: PopMedi), // Hardcoded rating box as per design
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescription(SocialModel social) {
    return Text(social.description, style: Regpop);
  }

  // --- Dynamic Tab Content ---

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 2:
        return _buildBrowseGalleryTab();
      case 1:
        return _buildWriteReviewTab();
      case 0:
      default:
        return _buildLiveStatsTab();
    }
  }

  // Tab 0: Live Stats (Integration of your existing widgets)
  Widget _buildLiveStatsTab() {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          _buildVibeRow(social),
          SizedBox(height: 16.h),
          _buildAmenities(social),
          SizedBox(height: 20.h),
          _buildActiveUsers(social),
          SizedBox(height: 30.h),
        ]),
      ),
    );
  }

  // Tab 1: Write Review (Placeholder)
  Widget _buildWriteReviewTab() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Center(child: Text("Review functionality goes here", style: Regpop)),
      ),
    );
  }

  // Tab 2: Browse Gallery (THE REQUSTED PART)
  Widget _buildBrowseGalleryTab() {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      sliver: Obx(() {
        final photos = controller.socialPhotos.value;
        final isLoading = controller.isPhotosLoading.value;

        if (isLoading) {
          return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
        }

        final gallery = photos?.gallery ?? [];

        // CONDITION: Agar photo nahi hai toh...
        if (gallery.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 40.h),
                Icon(Icons.photo_library_outlined, size: 80.sp, color: Colors.grey[400]),
                SizedBox(height: 16.h),
                Text(
                  "Pictures are not available", // Specified text
                  style: Regpop?.copyWith(color: Colors.grey[600], fontSize: 16.sp),
                ),
              ],
            ),
          );
        }

        // Show photos in a grid if available
        return SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8.w,
            crossAxisSpacing: 8.w,
            childAspectRatio: 1, // Square cells
          ),
          delegate: SliverChildBuilderDelegate(
                (context, index) {
              final photo = gallery[index];
              return GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => _PhotoViewer(photos: gallery, initialIndex: index))),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.network(
                    photo.photoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFEEEDEF),
                      child: Icon(Icons.broken_image, color: Colors.black26, size: 28.sp),
                    ),
                  ),
                ),
              );
            },
            childCount: gallery.length,
          ),
        );
      }),
    );
  }

  // --- Helper Widgets from original code ---

  Widget _buildVibeRow(SocialModel social) {
    if (social.vibe.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8.w, runSpacing: 6.h, children: social.vibe.map((v) => _Chip(label: v, icon: Icons.mood)).toList());
  }

  Widget _buildAmenities(SocialModel social) {
    if (social.amenities.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Amenities', style: PopMedium?.copyWith(fontSize: 16.sp)),
      SizedBox(height: 10.h),
      Wrap(spacing: 8.w, runSpacing: 6.h, children: social.amenities.map((a) => _Chip(label: a, icon: _amenityIcon(a))).toList()),
    ]);
  }

  Widget _buildActiveUsers(SocialModel social) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('People Here Now', style: PopMedium?.copyWith(fontSize: 16.sp)),
        GestureDetector(onTap: () => controller.fetchActiveUsers(social.id), child: Text('Refresh', style: Regpop?.copyWith(color: Colors.blue))),
      ]),
      SizedBox(height: 8.h),
      Obx(() {
        final users = controller.activeUsers;
        if (users.isEmpty) {
          return Container(padding: EdgeInsets.all(14.w), decoration: BoxDecoration(color: const Color(0xFFEEEDEF), borderRadius: BorderRadius.circular(12.r)), child: Row(children: [Icon(Icons.people_outline, size: 20.sp, color: Colors.black45), SizedBox(width: 8.w), Text('No one checked in yet!', style: Regpop?.copyWith(color: Colors.black45))]));
        }
        return Text('${users.length} people are here now', style: Regpop);
      }),
    ]);
  }

  Widget _buildCheckInButton(SocialModel social) {
    return Obx(() {
      final isCheckedIn = controller.isCheckedInTo(social.id);
      final isLoading = controller.isCheckingIn.value;
      return SizedBox(
        width: 330.17.w, height: 48.h,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: isCheckedIn ? Colors.green : Color(0xFFE07A5F), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r))),
          onPressed: isLoading ? null : () => controller.handleCheckIn(social.id),
          child: isLoading ? SizedBox(height: 20.h, width: 20.h, child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text(isCheckedIn ? "Checked In" : "Check In", style: PopMediu?.copyWith(color: Colors.white)),
        ),
      );
    });
  }

  Widget _chipButton(String text, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(color: selected ? Colors.black : Colors.transparent, borderRadius: BorderRadius.circular(17.r), border: Border.all(color: Colors.black)),
        child: Text(text, style: TextStyle(color: selected ? Colors.white : Colors.black, fontWeight: FontWeight.w500, fontSize: 14.sp)),
      ),
    );
  }

  IconData _amenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'wifi': return Icons.wifi;
      case 'parking': return Icons.local_parking;
      case 'ac': return Icons.ac_unit;
      case 'music': return Icons.music_note;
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
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
        title: Text('${_currentIndex + 1} / ${widget.photos.length}', style: const TextStyle(color: Colors.white, fontSize: 14)),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.photos.length,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemBuilder: (context, index) {
          return InteractiveViewer(child: Center(child: Image.network(widget.photos[index].photoUrl, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.white38, size: 64))));
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _Chip({required this.label, required this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h), decoration: BoxDecoration(color: const Color(0xFFEEEDEF), borderRadius: BorderRadius.circular(20.r)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 13.sp, color: Colors.black54), SizedBox(width: 4.w), Text(label, style: TextStyle(fontSize: 12.sp, color: Colors.black87))]));
  }
}