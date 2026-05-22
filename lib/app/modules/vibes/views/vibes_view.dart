import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../social/controllers/social_controller.dart';
import '../controllers/vibes_controller.dart';

// ─────────────────────────────────────────────
//  VibesView – main scaffold
// ─────────────────────────────────────────────
class VibesView extends GetView<VibesController> {
  const VibesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 60.h,
        automaticallyImplyLeading: false,
        titleSpacing: 16.w,
        title: Row(
          children: [
            Icon(Icons.location_on,
                color: const Color(0XFFABAAB3), size: 28.sp),
            SizedBox(width: 6.w),
            Flexible(
              child: Obx(() {
                final homeController = Get.find<HomeController>();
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
                      onTap: () => print("Change Location"),
                      child: Row(
                        children: [
                          Text(
                            "Change ",
                            style: PopMdm.copyWith(
                              fontSize: 12.sp,
                              color: Colors.grey,
                            ),
                          ),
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
          Obx(() {
            final socialController = Get.find<SocialController>();

            // ✅ If user checked-in anywhere
            final bool hasCheckedIn =
                socialController.activeCheckInSocialId.value.isNotEmpty;

            // ❌ Hide icon if not checked-in
            if (!hasCheckedIn) {
              return const SizedBox();
            }

            // ✅ Show icon if checked-in
            return GestureDetector(
              onTap: () async {
                final socialId =
                    socialController.activeCheckInSocialId.value;

                if (socialId.isNotEmpty) {
                  await socialController.doCheckOut(socialId);
                }
              },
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
                      : const AssetImage(
                      "assets/image/profile_login.jpg"),
                );
              }),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF43116A)),
          );
        }

        if (controller.errorMsg.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off_rounded,
                    size: 48.sp, color: Colors.grey),
                SizedBox(height: 12.h),
                Text(controller.errorMsg.value,
                    style: TextStyle(color: Colors.grey, fontSize: 14.sp)),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: controller.refresh,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF43116A)),
                  child: const Text('Retry',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        }

        final users = controller.usersWithStories;

        if (users.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_stories_outlined,
                    size: 56.sp, color: Colors.grey.shade300),
                SizedBox(height: 12.h),
                Text('No stories yet',
                    style: TextStyle(color: Colors.grey, fontSize: 15.sp)),
              ],
            ),
          );
        }

        // Sabhi stories ko flat list mein convert karo
        final flatList = <_FlatStory>[];
        for (int u = 0; u < users.length; u++) {
          for (int s = 0; s < users[u].stories.length; s++) {
            flatList.add(_FlatStory(userIndex: u, storyIndex: s));
          }
        }

        return _ReelStoryViewer(
          users: users,
          flatList: flatList,
          initialPage: 0,
          currentUserId: controller.currentUserId,
          isEmbedded: true,
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────
//  Helper: flat story entry
// ─────────────────────────────────────────────
class _FlatStory {
  final int userIndex;
  final int storyIndex;
  const _FlatStory({required this.userIndex, required this.storyIndex});
}

// ─────────────────────────────────────────────
//  Reel-style vertical story viewer
// ─────────────────────────────────────────────
class _ReelStoryViewer extends StatefulWidget {
  final List<ApiUserStories> users;
  final List<_FlatStory> flatList;
  final int initialPage;
  final String currentUserId;
  final bool isEmbedded;

  const _ReelStoryViewer({
    required this.users,
    required this.flatList,
    required this.initialPage,
    required this.currentUserId,
    this.isEmbedded = false,
  });

  @override
  State<_ReelStoryViewer> createState() => _ReelStoryViewerState();
}

class _ReelStoryViewerState extends State<_ReelStoryViewer> {
  late PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageController = PageController(initialPage: widget.initialPage);
    if (!widget.isEmbedded) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    if (!widget.isEmbedded) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
  }

  @override
  Widget build(BuildContext context) {
    final pageView = PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: widget.flatList.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (_, index) {
        final flat = widget.flatList[index];
        final user = widget.users[flat.userIndex];
        final story = user.stories[flat.storyIndex];

        return _ReelStoryPage(
          key: ValueKey('${flat.userIndex}_${flat.storyIndex}'),
          user: user,
          story: story,
          isMyStory: user.userId == widget.currentUserId,
          showClose: !widget.isEmbedded,
          onClose: widget.isEmbedded
              ? () {}
              : () => Navigator.of(context).pop(),
        );
      },
    );

    if (widget.isEmbedded) return pageView;

    return Scaffold(
      backgroundColor: Colors.black,
      body: pageView,
    );
  }
}

// ─────────────────────────────────────────────
//  Single reel page — NO auto-advance
//  Story tab pe rukegi jab tak user swipe na kare
// ─────────────────────────────────────────────
class _ReelStoryPage extends StatelessWidget {
  final ApiUserStories user;
  final ApiStory story;
  final bool isMyStory;
  final bool showClose;
  final VoidCallback onClose;

