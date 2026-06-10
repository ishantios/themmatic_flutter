import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../Model/saocial_model.dart';
import '../../../../Search.dart';
import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../social/controllers/social_controller.dart';
import '../controllers/home_controller.dart';
import '../../../../widget/live_crowd.dart';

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
                  // ── Search Bar ──────────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.only(
                      left: 20.w,
                      right: 20.w,
                      top: 10.h,
                      bottom: 10.h,
                    ),
                    child: GestureDetector(
                      onTap: () async {
                        final prefs = await SharedPreferences.getInstance();
                        final token = prefs.getString('token') ?? '';
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SearchScreen(token: token),
                          ),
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
                              hintText:
                                  "Search cafes, bars, lounges, artists...",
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
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 7.h,
                                horizontal: 0,
                              ),
                              disabledBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Category Icons (from API) ────────────────────────────
                  _buildCategoryIcons(),

                  // ── Dynamic Nearby Check-In Card ────────────────────────
                  SizedBox(height: 15.h),
                  Padding(
                    padding: EdgeInsets.only(left: 9.w, right: 9.w),
                    child: _dynamicCheckInCard(),
                  ),

                  // ── Trending Now ────────────────────────────────────────
                  SizedBox(height: 15.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Divider(color: Colors.black, thickness: 0.5),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15.w),
                          child: Text(
                            "TRENDING NOW",
                            style: PopSemibol.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(color: Colors.black, thickness: 0.5),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 15.h),

                  // ── Trending cards — filtered by selected category ───────
                  Obx(() {
                    final socialController = Get.find<SocialController>();
                    final selectedCatId = controller.selectedCategoryId.value;

                    var list = socialController.socials.toList();

                    if (selectedCatId.isNotEmpty) {
                      list = list
                          .where((s) => s.categoryId == selectedCatId)
                          .toList();
                    }

                    if (socialController.isLoading.value) {
                      return SizedBox(
                        height: 450.h,
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (list.isEmpty) {
                      return SizedBox(
                        height: 450.h,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.storefront_outlined,
                                size: 48.sp,
                                color: Colors.black26,
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                selectedCatId.isNotEmpty
                                    ? 'No venues in this category'
                                    : 'No venues available',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return SizedBox(
                      height: 450.h,
                      child: PageView.builder(
                        controller: controller.pageController,
                        itemCount: list.length,
                        onPageChanged: controller.onPageChanged,
                        itemBuilder: (context, index) {
                          final social = list[index];
                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: Obx(() {
                              final coverUrl =
                                  socialController.socialCoverUrls[social.id] ??
                                  '';
                              return GestureDetector(
                                onTap: () {
                                  socialController.fetchSocialById(social.id);
                                  socialController.fetchActiveUsers(social.id);
                                  Get.toNamed(Routes.social, arguments: social);
                                },
                                child: _FlipCard(
                                  social: social,
                                  coverUrl: coverUrl,
                                  controller: controller,
                                ),
                              );
                            }),
                          );
                        },
                      ),
                    );
                  }),

                  SizedBox(height: 80.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Category Icons Section ───────────────────────────────────────────────
  Widget _buildCategoryIcons() {
    return Obx(() {
      final categories = controller.apiCategories;
      final isLoading = controller.isCategoriesLoading.value;
      final selectedCatId = controller.selectedCategoryId.value;

      // ── Loading skeleton ─────────────────────────────────────────
      if (isLoading) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (_) {
              return Column(
                children: [
                  Container(
                    width: 34.w,
                    height: 34.h,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Container(width: 36.w, height: 8.h, color: Colors.grey),
                ],
              );
            }),
          ),
        );
      }

      // ── Empty ─────────────────────────────────────────────────────
      if (categories.isEmpty) return const SizedBox.shrink();

      final bool allSelected = selectedCatId.isEmpty;

      // ── Reusable chip builder ──────────────────────────────────────
      Widget buildChip({
        required bool isSelected,
        required VoidCallback onTap,
        required Widget icon,
        required String label,
      }) {
        return GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 68.w,
            margin: EdgeInsets.symmetric(horizontal: 5.w),
            padding: EdgeInsets.symmetric(vertical: 6.h),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF2F5D62) : Colors.transparent,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF2F5D62)
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 34.w, height: 34.h, child: icon),
                SizedBox(height: 6.h),
                SizedBox(
                  width: 64.w,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2, // ✅ FIXED: 2 → 1
                    overflow: TextOverflow.ellipsis, // ✅ long name → ...
                    style: PopMedium.copyWith(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // ── "All" chip ──────────────────────────────────────
              buildChip(
                isSelected: allSelected,
                onTap: () {
                  if (!allSelected) controller.selectApiCategory('');
                },
                icon: Icon(
                  Icons.apps_rounded,
                  size: 26.sp,
                  color: allSelected ? Colors.white : Colors.black54,
                ),
                label: 'All',
              ),

              // ── One chip per category ───────────────────────────
              ...categories.map((category) {
                final isSelected = selectedCatId == category.id;
                return buildChip(
                  isSelected: isSelected,
                  onTap: () => controller.selectApiCategory(category.id),
                  icon: ClipRRect(
                    borderRadius: BorderRadius.circular(18.r),
                    child: Image.network(
                      category.iconUrl,
                      width: 28.w,
                      height: 28.w,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.category,
                        size: 24.sp,
                        color: isSelected ? Colors.white : Colors.black54,
                      ),
                    ),
                  ),
                  label: category.name,
                );
              }),
            ],
          ),
        ),
      );
    });
  }

  // ── AppBar ───────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 60.h,
      titleSpacing: 16.w,
      title: Obx(() {
        return Row(
          children: [
            Icon(
              Icons.location_on,
              color: const Color(0xFFABAAB3),
              size: 28.sp,
            ),
            SizedBox(width: 6.w),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    controller.cityName.value,
                    style: PopMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  GestureDetector(
                    onTap: () => debugPrint("Change Location"),
                    child: Row(
                      children: [
                        Text(
                          "Change",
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
              ),
            ),
          ],
        );
      }),
      actions: [
        Obx(() {
          final socialController = Get.find<SocialController>();
          final bool hasCheckedIn =
              socialController.activeCheckInSocialId.value.isNotEmpty;
          if (!hasCheckedIn) return const SizedBox();
          return GestureDetector(
            onTap: () => _showCheckoutDialog(context),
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
                    : const AssetImage("assets/image/profile_login.jpg"),
              );
            }),
          ),
        ),
      ],
    );
  }

  // ── Dynamic Nearby Check-In Card ─────────────────────────────────────────
  Widget _dynamicCheckInCard() {
    final socialController = Get.find<SocialController>();

    return Obx(() {
      final isLoading = socialController.isNearbyLoading.value;
      final list = socialController.nearbySocials;

      if (isLoading) {
        return Container(
          width: 357.w,
          height: 127.h,
          decoration: BoxDecoration(
            color: const Color(0xFFEEEDEF),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      if (list.isEmpty) {
        return Container(
          width: 357.w,
          height: 127.h,
          decoration: BoxDecoration(
            color: const Color(0xFFEEEDEF),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.storefront_outlined,
                  size: 28.sp,
                  color: Colors.black38,
                ),
                SizedBox(height: 6.h),
                Text(
                  'No nearby venues found',
                  style: TextStyle(fontSize: 11.sp, color: Colors.black45),
                ),
              ],
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 357.w,
            height: 127.h,
            child: PageView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) {
                final social = list[index];
                return GestureDetector(
                  onTap: () {
                    socialController.fetchSocialById(social.id);
                    socialController.fetchActiveUsers(social.id);
                    Get.toNamed(Routes.social, arguments: social);
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 2.w),
                    constraints: BoxConstraints(minHeight: 127.h),
                    padding: EdgeInsets.all(13.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEDEF),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 180.w,
                                child: Text(
                                  social.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: PopiBol.copyWith(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold,
                                    height: 1.3,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              SizedBox(
                                width: 180.w,
                                child: Text(
                                  social.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 9.sp,
                                    color: Colors.black45,
                                  ),
                                  SizedBox(width: 3.w),
                                  Flexible(
                                    child: Text(
                                      social.timings,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 8.sp,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              if (social.distanceKm != null)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.near_me,
                                      size: 9.sp,
                                      color: Colors.black45,
                                    ),
                                    SizedBox(width: 3.w),
                                    Text(
                                      social.formattedDistance,
                                      style: TextStyle(
                                        fontSize: 8.sp,
                                        color: Colors.black45,
                                      ),
                                    ),
                                  ],
                                ),
                              const Spacer(),
                              Obx(() {
                                final isCheckedIn = socialController
                                    .isCheckedInTo(social.id);
                                final isCheckingIn =
                                    socialController.isCheckingIn.value;
                                return GestureDetector(
                                  onTap: isCheckingIn
                                      ? null
                                      : () => socialController.handleCheckIn(
                                          social.id,
                                        ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 75.w,
                                    height: 25.h,
                                    decoration: BoxDecoration(
                                      color: isCheckedIn
                                          ? Colors.green
                                          : Colors.black,
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                    alignment: Alignment.center,
                                    child: isCheckingIn
                                        ? SizedBox(
                                            width: 10.w,
                                            height: 10.w,
                                            child:
                                                const CircularProgressIndicator(
                                                  strokeWidth: 1.5,
                                                  color: Colors.white,
                                                ),
                                          )
                                        : Text(
                                            isCheckedIn
                                                ? 'Check-Out'
                                                : 'Check-In',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 7.sp,
                                            ),
                                          ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Obx(() {
                          final url =
                              socialController.socialCoverUrls[social.id] ?? '';
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: url.isNotEmpty
                                ? Image.network(
                                    url,
                                    height: 102.h,
                                    width: 106.w,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _imageFallback(),
                                  )
                                : _imageFallback(),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (list.length > 1) ...[
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                list.length > 5 ? 5 : list.length,
                (i) => Container(
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  width: 5.w,
                  height: 5.w,
                  decoration: const BoxDecoration(
                    color: Colors.black26,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _imageFallback() {
    return Container(
      height: 102.h,
      width: 106.w,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(Icons.storefront, size: 28.sp, color: Colors.black45),
    );
  }

  // ── Checkout Confirmation Dialog ─────────────────────────────────────────
  void _showCheckoutDialog(BuildContext context) {
    final socialController = Get.find<SocialController>();
    final checkedInId = socialController.activeCheckInSocialId.value;

    if (checkedInId.isEmpty) {
      Get.snackbar(
        'Not Checked In',
        'You are not checked in to any venue.',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        final RxBool isLoading = false.obs;
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          elevation: 0,
          backgroundColor: Colors.white,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Are you sure you want to Check Out?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 30.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Obx(
                      () => SizedBox(
                        width: 100.w,
                        height: 45.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                          ),
                          onPressed: isLoading.value
                              ? null
                              : () async {
                                  isLoading.value = true;
                                  try {
                                    Navigator.of(
                                      context,
                                      rootNavigator: true,
                                    ).pop();
                                    await socialController.doCheckOut(
                                      checkedInId,
                                    );
                                  } catch (_) {}
                                  isLoading.value = false;
                                },
                          child: isLoading.value
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  "Yes",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18.sp,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    SizedBox(width: 20.w),
                    SizedBox(
                      width: 100.w,
                      height: 45.h,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.black, width: 1.5.w),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.r),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          "No",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 18.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Flip Card ────────────────────────────────────────────────────────────────
class _FlipCard extends StatefulWidget {
  final SocialModel social;
  final String coverUrl;
  final HomeController controller;

  const _FlipCard({
    required this.social,
    required this.coverUrl,
    required this.controller,
  });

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
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _flip() {
    if (!_isFlipped) {
      final sc = Get.find<SocialController>();
      sc.fetchSocialMeta(widget.social.id);
      sc.fetchActiveUsers(widget.social.id);
    }
    _isFlipped ? _animController.reverse() : _animController.forward();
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
                    child: _buildBack(),
                  ),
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
          widget.coverUrl.isNotEmpty
              ? Image.network(
                  widget.coverUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _imageFallback(),
                )
              : _imageFallback(),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, Colors.black.withOpacity(0.65)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            bottom: 16.h,
            left: 16.w,
            right: 16.w,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    widget.social.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people, color: Colors.white, size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        "Live Crowd",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() => Container(
    color: const Color(0xFFEEEDEF),
    child: Icon(Icons.storefront, size: 64.sp, color: Colors.black26),
  );

  Widget _buildBack() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25.r),
      child: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: liveCrowdCard(widget.social.id),
        ),
      ),
    );
  }
}