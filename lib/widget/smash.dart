

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../Model/active_user_model.dart';
import '../../../../core/constant/styles.dart';
import '../app/modules/discover/controllers/discover_controller.dart';
import '../app/routes/app_pages.dart';

// ─── Discover Tab ─────────────────────────────────────────────────────────────
class DiscoverTab extends StatefulWidget {
  const DiscoverTab({Key? key}) : super(key: key);

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab>
    with SingleTickerProviderStateMixin {

  final DiscoverController _discoverController = Get.find<DiscoverController>();

  int _currentIndex = 0;
  Offset _dragOffset = Offset.zero;
  double _dragAngle = 0.0;
  bool _isAnimating = false;

  AnimationController? _flyController;
  Animation<Offset>? _flyAnimation;

  @override
  void initState() {
    super.initState();
    _flyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (!mounted) return;
        _flyController!.removeListener(_onFlyTick);
        setState(() {
          _currentIndex =
              (_currentIndex + 1) % _discoverController.activeUsers.length;
          _dragOffset = Offset.zero;
          _dragAngle = 0.0;
          _isAnimating = false;
        });
        _flyController!.reset();
      }
    });
  }

  @override
  void dispose() {
    _flyController?.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_isAnimating) return;
    setState(() {
      _dragOffset += d.delta;
      _dragAngle = (_dragOffset.dx / 300) * 15 * (3.14159 / 180);
    });
  }

  void _onPanEnd(DragEndDetails d) {
    if (_isAnimating) return;
    if (_dragOffset.dx > 100) {
      _flyOut(toRight: true);
    } else if (_dragOffset.dx < -100) {
      _flyOut(toRight: false);
    } else {
      setState(() {
        _dragOffset = Offset.zero;
        _dragAngle = 0.0;
      });
    }
  }

  void _flyOut({required bool toRight}) {
    if (_flyController == null || !mounted) return;
    _isAnimating = true;

    final sw = MediaQuery.of(context).size.width;
    final end = toRight
        ? Offset(sw * 1.6, _dragOffset.dy - 60)
        : Offset(-sw * 1.6, _dragOffset.dy - 60);

    _flyAnimation = Tween<Offset>(begin: _dragOffset, end: end).animate(
      CurvedAnimation(parent: _flyController!, curve: Curves.easeOut),
    );
    _flyController!.addListener(_onFlyTick);
    _flyController!.forward();
  }

  void _onFlyTick() {
    if (!mounted || _flyAnimation == null) return;
    setState(() {
      _dragOffset = _flyAnimation!.value;
      _dragAngle = (_dragOffset.dx / 300) * 15 * (3.14159 / 180);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // ── Loading ──────────────────────────────────────────────────
      if (_discoverController.isLoadingUsers.value) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0XFF2F5D62)),
        );
      }

      // ── Not Checked In ───────────────────────────────────────────
      if (_discoverController.errorMessage.value.isNotEmpty) {
        return _buildEmptyState(
          icon: Icons.location_off_outlined,
          title: 'Not Checked In',
          subtitle: _discoverController.errorMessage.value,
        );
      }

      // ── No Users ─────────────────────────────────────────────────
      final users = _discoverController.activeUsers;
      if (users.isEmpty) {
        return _buildEmptyState(
          icon: Icons.people_outline,
          title: 'No one here yet',
          subtitle: 'Be the first one or try adjusting your filters',
          showRefresh: true,
        );
      }

      // ── Reset index if out of bounds ─────────────────────────────
      if (_currentIndex >= users.length) {
        _currentIndex = 0;
      }

      final profile = users[_currentIndex];
      final nextProfile = users[(_currentIndex + 1) % users.length];

      return SingleChildScrollView(
        child: Column(
          children: [
            ClipRect(
              child: SizedBox(
                width: double.infinity,
                height: 540.h,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [

                    // BACK CARD 2 — teal
                    Positioned(
                      top: 4.h,
                      child: Container(
                        width: 303.w,
                        height: 461.h,
                        decoration: BoxDecoration(
                          color: const Color(0XFF2F5D62).withOpacity(0.37),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),
                    ),

                    // BACK CARD 1 — next profile
                    Positioned(
                      top: 12.h,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: SizedBox(
                          width: 325.w,
                          height: 453.h,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildProfileImage(nextProfile.photo),
                              ColoredBox(
                                  color: Colors.black.withOpacity(0.30)),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // FRONT CARD — draggable
                    Positioned(
                      top: 20.h,
                      child: GestureDetector(
                        onPanUpdate: _onPanUpdate,
                        onPanEnd: _onPanEnd,
                        child: Transform.translate(
                          offset: _dragOffset,
                          child: Transform.rotate(
                            angle: _dragAngle,
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [

                                // Photo
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(20.r),
                                  child: SizedBox(
                                    width: 343.w,
                                    height: 445.h,
                                    child: _buildProfileImage(profile.photo),
                                  ),
                                ),

                                // INFO CARD
                                Positioned(
                                  bottom: -45.h,
                                  child: Stack(
                                    children: [
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => Get.toNamed(
                                            Routes.otherProfile,
                                            arguments: _discoverController.activeUsers[_currentIndex]),
                                        child: Container(
                                          width: 303.w,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                            BorderRadius.circular(20.r),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.18),
                                                blurRadius: 20,
                                                spreadRadius: 0,
                                                offset: const Offset(0, 12),
                                              ),
                                            ],
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.fromLTRB(
                                                18.w, 14.h, 50.w, 30.h),
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                  MainAxisSize.min,
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        profile.name,
                                                        style: SemiPop,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    SizedBox(width: 5.w),
                                                    if (profile.age > 0)
                                                      Text(
                                                          '- ${profile.age}',
                                                          style: SemiPop),
                                                  ],
                                                ),
                                                SizedBox(height: 4.h),
                                                if (profile.profession
                                                    .isNotEmpty)
                                                  Text(profile.profession,
                                                      style: ExLight),
                                                if (profile.vibes.isNotEmpty)
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                        top: 4.h),
                                                    child: Text(
                                                      profile.vibes.join(' · '),
                                                      style: TextStyle(
                                                        fontSize: 10.sp,
                                                        color: const Color(
                                                            0XFF2F5D62),
                                                        fontWeight:
                                                        FontWeight.w500,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                      TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        right: 10.w,
                                        top: 0,
                                        bottom: 0,
                                        child: GestureDetector(
                                          onTap: () => Get.toNamed(
                                              Routes.otherProfile,
                                              arguments: _currentIndex),
                                          child: Icon(
                                              Icons.keyboard_arrow_up,
                                              size: 40.sp),
                                        ),
                                      ),
                                    ],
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
              ),
            ),

            SizedBox(height: 40.h),

            // BOTTOM ACTIONS
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 36.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleBtn("assets/image/share.png"),
                  GestureDetector(
                    onTap: () => _flyOut(toRight: true),
                    child: Container(
                      width: 119.w,
                      height: 32.h,
                      decoration: BoxDecoration(
                        color: const Color(0XFF2F5D62),
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Center(
                        child: Text(
                          "Knock",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _circleBtn("assets/image/light.png"),
                ],
              ),
            ),

            SizedBox(height: 40.h),
          ],
        ),
      );
    });
  }

  // ── Profile Image — handles network URL, local File path, or asset ──
  Widget _buildProfileImage(String photo) {
    if (photo.isEmpty) {
      return Container(
        color: Colors.grey.shade200,
        child: Center(
          child: Icon(Icons.person, size: 80.sp, color: Colors.grey),
        ),
      );
    }

    // Network URL
    if (photo.startsWith('http')) {
      return Image.network(
        photo,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _photoPlaceholder(),
        loadingBuilder: (_, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: Colors.grey.shade100,
            child: const Center(
              child: CircularProgressIndicator(color: Color(0XFF2F5D62)),
            ),
          );
        },
      );
    }

    // Local file path
    if (photo.startsWith('/')) {
      return Image.file(
        File(photo),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _photoPlaceholder(),
      );
    }

    // Asset
    return Image.asset(
      photo,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _photoPlaceholder(),
    );
  }

  Widget _photoPlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: Center(
        child: Icon(Icons.person, size: 80.sp, color: Colors.grey.shade400),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showRefresh = false,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64.sp, color: Colors.grey.shade400),
            SizedBox(height: 16.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            if (showRefresh) ...[
              SizedBox(height: 20.h),
              GestureDetector(
                onTap: () => _discoverController.fetchActiveUsers(),
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 24.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: const Color(0XFF2F5D62),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    'Refresh',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Circle Button ────────────────────────────────────────────────────────────
Widget _circleBtn(String asset) {
  return Container(
    width: 32.w,
    height: 32.h,
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
            color: const Color(0xFF3C006B).withOpacity(0.25),
            blurRadius: 4,
            offset: const Offset(0, 4)),
        BoxShadow(
            color: const Color(0xFF3C006B).withOpacity(0.25),
            blurRadius: 4,
            offset: const Offset(0, -4)),
      ],
    ),
    child: Center(
      child: Image.asset(asset,
          width: 16.w, height: 16.h, fit: BoxFit.contain),
    ),
  );
}