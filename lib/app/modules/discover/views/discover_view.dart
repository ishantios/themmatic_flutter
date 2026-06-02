  import 'dart:convert';
  import 'dart:io';

  import 'package:flutter/material.dart';
  import 'package:flutter_screenutil/flutter_screenutil.dart';
  import 'package:get/get.dart';
  import 'package:image_picker/image_picker.dart';
  import 'package:http/http.dart' as http;

  import '../../../../Model/conversation_model.dart';
  import '../../../../core/constant/styles.dart';
  import '../../../../Model/active_user_model.dart';
  import '../../../../providers/auth_service.dart';
  import '../../../routes/app_pages.dart';
  import '../../chat/controllers/chat_controller.dart';
  import '../../chat/views/chat_messsge.dart';
  import '../../social/controllers/social_controller.dart';
  import '../controllers/discover_controller.dart';
  import 'custom_camera_screen.dart';
  import 'discover_filter_sheet.dart';

  // ─────────────────────────────────────────────────────────────────────────────
  // DiscoverView
  // ─────────────────────────────────────────────────────────────────────────────
  class DiscoverView extends GetView<DiscoverController> {
    const DiscoverView({super.key});

    // ── Dynamic AppBar ────────────────────────────────────────────────────────
    PreferredSizeWidget _buildAppBar(BuildContext context) {
      switch (controller.selectedIndex.value) {
        case 0:  return _discoverAppBar(context);
        case 1:  return _requestAppBar(context);
        case 2:  return _storiesAppBar(context);
        case 3:  return _matchesAppBar(context);
        default: return _discoverAppBar(context);
      }
    }

    // ── Shared: Add Stories button ────────────────────────────────────────────
    Widget _addStoriesButton(BuildContext context) {
      return GestureDetector(
        onTap: () => openCustomCamera(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, size: 24.sp),
            Text(
              "Add Stories",
              style: TextStyle(
                fontSize: 9.sp,
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
          ],
        ),
      );
    }

    // ── Camera → Upload ───────────────────────────────────────────────────────
    Future<void> _openCameraAndUpload(BuildContext context) async {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (image == null) return;

      _showUploadingDialog(context);

      final success = await _uploadStory(File(image.path));

      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();

      if (success) {
        Get.snackbar(
          'Uploaded!',
          'Your story has been posted successfully.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF2F5D62),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      } else {
        Get.snackbar(
          'Upload Failed',
          'Could not post your story. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.error_outline, color: Colors.white),
        );
      }
    }

    Future<bool> _uploadStory(File imageFile) async {
      try {
        final token = AuthService.to.token.value;
        final uri   = Uri.parse('https://api.tapclub.in/api/stories/upload');

        final request = http.MultipartRequest('POST', uri)
          ..headers['Authorization'] = 'Bearer $token'
          ..headers['Accept']        = 'application/json'
          ..files.add(
            await http.MultipartFile.fromPath('media', imageFile.path),
          );

        final streamed = await request.send().timeout(const Duration(seconds: 30));
        final response = await http.Response.fromStream(streamed);

        debugPrint('Story upload status: ${response.statusCode}');
        debugPrint('Story upload body:   ${response.body}');

        return response.statusCode == 200 || response.statusCode == 201;
      } catch (e) {
        debugPrint('Story upload error: $e');
        return false;
      }
    }

    void _showUploadingDialog(BuildContext context) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 28.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Color(0xFF2F5D62)),
                SizedBox(width: 20.w),
                Text(
                  'Uploading story...',
                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ── Tab 0: Discover AppBar ────────────────────────────────────────────────
    AppBar _discoverAppBar(BuildContext context) {
      return AppBar(
        leadingWidth: 56.w,
        titleSpacing: -20,
        backgroundColor: const Color(0xFFFFFFFF),
        title: Text('Smash & Sip', style: SemiPop),
        centerTitle: false,
        toolbarHeight: 56.h,
        leading: GestureDetector(
          onTap: () { Get.back(); Get.back(); },
          child: const Icon(Icons.arrow_back_ios),
        ),
        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => DiscoverFilterSheet.show(context),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.tune_rounded, size: 24.sp),
                    Text(
                      "Filter",
                      style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w400, color: Colors.black),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16.w),
              _addStoriesButton(context),
              SizedBox(width: 16.w),
              GestureDetector(
                onTap: () => showCheckoutDialog(context),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset("assets/image/check-out.png", width: 24.w, height: 24.h),
                    Text(
                      "01:30:59",
                      style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w600, color: Colors.black),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
            ],
          ),
        ],
      );
    }

    // ── Tab 1: Requests AppBar ────────────────────────────────────────────────
    AppBar _requestAppBar(BuildContext context) {
      return AppBar(
        leadingWidth: 56.w,
        titleSpacing: -20,
        backgroundColor: const Color(0xFFFFFFFF),
        title: Text('Requests', style: SemiPop),
        centerTitle: false,
        toolbarHeight: 56.h,
        leading: GestureDetector(
          onTap: () { Get.back(); Get.back(); },
          child: const Icon(Icons.arrow_back_ios),
        ),
        actions: [
          GestureDetector(
            onTap: () => showCheckoutDialog(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/image/check-out.png", width: 24.w, height: 24.h),
                Text("01:30:59", style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w600, color: Colors.black)),
              ],
            ),
          ),
          SizedBox(width: 10.w),
        ],
      );
    }

    // ── Tab 2: Stories AppBar ─────────────────────────────────────────────────
    AppBar _storiesAppBar(BuildContext context) {
      return AppBar(
        leadingWidth: 56.w,
        titleSpacing: -20,
        backgroundColor: const Color(0xFFFFFFFF),
        title: Text('Stories', style: SemiPop),
        centerTitle: false,
        toolbarHeight: 56.h,
        leading: GestureDetector(
          onTap: () { Get.back(); Get.back(); },
          child: const Icon(Icons.arrow_back_ios),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: _addStoriesButton(context),
          ),
          GestureDetector(
            onTap: () => showCheckoutDialog(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/image/check-out.png", width: 24.w, height: 24.h),
                Text("01:30:59", style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w600, color: Colors.black)),
              ],
            ),
          ),
          SizedBox(width: 10.w),
        ],
      );
    }

    // ── Tab 3: Matches AppBar ─────────────────────────────────────────────────
    AppBar _matchesAppBar(BuildContext context) {
      return AppBar(
        leadingWidth: 56.w,
        titleSpacing: -20,
        backgroundColor: const Color(0xFFFFFFFF),
        title: Text('Matches', style: SemiPop),
        centerTitle: false,
        toolbarHeight: 56.h,
        leading: GestureDetector(
          onTap: () { Get.back(); Get.back(); },
          child: const Icon(Icons.arrow_back_ios),
        ),
        actions: [
          GestureDetector(
            onTap: () => showCheckoutDialog(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/image/check-out.png", width: 24.w, height: 24.h),
                Text("01:30:59", style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.w600, color: Colors.black)),
              ],
            ),
          ),
          SizedBox(width: 10.w),
        ],
      );
    }

    // ── Build ─────────────────────────────────────────────────────────────────
    @override
    Widget build(BuildContext context) {
      return Obx(
            () => Scaffold(
          backgroundColor: const Color(0xFFFFFFFF),
          appBar: _buildAppBar(context),
          body: Column(
            children: [
              SizedBox(height: 10.h),

              // Tabs
              Obx(
                    () => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(controller.tabs.length, (index) {
                    bool isSelected = controller.selectedIndex.value == index;
                    return GestureDetector(
                      onTap: () => controller.changeTab(index),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 25.h,
                            width: 81.w,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF2F5D62)
                                  : Colors.transparent,
                            ),
                            child: Center(
                              child: Text(
                                controller.tabs[index],
                                style: PopBoldPo.copyWith(
                                  color: isSelected ? Colors.white : Colors.black,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Container(
                            width: 85.w,
                            height: 3.h,
                            color: isSelected
                                ? const Color(0xFF2F5D62)
                                : Colors.transparent,
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              SizedBox(height: 15.h),

              // Tab Content
              Expanded(
                child: Obx(() {
                  switch (controller.selectedIndex.value) {
                    case 0: return const DiscoverTab();
                    case 1: return requestTab(controller);
                    case 2: return storiesTab(controller);
                    case 3: return matchesTab(controller);
                    default: return const DiscoverTab();
                  }
                }),
              ),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      );
    }

    // ── Checkout Dialog ───────────────────────────────────────────────────────
    void showCheckoutDialog(BuildContext context) {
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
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
                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: Colors.black),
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
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
                            ),
                              onPressed: isLoading.value
                                  ? null
                                  : () async {
                                isLoading.value = true;
                                try {
                                  Navigator.of(context, rootNavigator: true).pop(); // close dialog
                                  await socialController.doCheckOut(checkedInId);
                                  // ✅ FIX: Navigate to bottom nav after successful checkout
                                  Get.offAllNamed(Routes.BottomNavView);
                                } catch (_) {}
                                isLoading.value = false;
                            },
                            child: isLoading.value
                                ? SizedBox(
                              width: 20.w,
                              height: 20.w,
                              child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                                : Text("Yes", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp)),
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
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: Text("No", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18.sp)),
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

  // ─────────────────────────────────────────────────────────────────────────────
  // IT'S A MATCH DIALOG
  // ─────────────────────────────────────────────────────────────────────────────
  void showMatchDialog(BuildContext context, ActiveUserModel matchedUser) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 36.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Match icon
              Container(
                width: 72.w,
                height: 72.w,
                decoration: BoxDecoration(
                  color: const Color(0xFF2F5D62).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.favorite_rounded, color: const Color(0xFF2F5D62), size: 38.sp),
              ),
              SizedBox(height: 18.h),

              Text(
                "It's a Match! 🎉",
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8.h),

              Text(
                "You and ${matchedUser.name} liked each other.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.black54,
                ),
              ),
              SizedBox(height: 24.h),

              // Profile avatar
              CircleAvatar(
                radius: 44.r,
                backgroundColor: Colors.grey.shade200,
                backgroundImage: matchedUser.photo.isNotEmpty &&
                    matchedUser.photo.startsWith('http')
                    ? NetworkImage(matchedUser.photo)
                    : null,
                child: matchedUser.photo.isEmpty || !matchedUser.photo.startsWith('http')
                    ? Text(
                  matchedUser.name.isNotEmpty
                      ? matchedUser.name[0].toUpperCase()
                      : '?',
                  style: TextStyle(fontSize: 32.sp, color: Colors.black38),
                )
                    : null,
              ),
              SizedBox(height: 8.h),
              Text(
                matchedUser.name,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              if (matchedUser.profession.isNotEmpty) ...[
                SizedBox(height: 2.h),
                Text(
                  matchedUser.profession,
                  style: TextStyle(fontSize: 12.sp, color: Colors.black45),
                ),
              ],

              SizedBox(height: 28.h),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF2F5D62), width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                      ),
                      onPressed: () => Get.back(),
                      child: Text(
                        "Keep Swiping",
                        style: TextStyle(color: const Color(0xFF2F5D62), fontSize: 13.sp, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F5D62),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                      ),
                      onPressed: () async {
                        Get.back(); // dialog close karo

                        // 1. Conversation create/fetch karo
                        final chatController = Get.find<ChatController>();
                        final token = AuthService.to.token.value;

                        // API call — conversation start karo
                        final uri = Uri.parse('https://api.tapclub.in/api/v1/messages/conversations');
                        final response = await http.post(
                          uri,
                          headers: {
                            'Content-Type': 'application/json',
                            'Authorization': 'Bearer $token',
                          },
                          body: jsonEncode({'participantId': matchedUser.id}),
                        );

                        if (response.statusCode == 200 || response.statusCode == 201) {
                          final data = jsonDecode(response.body);
                          final convo = ConversationModel.fromJson(
                            data['data'] ?? data,
                          );
                          chatController.openConversation(convo);
                          Get.to(() => ChatDetailView());
                        } else {
                          Get.snackbar(
                            'Error',
                            'Could not start conversation. Please try again.',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.redAccent,
                            colorText: Colors.white,
                          );
                        }
                      },
                      child: Text(
                        "Say Hello 👋",
                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // DISCOVER TAB
  // ─────────────────────────────────────────────────────────────────────────────
  class DiscoverTab extends StatefulWidget {
    const DiscoverTab({Key? key}) : super(key: key);

    @override
    State<DiscoverTab> createState() => _DiscoverTabState();
  }

  class _DiscoverTabState extends State<DiscoverTab>
      with SingleTickerProviderStateMixin {
    final DiscoverController _controller = Get.find<DiscoverController>();

    int _currentIndex = 0;
    Offset _dragOffset = Offset.zero;
    double _dragAngle  = 0.0;
    bool   _isAnimating = false;

    AnimationController? _flyController;
    Animation<Offset>?   _flyAnimation;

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
          final users = _controller.activeUsers;
          setState(() {
            _currentIndex =
                (_currentIndex + 1) % (users.isEmpty ? 1 : users.length);
            _dragOffset  = Offset.zero;
            _dragAngle   = 0.0;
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
        _dragAngle   = (_dragOffset.dx / 300) * 15 * (3.14159 / 180);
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
          _dragAngle  = 0.0;
        });
      }
    }

    // ── Core fly-out: triggers animation AND calls swipe API ──────────────────
    void _flyOut({required bool toRight}) {
      if (_flyController == null || !mounted) return;
      if (_isAnimating) return;

      final users = _controller.activeUsers;
      if (users.isEmpty) return;

      final int safeIndex = _currentIndex.clamp(0, users.length - 1);
      final ActiveUserModel user = users[safeIndex];

      _isAnimating = true;

      final sw  = MediaQuery.of(context).size.width;
      final end = toRight
          ? Offset(sw * 1.6, _dragOffset.dy - 60)
          : Offset(-sw * 1.6, _dragOffset.dy - 60);

      _flyAnimation = Tween<Offset>(begin: _dragOffset, end: end).animate(
        CurvedAnimation(parent: _flyController!, curve: Curves.easeOut),
      );
      _flyController!.addListener(_onFlyTick);
      _flyController!.forward();

      // ── Call swipe API in parallel with the fly animation ─────────────────
      if (toRight) {
        _controller.swipeRight(user).then((isMatch) {
          if (isMatch && mounted) {
            // Small delay so the card finishes flying before dialog pops up
            Future.delayed(const Duration(milliseconds: 350), () {
              if (mounted) showMatchDialog(context, user);
            });
          }
        });
      } else {
        _controller.swipeLeft(user);
      }
    }

    void _onFlyTick() {
      if (!mounted || _flyAnimation == null) return;
      setState(() {
        _dragOffset = _flyAnimation!.value;
        _dragAngle  = (_dragOffset.dx / 300) * 15 * (3.14159 / 180);
      });
    }

    Widget _buildCardPhoto(ActiveUserModel user) {
      final url = user.photo;
      if (url.isNotEmpty && url.startsWith('http')) {
        return Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholderPhoto(user.name),
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return Container(
              color: Colors.grey.shade100,
              child: const Center(
                child: CircularProgressIndicator(color: Color(0xFF2F5D62)),
              ),
            );
          },
        );
      }
      return _placeholderPhoto(user.name);
    }

    Widget _placeholderPhoto(String name) {
      return Container(
        color: const Color(0xFFEEEDEF),
        child: Center(
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: TextStyle(fontSize: 64.sp, fontWeight: FontWeight.bold, color: Colors.black38),
          ),
        ),
      );
    }

    @override
    Widget build(BuildContext context) {
      return Obx(() {
        if (_controller.isLoadingUsers.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2F5D62)));
        }

        if (_controller.errorMessage.value.isNotEmpty &&
            _controller.activeUsers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off_rounded, size: 48.sp, color: Colors.black26),
                SizedBox(height: 12.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32.w),
                  child: Text(
                    _controller.errorMessage.value,
                    style: TextStyle(fontSize: 14.sp, color: Colors.black45),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 16.h),
                GestureDetector(
                  onTap: () => _controller.fetchActiveUsers(),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2F5D62),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text('Retry', style: TextStyle(color: Colors.white, fontSize: 14.sp)),
                  ),
                ),
              ],
            ),
          );
        }

        final users = _controller.activeUsers;
        if (users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 64.sp, color: Colors.black26),
                SizedBox(height: 12.h),
                Text('No one here yet', style: TextStyle(fontSize: 16.sp, color: Colors.black45)),
                SizedBox(height: 4.h),
                Text('Check back soon!', style: TextStyle(fontSize: 13.sp, color: Colors.black38)),
              ],
            ),
          );
        }

        if (_currentIndex >= users.length) _currentIndex = 0;

        final profile     = users[_currentIndex];
        final nextProfile = users[(_currentIndex + 1) % users.length];

        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 0.h),
              ClipRect(
                child: SizedBox(
                  width: double.infinity,
                  height: 540.h,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      // BACK CARD 2
                      Positioned(
                        top: 4.h,
                        child: Container(
                          width: 303.w,
                          height: 461.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2F5D62).withOpacity(0.37),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                        ),
                      ),

                      // BACK CARD 1 (next user)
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
                                _buildCardPhoto(nextProfile),
                                ColoredBox(color: Colors.black.withOpacity(0.30)),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // FRONT CARD (current user)
                      Positioned(
                        top: 20.h,
                        child: GestureDetector(
                          onPanUpdate: _onPanUpdate,
                          onPanEnd:    _onPanEnd,
                          child: Transform.translate(
                            offset: _dragOffset,
                            child: Transform.rotate(
                              angle: _dragAngle,
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(20.r),
                                    child: SizedBox(
                                      width: 343.w,
                                      height: 445.h,
                                      child: _buildCardPhoto(profile),
                                    ),
                                  ),

                                  // ── LIKE label ────────────────────────────
                                  Positioned(
                                    top: 32.h,
                                    left: 20.w,
                                    child: Opacity(
                                      opacity: _likeOpacity,
                                      child: Transform.rotate(
                                        angle: -0.35,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.green, width: 3),
                                            borderRadius: BorderRadius.circular(8.r),
                                          ),
                                          child: Text(
                                            'KNOCK',
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 22.sp,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // ── NOPE label ────────────────────────────
                                  Positioned(
                                    top: 32.h,
                                    right: 20.w,
                                    child: Opacity(
                                      opacity: _nopeOpacity,
                                      child: Transform.rotate(
                                        angle: 0.35,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.red, width: 3),
                                            borderRadius: BorderRadius.circular(8.r),
                                          ),
                                          child: Text(
                                            'NOPE',
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontSize: 22.sp,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // ── Info card ─────────────────────────────
                                  Positioned(
                                    bottom: -45.h,
                                    child: Stack(
                                      children: [
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () => Get.toNamed(
                                            Routes.otherProfile,
                                            arguments: profile,
                                          ),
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
                                                      Flexible(
                                                        child: Text(
                                                          profile.name,
                                                          style: SemiPop,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                      if (profile.age > 0) ...[
                                                        SizedBox(width: 5.w),
                                                        Text("- ${profile.age}", style: SemiPop),
                                                      ],
                                                    ],
                                                  ),
                                                  if (profile.profession.isNotEmpty) ...[
                                                    SizedBox(height: 4.h),
                                                    Text(profile.profession, style: ExLight),
                                                  ],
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
                                              arguments: profile,
                                            ),
                                            child: Icon(Icons.keyboard_arrow_up, size: 40.sp),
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

              // ── Bottom action buttons ─────────────────────────────────────
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 36.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Share button
                    _circleBtn("assets/image/share.png"),

                    // Knock (right swipe) button
                    Obx(
                          () => GestureDetector(
                        onTap: _controller.isSwipeLoading.value
                            ? null
                            : () => _flyOut(toRight: true),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 119.w,
                          height: 32.h,
                          decoration: BoxDecoration(
                            color: _controller.isSwipeLoading.value
                                ? const Color(0xFF2F5D62).withOpacity(0.5)
                                : const Color(0xFF2F5D62),
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                spreadRadius: 2,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: _controller.isSwipeLoading.value
                                ? SizedBox(
                              width: 16.w,
                              height: 16.w,
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : Text(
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
                    ),

                    // Light button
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
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // CIRCLE BUTTON
  // ─────────────────────────────────────────────────────────────────────────────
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
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: const Color(0xFF3C006B).withOpacity(0.25),
            blurRadius: 4,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Center(
        child: Image.asset(asset, width: 16.w, height: 16.h, fit: BoxFit.contain),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // REQUEST TAB
  // ─────────────────────────────────────────────────────────────────────────────
  Widget requestTab(DiscoverController controller) {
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
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(30.r),
            ),
            child: Row(
              children: [
                CircleAvatar(radius: 22.r, backgroundImage: AssetImage(match.image)),
                SizedBox(width: 12.w),
                Expanded(child: Text(match.name, style: PopMed)),
                Container(
                  width: 20.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFDF2D30), width: 1.5.w),
                  ),
                  child: Center(child: Icon(Icons.close, size: 18.sp, color: const Color(0xFFDF2D30))),
                ),
                SizedBox(width: 8.w),
                Container(
                  width: 20.w,
                  height: 20.h,
                  decoration: const BoxDecoration(color: Color(0xFF2F5D62), shape: BoxShape.circle),
                  child: Center(child: Icon(Icons.check, size: 18.sp, color: Colors.white)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // STORIES TAB
  // ─────────────────────────────────────────────────────────────────────────────
  Widget storiesTab(DiscoverController controller) {
    return SizedBox(
      width: double.infinity,
      height: 400.h,
      child: Stack(
        children: [
          Image.asset(
            "assets/image/person_pic.jpg",
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            top: 15.h,
            right: 15.w,
            child: GestureDetector(
              onTap: () {},
              child: Icon(Icons.photo, color: Colors.white, size: 24.sp),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: 600.w,
              height: 175.h,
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
                    child: Row(
                      children: [
                        Icon(Icons.location_on, color: Colors.deepPurple.shade900, size: 18.sp),
                        Text("5Km away ", style: PopReGu),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // MATCHES TAB
  // ─────────────────────────────────────────────────────────────────────────────
  Widget matchesTab(DiscoverController controller) {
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
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(radius: 22.r, backgroundImage: AssetImage(match.image)),
                      SizedBox(width: 12.w),
                      Expanded(child: Text(match.name, style: PopMed)),
                      SizedBox(
                        width: 20.w,
                        height: 20.h,
                        child: Center(
                          child: Image.asset("assets/image/match_chat.png", width: 24.w, height: 24.h),
                        ),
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