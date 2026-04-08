import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../Search.dart';
import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../controllers/home_controller.dart';
import '../../../../widget/live_crowd.dart';

// ─── Design reference: iPhone 16 Pro Max – 375 × 812 ─────────────────────────
// ScreenUtilInit must use: designSize: const Size(375, 812)
//
// ✅ Updated (adaptive):  AppBar | Search bar | Category icons
// 🔒 Kept original:       Event Check-In Card | Trending Now | PageView / FlipCard
// ─────────────────────────────────────────────────────────────────────────────

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final controller = Get.find<HomeController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.pageController.hasClients) {
        controller.pageController.jumpToPage(1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // ── Search bar ────────────────────────────────────────────
                  // Figma Rectangle 1161: W:334 H:45 Top:95 Left:20 R:10
                  // Group 49247: W:334 H:92 Top:48 Left:20
                  Padding(
                    padding: EdgeInsets.only(
                      left: 20.w,
                      right: 20.w,
                      top: 10.h,
                      bottom: 10.h,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const SearchScreen()),
                        );
                      },
                      child: AbsorbPointer(
                        child: Container(
                          width: 334.w,
                          height: 45.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEEDEF),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: TextField(
                            controller: controller.searchController,
                            enabled: false,
                            decoration: InputDecoration(
                              hintText: "Search cafes, bars, lounges, artists...",
                              hintStyle: PopRegu.copyWith(
                                color: Colors.black87,
                                fontSize: 12.sp,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.black87,
                                size: 15.sp,
                              ),
                              border: InputBorder.none,
                              isDense: true, // ✅ Fixes vertical alignment inconsistency
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 7.h, // ✅ Symmetric vertical keeps it centered
                                horizontal: 0,
                              ),
                              disabledBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Category icons ────────────────────────────────────────
                  // Figma: icon W:34 H:34 | label 10sp Medium #000000
                  Padding(
                    padding: EdgeInsets.symmetric(
                        vertical: 10.h, horizontal: 8.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        controller.categories.length,
                            (index) {
                          var category = controller.categories[index];
                          return GestureDetector(
                            onTap: () => controller.selectCategory(index),
                            child: Column(
                              children: [
                                Image.asset(
                                  category["icon"]!,
                                  height: 34.h,
                                  width: 34.w,
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  category["name"]!,
                                  style: PopMedium.copyWith(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // ════════════════════════════════════════════════════════════
                  // 🔒 ORIGINAL CODE BELOW — Event Check-In Card + Trending Now
                  // ════════════════════════════════════════════════════════════

                  SizedBox(height: 15.h),
                  Padding(
                    padding: EdgeInsets.only(left: 9.w, right: 9.w),
                    child: _eventCheckInCard(),
                  ),
                  SizedBox(height: 35.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      children: [
                        const Expanded(
                            child:
                            Divider(color: Colors.black, thickness: 0.5)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15.w),
                          child: Text("TRENDING NOW",
                              style: PopSemibol.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                  color: Colors.black)),
                        ),
                        const Expanded(
                            child:
                            Divider(color: Colors.black, thickness: 0.5)),
                      ],
                    ),
                  ),
                  SizedBox(height: 25.h),
                  SizedBox(
                    height: 450.h,
                    child: PageView.builder(
                      controller: controller.pageController,
                      itemCount: controller.events.length,
                      onPageChanged: controller.onPageChanged,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: _FlipCard(
                              frontImage: controller.events[index].image,
                              controller: controller),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 80.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  // Adaptive: location icon 28sp | title 16sp bold | subtitle 12sp
  // Actions: heart/bell 24sp | avatar 18r
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 60.h,
      titleSpacing: 16.w,
      title: Row(
        children: [
          Icon(Icons.location_on,
              color: const Color(0xFFABAAB3), size: 28.sp),
          SizedBox(width: 6.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Indore India",
                style: PopMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Row(
                  children: [
                    Text("Change ",
                        style: PopMdm.copyWith(
                            fontSize: 12.sp, color: Colors.grey)),
                    Icon(Icons.keyboard_arrow_down,
                        size: 16.sp, color: Colors.grey),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
            onPressed: () {},
            icon: Icon(Icons.favorite_border,
                color: const Color(0xFF303C42), size: 24.sp)),
        IconButton(
            onPressed: () {},
            icon: Icon(Icons.notifications_none,
                color: const Color(0xFF303C42), size: 24.sp)),
        Padding(
          padding: EdgeInsets.only(right: 14.w, left: 4.w),
          child: GestureDetector(
            onTap: () => Get.toNamed(Routes.profile),
            child: CircleAvatar(
              radius: 18.r,
              backgroundImage:
              const AssetImage("assets/image/profile_login.jpg"),
            ),
          ),
        ),
      ],
    );
  }

  // ── Event Check-In Card ───────────────────────────────────────────────────
  // Figma Frame 55: W:357 H:127 Left:9 R:20  bg: LinearGradient #000→#FFF
  // Date text:   W:89  H:9  Top:21 Left:25  → 6sp Medium #000000
  // Title text:  W:180 H:28 Top:35 Left:24  → 9sp Bold   #000000
  // Venue text:  W:105 H:12 Top:68 Left:25  → 8sp Medium #000000
  // Check-In btn (Frame 56): W:55 H:16 Top:90 Left:25 R:4 bg:#000000
  // Right image:  W:106 H:102 Top:13 Left:234 R:10 (#FF3A3A placeholder)
  Widget _eventCheckInCard() {
    return Container(
      width: 357.w,
      constraints: BoxConstraints(minHeight: 127.h),
      padding: EdgeInsets.all(13.r),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEDEF),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Left text column ────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date — 6sp Medium
                Text(
                  "Wed, 31 Dec, 7:30 PM",
                  style: PopMe.copyWith(fontSize: 6.sp, color: Colors.black54),
                ),
                SizedBox(height: 6.h),
                // Title — 9sp Bold W:180
                SizedBox(
                  width: 180.w,
                  child: Text(
                    "The Red Carpet Bhopal's Grandest New Year Celebration",
                    style: PopiBol.copyWith(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                      color: Colors.black,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                // Venue — 8sp Medium
                Text(
                  "Effotel by sayaji. Bhopal",
                  style: PopM.copyWith(fontSize: 8.sp, color: Colors.black54),
                ),
                SizedBox(height: 10.h),
                // Check-In button — W:55 H:16 R:4 bg:#000000
                Container(
                  width: 55.w,
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "Check-In",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 7.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          // ── Right image — W:106 H:102 R:10 ─────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: Image.asset(
              "assets/image/smash.png",
              height: 102.h,
              width: 106.w,
              fit: BoxFit.cover,
            ),
          ),
        ],

      ),
    );
  }
}

// ─── Flip Card ────────────────────────────────────────────────────────────────
// 🔒 ORIGINAL — not changed
class _FlipCard extends StatefulWidget {
  final String frontImage;
  final HomeController controller;
  const _FlipCard({required this.frontImage, required this.controller});

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animation;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _animation = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _flip() {
    if (_isFlipped) {
      _animController.reverse();
    } else {
      _animController.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _flip,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final isFrontVisible = _animation.value < 0.5;
          final angle = _animation.value * pi;
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            alignment: Alignment.center,
            child: isFrontVisible
                ? _buildFront()
                : Transform(
                transform: Matrix4.identity()..rotateY(pi),
                alignment: Alignment.center,
                child: _buildBack()),
          );
        },
      ),
    );
  }

  Widget _buildFront() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25.r),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(widget.frontImage, fit: BoxFit.cover),
          Positioned(
            bottom: 16.h,
            right: 16.w,
            child: Container(
              padding:
              EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.people, color: Colors.white, size: 14.sp),
                  SizedBox(width: 4.w),
                  Text("Live Crowd",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25.r),
      child: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: liveCrowdCard(widget.controller),
        ),
      ),
    );
  }
}
