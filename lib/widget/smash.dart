import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../app/routes/app_pages.dart';
import '../core/constant/styles.dart';

// ─── Model ───────────────────────────────────────────────────────────────────
class DiscoverProfile {
  final String name;
  final int age;
  final String profession;
  final String imagePath;

  const DiscoverProfile({
    required this.name,
    required this.age,
    required this.profession,
    required this.imagePath,
  });
}

// ─── Discover Tab ─────────────────────────────────────────────────────────────
class DiscoverTab extends StatefulWidget {
  const DiscoverTab({Key? key}) : super(key: key);

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab>
    with SingleTickerProviderStateMixin {

  final List<DiscoverProfile> _profiles = const [
    DiscoverProfile(name: "Aditya Kumar",  age: 30, profession: "Graphic Designer",  imagePath: "assets/image/person_pic.jpg"),
    DiscoverProfile(name: "Rahul Sharma",  age: 27, profession: "Software Engineer", imagePath: "assets/image/Rahul_Sharma.png"),
    DiscoverProfile(name: "Priya Verma",   age: 25, profession: "UI/UX Designer",    imagePath: "assets/image/Priya_Verma.png"),
    DiscoverProfile(name: "Arjun Singh",   age: 28, profession: "Product Manager",   imagePath: "assets/image/Arjun_Singh.png"),
    DiscoverProfile(name: "Neha Gupta",    age: 26, profession: "Marketing Lead",    imagePath: "assets/image/Neha_Gupta.png"),
  ];

  int _currentIndex = 0;
  Offset _dragOffset = Offset.zero;
  double _dragAngle = 0.0;
  bool _isAnimating = false;

  AnimationController? _flyController;
  Animation<Offset>? _flyAnimation;

  double get _likeOpacity =>
      _dragOffset.dx > 0 ? (_dragOffset.dx / 120).clamp(0.0, 1.0) : 0.0;
  double get _nopeOpacity =>
      _dragOffset.dx < 0 ? (-_dragOffset.dx / 120).clamp(0.0, 1.0) : 0.0;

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
          _currentIndex = (_currentIndex + 1) % _profiles.length;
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

    debugPrint(toRight
        ? "Liked: ${_profiles[_currentIndex].name}"
        : "Passed: ${_profiles[_currentIndex].name}");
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
    final profile = _profiles[_currentIndex];
    final nextProfile = _profiles[(_currentIndex + 1) % _profiles.length];

    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 0.h),

          // ClipRect stops the flying card painting over the tab bar above
          ClipRect(
            child: SizedBox(
              width: double.infinity,
              height: 540.h,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [

                  // BACK CARD 2 — teal, furthest back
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

                  // BACK CARD 1 — next profile, dimmed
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
                            Image.asset(nextProfile.imagePath, fit: BoxFit.cover),
                            ColoredBox(color: Colors.black.withOpacity(0.30)),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // FRONT CARD — draggable, transforms independently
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

                              // image + stamps inside a single ClipRRect
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20.r),
                                child: SizedBox(
                                  width: 343.w,
                                  height: 445.h,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(profile.imagePath, fit: BoxFit.cover),

                                      // LIKE stamp
                                      // Positioned(
                                      //   top: 40.h,
                                      //   left: 20.w,
                                      //   child: Opacity(
                                      //     opacity: _likeOpacity,
                                      //     child: Transform.rotate(
                                      //       angle: -0.35,
                                      //       child: Container(
                                      //         padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                      //         decoration: BoxDecoration(
                                      //           border: Border.all(color: const Color(0xFF00C853), width: 3),
                                      //           borderRadius: BorderRadius.circular(8.r),
                                      //         ),
                                      //         child: Text("LIKE", style: TextStyle(color: const Color(0xFF00C853), fontSize: 28.sp, fontWeight: FontWeight.w800, letterSpacing: 2)),
                                      //       ),
                                      //     ),
                                      //   ),
                                      // ),

                                      // NOPE stamp
                                      // Positioned(
                                      //   top: 40.h,
                                      //   right: 20.w,
                                      //   child: Opacity(
                                      //     opacity: _nopeOpacity,
                                      //     child: Transform.rotate(
                                      //       angle: 0.35,
                                      //       child: Container(
                                      //         padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                      //         decoration: BoxDecoration(
                                      //           border: Border.all(color: const Color(0xFFE53935), width: 3),
                                      //           borderRadius: BorderRadius.circular(8.r),
                                      //         ),
                                      //         child: Text("NOPE", style: TextStyle(color: const Color(0xFFE53935), fontSize: 28.sp, fontWeight: FontWeight.w800, letterSpacing: 2)),
                                      //       ),
                                      //     ),
                                      //   ),
                                      // ),
                                    ],
                                  ),
                                ),
                              ),

                              // INFO CARD — overlaps bottom of image
                              Positioned(
                                bottom: -45.h,
                                child: Stack(
                                  children: [
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => Get.toNamed(Routes.otherProfile, arguments: _currentIndex),
                                      child: Container(
                                        width: 303.w,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(20.r),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.18),
                                              blurRadius: 20,
                                              spreadRadius: 0,
                                              offset: const Offset(0, 12),
                                            ),
                                          ],
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.fromLTRB(18.w, 14.h, 50.w, 30.h),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Flexible(child: Text(profile.name, style: SemiPop, overflow: TextOverflow.ellipsis)),
                                                  SizedBox(width: 5.w),
                                                  Text("- ${profile.age}", style: SemiPop),
                                                ],
                                              ),
                                              SizedBox(height: 4.h),
                                              Text(profile.profession, style: ExLight),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 10.w,
                                      top: 0,
                                      bottom: 0,
                                      child:
                                        GestureDetector(
                                          onTap: () => Get.toNamed(Routes.otherProfile, arguments: _currentIndex),
                                        child: Icon(Icons.keyboard_arrow_up, size: 40.sp)),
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

          // BOTTOM ACTIONS — unchanged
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
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, spreadRadius: 2, offset: const Offset(0, 4))],
                    ),
                    child: Center(child: Text("Knock", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14.sp))),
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
  }
}

