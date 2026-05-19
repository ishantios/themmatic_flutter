import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/map_controller.dart';
import '../../../../Model/saocial_model.dart';
// RadarSocialModel & RadarFriendModel come from map_controller.dart (same file)

// ─────────────────────────────────────────────────────────────────────────────
// MapView
// ─────────────────────────────────────────────────────────────────────────────
class MapView extends StatelessWidget {
  MapView({super.key});

  final MapController controller = Get.put(MapController());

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
            Icon(Icons.location_on, color: const Color(0XFFABAAB3), size: 28.sp),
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
                );
              }),
            ),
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
      ),
      body: Stack(
        children: [
          const _MapWidget(),
          Positioned(
            top: 16.h,
            left: 16.w,
            right: 16.w,
            child: const _FilterChipBar(),
          ),
          // ── Active people card (single tap on venue marker) ───────────────
          const _ActivePeopleCard(),
          Positioned(
            right: 16.w,
            bottom: 60.h,
            child: const _LocationFab(),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MAP WIDGET
// ─────────────────────────────────────────────────────────────────────────────
class _MapWidget extends StatelessWidget {
  const _MapWidget();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<MapController>();
    return Obx(() {
      final pos = c.currentPosition.value;
      if (pos.latitude == 0 && pos.longitude == 0) {
        return Container(
          color: const Color(0xFFF5F0E8),
          child: const Center(
            child: CircularProgressIndicator(color: Color(0xFFFFB300)),
          ),
        );
      }
      return GoogleMap(
        initialCameraPosition: CameraPosition(target: pos, zoom: 12.5),
        markers: c.markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        style: c.mapStyle.value.isEmpty ? null : c.mapStyle.value,
        zoomControlsEnabled: false,
        compassEnabled: false,
        mapToolbarEnabled: false,
        onMapCreated: (mapCtrl) => c.mapController = mapCtrl,
        // Dismiss card when user taps blank map area
        onTap: (_) => c.dismissSelectedSocial(),
      );
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ACTIVE PEOPLE CARD
// Shows on single tap of a venue marker.
// Tap the card itself → navigate to detail (same as double tap marker).
// ─────────────────────────────────────────────────────────────────────────────
class _ActivePeopleCard extends StatelessWidget {
  const _ActivePeopleCard();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<MapController>();

    return Obx(() {
      final social = c.selectedSocial.value;

      // Animate in/out
      return AnimatedPositioned(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        bottom: social != null ? 80.h : -180.h,
        left: 16.w,
        right: 16.w,
        child: social == null
            ? const SizedBox.shrink()
            : GestureDetector(
          // Tap card → open detail
          onTap: () {
            c.dismissSelectedSocial();
            final socialModel = SocialModel(
              id:          social.id,
              name:        social.name,
              description: social.description,
              vibe:        social.vibes,
              openTime:    social.openTime,
              closeTime:   social.closeTime,
              amenities:   social.amenities,
              latitude:    social.latitude,
              longitude:   social.longitude,
              categoryId:  '',
              hubId:       '',
              isTop:       0,
              distanceKm:  social.distanceKm,
            );
            Get.toNamed(Routes.social, arguments: socialModel);
          },
          child: Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.14),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                // Cover image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: social.coverUrl.isNotEmpty
                      ? Image.network(
                    social.coverUrl,
                    width: 60.w,
                    height: 60.w,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _fallbackIcon(),
                  )
                      : _fallbackIcon(),
                ),
                SizedBox(width: 12.w),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        social.name,
                        style: TextStyle(
                          fontFamily: 'poppins',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        social.timings,
                        style: TextStyle(
                          fontFamily: 'poppins',
                          fontSize: 11.sp,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: social.activePeopleCount > 0
                                  ? Colors.green.withOpacity(0.12)
                                  : Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.people_alt_rounded,
                                  size: 12.sp,
                                  color: social.activePeopleCount > 0
                                      ? Colors.green
                                      : Colors.grey,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  social.activePeopleCount > 0
                                      ? '${social.activePeopleCount} active now'
                                      : 'No one here yet',
                                  style: TextStyle(
                                    fontFamily: 'poppins',
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w500,
                                    color: social.activePeopleCount > 0
                                        ? Colors.green
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            social.formattedDistance,
                            style: TextStyle(
                              fontFamily: 'poppins',
                              fontSize: 10.sp,
                              color: const Color(0xFF6C63FF),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(width: 8.w),

                // Right arrow hint
                Column(
                  children: [
                    Icon(Icons.chevron_right,
                        size: 22.sp, color: Colors.grey),
                    SizedBox(height: 4.h),
                    // Dismiss X
                    GestureDetector(
                      onTap: c.dismissSelectedSocial,
                      child: Icon(Icons.close,
                          size: 16.sp, color: Colors.grey.shade400),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _fallbackIcon() => Container(
    width: 60.w,
    height: 60.w,
    decoration: BoxDecoration(
      color: Colors.black12,
      borderRadius: BorderRadius.circular(12.r),
    ),
    child: Icon(Icons.storefront, size: 28.sp, color: Colors.black54),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// FILTER CHIP BAR
// ─────────────────────────────────────────────────────────────────────────────
class _FilterChipBar extends StatefulWidget {
  const _FilterChipBar();

  @override
  State<_FilterChipBar> createState() => _FilterChipBarState();
}

class _FilterChipBarState extends State<_FilterChipBar> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlay;

  void _toggleDropdown(MapController c) =>
      _overlay != null ? _closeDropdown() : _openDropdown(c);

  void _openDropdown(MapController c) {
    _overlay = OverlayEntry(
      builder: (_) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _closeDropdown,
        child: Stack(
          children: [
            CompositedTransformFollower(
              link: _layerLink,
              offset: Offset(0, 48.h),
              child: Material(
                color: Colors.transparent,
                child: _DropdownMenu(
                  filters: c.filters,
                  selected: c.selectedFilter.value,
                  onSelect: (f) {
                    c.selectedFilter.value = f;
                    _closeDropdown();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
    Overlay.of(context).insert(_overlay!);
    setState(() {});
  }

  void _closeDropdown() {
    _overlay?.remove();
    _overlay = null;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _overlay?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<MapController>();
    return Obx(() {
      final selected = c.selectedFilter.value;
      final isOpen = _overlay != null;
      return Align(
        alignment: Alignment.centerLeft,
        child: CompositedTransformTarget(
          link: _layerLink,
          child: GestureDetector(
            onTap: () => _toggleDropdown(c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 40.h,
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.filter_alt,
                      size: 18.sp, color: const Color(0xFF6C63FF)),
                  SizedBox(width: 6.w),
                  Text(
                    selected,
                    style: TextStyle(
                      fontFamily: 'poppins',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(Icons.keyboard_arrow_down,
                        size: 18.sp, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

// ── Dropdown menu ─────────────────────────────────────────────────────────────
class _DropdownMenu extends StatelessWidget {
  const _DropdownMenu({
    required this.filters,
    required this.selected,
    required this.onSelect,
  });

  final List<String> filters;
  final String selected;
  final void Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(filters.length, (i) {
          final f = filters[i];
          final isSelected = f == selected;
          final isLast = i == filters.length - 1;
          return GestureDetector(
            onTap: () => onSelect(f),
            child: Container(
              width: double.infinity,
              padding:
              EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF6C63FF).withOpacity(0.07)
                    : Colors.transparent,
                borderRadius: isLast
                    ? BorderRadius.vertical(bottom: Radius.circular(14.r))
                    : i == 0
                    ? BorderRadius.vertical(top: Radius.circular(14.r))
                    : BorderRadius.zero,
                border: !isLast
                    ? Border(
                    bottom: BorderSide(
                        color: Colors.grey.shade100, width: 1))
                    : null,
              ),
              child: Text(
                f,
                style: TextStyle(
                  fontFamily: 'poppins',
                  fontSize: 13.sp,
                  fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected
                      ? const Color(0xFF6C63FF)
                      : Colors.black87,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LOCATION FAB
// ─────────────────────────────────────────────────────────────────────────────
class _LocationFab extends StatelessWidget {
  const _LocationFab();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<MapController>();
    return GestureDetector(
      onTap: () {
        final pos = c.currentPosition.value;
        c.mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
              CameraPosition(target: pos, zoom: 16)),
        );
      },
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(Icons.my_location,
            size: 22.sp, color: const Color(0xFF6C63FF)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// VENUE CARD  (horizontal)
// ─────────────────────────────────────────────────────────────────────────────
class _VenueCard extends StatelessWidget {
  const _VenueCard({required this.social});
  final RadarSocialModel social;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<MapController>();
    return GestureDetector(
      onTap: () => c.mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
              target: LatLng(social.latitude, social.longitude), zoom: 16),
        ),
      ),
      child: Column(
        children: [
          social.coverUrl.isNotEmpty
              ? Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              image: DecorationImage(
                image: NetworkImage(social.coverUrl),
                fit: BoxFit.cover,
              ),
            ),
          )
              : Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(Icons.storefront,
                size: 28.sp, color: Colors.black54),
          ),
          SizedBox(height: 4.h),
          SizedBox(
            width: 64.w,
            child: Text(
              social.name,
              style: TextStyle(
                  fontFamily: 'poppins',
                  fontSize: 10.sp,
                  color: Colors.black54),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (social.formattedDistance.isNotEmpty)
            SizedBox(
              width: 64.w,
              child: Text(
                social.formattedDistance,
                style: TextStyle(
                    fontFamily: 'poppins',
                    fontSize: 9.sp,
                    color: const Color(0xFF6C63FF)),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FRIEND CARD  (horizontal)
// ─────────────────────────────────────────────────────────────────────────────
class _FriendCard extends StatelessWidget {
  const _FriendCard({required this.friend});
  final RadarFriendModel friend;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<MapController>();
    return GestureDetector(
      onTap: () => c.mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
              target: LatLng(friend.latitude, friend.longitude), zoom: 16),
        ),
      ),
      child: Column(
        children: [
          friend.photoUrl.isNotEmpty
              ? Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(friend.photoUrl),
                fit: BoxFit.cover,
              ),
            ),
          )
              : Container(
            width: 60.w,
            height: 60.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF6C63FF),
            ),
            child:
            Icon(Icons.person, size: 28.sp, color: Colors.white),
          ),
          SizedBox(height: 5.h),
          SizedBox(
            width: 64.w,
            child: Text(
              friend.displayName,
              style: TextStyle(
                  fontFamily: 'poppins',
                  fontSize: 10.sp,
                  color: Colors.black54),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (friend.formattedDistance.isNotEmpty)
            SizedBox(
              width: 64.w,
              child: Text(
                friend.formattedDistance,
                style: TextStyle(
                    fontFamily: 'poppins',
                    fontSize: 9.sp,
                    color: const Color(0xFF6C63FF)),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// VENUE LIST TILE  (expanded)
// ─────────────────────────────────────────────────────────────────────────────
class _VenueListTile extends StatelessWidget {
  const _VenueListTile({required this.social});
  final RadarSocialModel social;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<MapController>();
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 0),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10.r),
        child: social.coverUrl.isNotEmpty
            ? Image.network(
          social.coverUrl,
          width: 44.w,
          height: 44.w,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _venueFallback(),
        )
            : _venueFallback(),
      ),
      title: Text(
        social.name,
        style: TextStyle(
          fontFamily: 'poppins',
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (social.formattedDistance.isNotEmpty)
            Text(
              social.formattedDistance,
              style: TextStyle(
                  fontFamily: 'poppins',
                  fontSize: 11.sp,
                  color: const Color(0xFF6C63FF)),
            ),
          Text(
            social.timings,
            style: TextStyle(
                fontFamily: 'poppins', fontSize: 11.sp, color: Colors.grey),
          ),
          if (social.activePeopleCount > 0)
            Text(
              '${social.activePeopleCount} active',
              style: TextStyle(
                  fontFamily: 'poppins',
                  fontSize: 11.sp,
                  color: Colors.green),
            ),
        ],
      ),
      trailing: Icon(Icons.chevron_right, size: 20.sp, color: Colors.grey),
      onTap: () => c.mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
              target: LatLng(social.latitude, social.longitude), zoom: 16),
        ),
      ),
    );
  }

  Widget _venueFallback() => Container(
    width: 44.w,
    height: 44.w,
    decoration: BoxDecoration(
      color: Colors.black12,
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Icon(Icons.storefront, size: 22.sp, color: Colors.black54),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// FRIEND LIST TILE  (expanded)
// ─────────────────────────────────────────────────────────────────────────────
class _FriendListTile extends StatelessWidget {
  const _FriendListTile({required this.friend});
  final RadarFriendModel friend;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<MapController>();
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 0),
      leading: CircleAvatar(
        radius: 22.r,
        backgroundColor: const Color(0xFF6C63FF),
        backgroundImage: friend.photoUrl.isNotEmpty
            ? NetworkImage(friend.photoUrl)
            : null,
        child: friend.photoUrl.isEmpty
            ? Icon(Icons.person, size: 22.sp, color: Colors.white)
            : null,
      ),
      title: Text(
        friend.displayName,
        style: TextStyle(
          fontFamily: 'poppins',
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        friend.formattedDistance,
        style: TextStyle(
            fontFamily: 'poppins',
            fontSize: 11.sp,
            color: const Color(0xFF6C63FF)),
      ),
      trailing: Icon(Icons.chevron_right, size: 20.sp, color: Colors.grey),
      onTap: () => c.mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
              target: LatLng(friend.latitude, friend.longitude), zoom: 16),
        ),
      ),
    );
  }
}