  const _ReelStoryPage({
    super.key,
    required this.user,
    required this.story,
    required this.isMyStory,
    required this.onClose,
    this.showClose = false,
  });

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 10.h, bottom: 8.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: Colors.redAccent),
              title: Text(
                'Delete Story',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.close, color: Colors.white54),
              title: Text('Cancel',
                  style: TextStyle(color: Colors.white54, fontSize: 15.sp)),
              onTap: () => Navigator.pop(context),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Story?',
            style: TextStyle(color: Colors.white, fontSize: 16.sp)),
        content: Text(
          'This story will be permanently removed.',
          style: TextStyle(color: Colors.white60, fontSize: 13.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: Colors.white60, fontSize: 13.sp)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final storyId = story.storyId;
              onClose();
              await Get.find<VibesController>().deleteStory(storyId);
            },
            child: Text(
              'Delete',
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── 1. Media ──────────────────────────────────────────
        _StoryMedia(story: story),

        // ── 2. Top gradient ───────────────────────────────────
        Positioned(
          top: 0, left: 0, right: 0,
          height: 140,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        // ── 3. Bottom gradient ────────────────────────────────
        Positioned(
          bottom: 0, left: 0, right: 0,
          height: 200,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.75),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        // ── 4. User info + optional close + 3-dot ─────────────
        Positioned(
          top: 12.h, left: 12.w, right: 12.w,
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 19.r,
                  backgroundImage: user.profilePic != null &&
                      user.profilePic!.isNotEmpty
                      ? NetworkImage(user.profilePic!) as ImageProvider
                      : const AssetImage("assets/image/profile_login.jpg"),
                ),
                SizedBox(width: 8.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isMyStory ? 'Your Story' : user.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _timeAgo(story.createdAt),
                      style:
                      TextStyle(color: Colors.white70, fontSize: 11.sp),
                    ),
                  ],
                ),
                const Spacer(),
                if (showClose)
                  GestureDetector(
                    onTap: onClose,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.all(8.r),
                      child: Icon(Icons.close,
                          color: Colors.white, size: 22.sp),
                    ),
                  ),
                if (isMyStory)
                  GestureDetector(
                    onTap: () => _showOptionsMenu(context),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.all(8.r),
                      child: Icon(Icons.more_vert,
                          color: Colors.white, size: 24.sp),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // ── 5. Bottom caption + badge ─────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (story.caption != null && story.caption!.isNotEmpty)
              Expanded(
                child: Text(
                  story.caption!,
                  style: MediumPopiMedi,
                ),
              )
            else
              const Spacer(),

            Padding(
              padding: EdgeInsets.only(bottom: 50.h),
              child: _MediaBadge(type: story.mediaType),
            ),
          ],
        ),
      ],
    );
  }

  String _timeAgo(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '';
    }
  }
}

// ─────────────────────────────────────────────
//  Story media widget
// ─────────────────────────────────────────────
class _StoryMedia extends StatefulWidget {
  final ApiStory story;

  const _StoryMedia({super.key, required this.story});

  @override
  State<_StoryMedia> createState() => _StoryMediaState();
}

class _StoryMediaState extends State<_StoryMedia> {
  VideoPlayerController? _videoCtrl;
  bool _videoReady = false;

  @override
  void initState() {
    super.initState();
    if (widget.story.mediaType == 'video') {
      _initVideo();
    }
  }

  Future<void> _initVideo() async {
    _videoCtrl = VideoPlayerController.networkUrl(
      Uri.parse(widget.story.mediaUrl),
    );
    await _videoCtrl!.initialize();
    _videoCtrl!.setLooping(true);
    _videoCtrl!.play();
    if (mounted) setState(() => _videoReady = true);
  }

  @override
  void dispose() {
    _videoCtrl?.pause();
    _videoCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.story.mediaType == 'video') {
      if (!_videoReady || _videoCtrl == null) {
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      }
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _videoCtrl!.value.size.width,
            height: _videoCtrl!.value.size.height,
            child: VideoPlayer(_videoCtrl!),
          ),
        ),
      );
    }

    return Image.network(
      widget.story.mediaUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : const Center(
          child: CircularProgressIndicator(color: Colors.white)),
      errorBuilder: (_, __, ___) => Container(
        color: Colors.black,
        child: Center(
          child: Icon(Icons.broken_image,
              color: Colors.white54, size: 48.sp),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Media type badge
// ─────────────────────────────────────────────
  class _MediaBadge extends StatelessWidget {
    final String type;
    const _MediaBadge({required this.type});

    @override
    Widget build(BuildContext context) {
      final isVideo = type == 'video';
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isVideo
                  ? Icons.play_circle_outline
                  : Icons.photo_camera_outlined,
              color: Colors.white,
              size: 14.sp,
            ),
            SizedBox(width: 4.w),
            Text(
              isVideo ? "Video" : "Photo",
              style: TextStyle(
                color: Colors.white,
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
  }