// ─── Circle button ────────────────────────────────────────────────────────────
Widget _circleBtn(String asset) {
  return Container(
    width: 32.w,
    height: 32.h,
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(color: const Color(0xFF3C006B).withOpacity(0.25), blurRadius: 4, offset: const Offset(0, 4)),
        BoxShadow(color: const Color(0xFF3C006B).withOpacity(0.25), blurRadius: 4, offset: const Offset(0, -4)),
      ],
    ),
    child: Center(child: Image.asset(asset, width: 16.w, height: 16.h, fit: BoxFit.contain)),
  );
}

// ─── Request Tab ──────────────────────────────────────────────────────────────
Widget requestTab(controller) {
  return Obx(
        () => ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
      itemCount: controller.filteredMatches.length,
      itemBuilder: (context, index) {
        final match = controller.filteredMatches[index];
        return Container(
          height: 50.h,
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(30.r)),
          child: Row(
            children: [
              CircleAvatar(radius: 22.r, backgroundImage: AssetImage(match.image)),
              SizedBox(width: 12.w),
              Expanded(child: Text(match.name, style: PopMed)),
              Container(
                width: 20.w,
                height: 20.h,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0XFFDF2D30), width: 1.5.w)),
                child: Center(child: Icon(Icons.close, size: 18.sp, color: const Color(0XFFDF2D30))),
              ),
              SizedBox(width: 8.w),
              Container(
                width: 20.w,
                height: 20.h,
                decoration: const BoxDecoration(color: Color(0XFF2F5D62), shape: BoxShape.circle),
                child: Center(child: Icon(Icons.check, size: 18.sp, color: Colors.white)),
              ),
            ],
          ),
        );
      },
    ),
  );
}

// ─── Stories Tab ──────────────────────────────────────────────────────────────
Widget storiesTab(controller) {
  return SizedBox(
    width: double.infinity,
    height: 400.h,
    child: Stack(
      children: [
        Image.asset("assets/image/person_pic.jpg", width: double.infinity, height: double.infinity, fit: BoxFit.cover),
        Positioned(
          top: 15.h, right: 15.w,
          child: GestureDetector(onTap: () {}, child: Icon(Icons.photo, color: Colors.white, size: 24.sp)),
        ),
        Positioned(
          bottom: 0,
          child: Container(
            width: 600.w,
            height: 150.h,
            color: Colors.black.withOpacity(0.6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10.h),
                Padding(padding: EdgeInsets.only(left: 21.w), child: Text("Sat, 22 Nov, 7:00PM", style: PopReGu)),
                SizedBox(height: 6.h),
                Padding(padding: EdgeInsets.only(left: 21.w), child: Text("Arijit Singh -| Am Home India", style: MediumPopiMedi)),
                SizedBox(height: 6.h),
                Padding(padding: EdgeInsets.only(left: 21.w), child: Text("Tour 2025-26 | Indore", style: MediumPopiMedi)),
                SizedBox(height: 6.h),
                Padding(padding: EdgeInsets.only(left: 21.w), child: Text("India", style: MediumPopiMedi)),
                Padding(
                  padding: EdgeInsets.only(left: 12.w),
                  child: Row(children: [
                    Icon(Icons.location_on, color: Colors.deepPurple.shade900, size: 18.sp),
                    Text("5Km away ", style: PopReGu),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

// ─── Matches Tab ──────────────────────────────────────────────────────────────
Widget matchesTab(controller) {
  return Column(
    children: [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        child: SizedBox(
          height: 40.h,
          child: TextField(
            controller: controller.searchController,
            decoration: InputDecoration(
              hintText: "Search Matches",
              hintStyle: TextRegular,
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.shade200,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(color: Colors.black),
              ),
            ),
          ),
        ),
      ),
      SizedBox(height: 10.h),
      Expanded(
        child: Obx(
              () => ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            itemCount: controller.filteredMatches.length,
            itemBuilder: (context, index) {
              final match = controller.filteredMatches[index];
              return Container(
                height: 50.h,
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(30.r)),
                child: Row(
                  children: [
                    CircleAvatar(radius: 22.r, backgroundImage: AssetImage(match.image)),
                    SizedBox(width: 12.w),
                    Expanded(child: Text(match.name, style: PopMed)),
                    SizedBox(
                      width: 20.w,
                      height: 20.h,
                      child: Center(child: Image.asset("assets/image/match_chat.png", width: 24.w, height: 24.h)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ],
  );
}