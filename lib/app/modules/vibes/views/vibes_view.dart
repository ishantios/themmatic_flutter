import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/vibes_controller.dart';

// ─────────────────────────────────────────────
//  VibesView – main scaffold
// ─────────────────────────────────────────────
class VibesView extends GetView<VibesController> {
  const VibesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                    style:
                    TextStyle(color: Colors.grey, fontSize: 15.sp)),
              ],
            ),
          );
        }

        return _StoryBubbleList(
          users: users,
          currentUserId: controller.currentUserId,
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────
//  Horizontal story bubbles
// ─────────────────────────────────────────────
class _StoryBubbleList extends StatelessWidget {
  final List<ApiUserStories> users;
  final String currentUserId;

  const _StoryBubbleList({
    required this.users,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      itemCount: users.length,
      itemBuilder: (_, i) {
        final user = users[i];
        final isMe = user.userId == currentUserId;

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              PageRouteBuilder(
                opaque: false,
                pageBuilder: (_, __, ___) => _FullScreenStoryViewer(
                  users: users,
                  initialUserIndex: i,
                  currentUserId: currentUserId,
                ),
                transitionsBuilder: (_, anim, __, child) =>
                    FadeTransition(opacity: anim, child: child),
              ),
            );
          },
          child: Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isMe
                          ? [
                        const Color(0xFF9C27B0),
                        const Color(0xFF43116A),
                      ]
                          : [
                        const Color(0xFF43116A),
                        const Color(0xFFE040FB),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: CircleAvatar(
                      radius: 30.r,
                      backgroundImage: user.profilePic != null &&
                          user.profilePic!.isNotEmpty
                          ? NetworkImage(user.profilePic!) as ImageProvider
                          : const AssetImage(
                          "assets/image/profile_login.jpg"),
                    ),
                  ),
                ),
                SizedBox(height: 5.h),
                SizedBox(
                  width: 64.w,
                  child: Text(
                    isMe ? 'Your Story' : user.name.split(' ').first,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: isMe
                          ? const Color(0xFF43116A)
                          : Colors.black87,
                      fontWeight:
                      isMe ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  Full-screen story viewer
// ─────────────────────────────────────────────
class _FullScreenStoryViewer extends StatefulWidget {
  final List<ApiUserStories> users;
  final int initialUserIndex;
  final String currentUserId;

  const _FullScreenStoryViewer({
    required this.users,
    required this.initialUserIndex,
    required this.currentUserId,
  });

  @override
  State<_FullScreenStoryViewer> createState() =>
      _FullScreenStoryViewerState();
}

class _FullScreenStoryViewerState extends State<_FullScreenStoryViewer>
    with SingleTickerProviderStateMixin {
  late int _userIndex;
  int _storyIndex = 0;

  late AnimationController _progressController;
  static const Duration _imageDuration = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _userIndex = widget.initialUserIndex;

    _progressController = AnimationController(
      vsync: this,
      duration: _imageDuration,
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) _nextStory();
    });

    _startProgress();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _progressController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  ApiUserStories get _currentUser => widget.users[_userIndex];
  ApiStory get _currentStory => _currentUser.stories[_storyIndex];

  bool get _isMyStory => _currentUser.userId == widget.currentUserId;

  void _startProgress({Duration? duration}) {
    _progressController.duration = duration ?? _imageDuration;
    _progressController
      ..reset()
      ..forward();
  }

  void _setVideoDuration(Duration d) {
    if (mounted) _startProgress(duration: d);
  }

  void _nextStory() {
    final stories = _currentUser.stories;
    if (_storyIndex < stories.length - 1) {
      setState(() => _storyIndex++);
      _startProgress();
    } else {
      if (_userIndex < widget.users.length - 1) {
        setState(() {
          _userIndex++;
          _storyIndex = 0;
        });
        _startProgress();
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  void _prevStory() {
    if (_storyIndex > 0) {
      setState(() => _storyIndex--);
      _startProgress();
    } else if (_userIndex > 0) {
      setState(() {
        _userIndex--;
        _storyIndex = widget.users[_userIndex].stories.length - 1;
      });
      _startProgress();
    }
  }

  void _onTapDown(TapDownDetails details) {
    final sw = MediaQuery.of(context).size.width;
    if (details.globalPosition.dx < sw / 2) {
      _prevStory();
    } else {
      _nextStory();
    }
  }

  void _onLongPressStart(LongPressStartDetails _) =>
      _progressController.stop();
  void _onLongPressEnd(LongPressEndDetails _) =>
      _progressController.forward();

  // ── 3-dot bottom sheet menu ──────────────────────────────────
  void _showOptionsMenu() {
    _progressController.stop();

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
            // drag handle
            Container(
              margin: EdgeInsets.only(top: 10.h, bottom: 8.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Delete story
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
                Navigator.pop(context); // close sheet
                _confirmDelete();
              },
            ),
            // Cancel
            ListTile(
              leading:
              const Icon(Icons.close, color: Colors.white54),
              title: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 15.sp,
                ),
              ),
              onTap: () {
                Navigator.pop(context); // close sheet
              },
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    ).whenComplete(() {
      // resume progress when sheet closes (unless delete is in progress)
      if (mounted && !_progressController.isAnimating) {
        _progressController.forward();
      }
    });
  }

  // ── Delete confirmation dialog ───────────────────────────────
  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Story?',
          style: TextStyle(color: Colors.white, fontSize: 16.sp),
        ),
        content: Text(
          'This story will be permanently removed.',
          style: TextStyle(color: Colors.white60, fontSize: 13.sp),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              _progressController.forward(); // resume
            },
            child: Text('Cancel',
                style:
                TextStyle(color: Colors.white60, fontSize: 13.sp)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // close dialog
              final storyId = _currentStory.storyId;
              Navigator.of(context).pop(); // close viewer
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
    final user = _currentUser;
    final story = _currentStory;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Media ────────────────────────────────────────
          _StoryMedia(
            key: ValueKey('${_userIndex}_${_storyIndex}'),
            story: story,
            onVideoDuration: _setVideoDuration,
          ),

          // ── 2. Tap zones (BELOW all UI, above media only) ──
          // This ensures buttons above are always tappable
          GestureDetector(
            onTapDown: _onTapDown,
            onLongPressStart: _onLongPressStart,
            onLongPressEnd: _onLongPressEnd,
            child: const ColoredBox(
              color: Colors.transparent,
              child: SizedBox.expand(),
            ),
          ),

          // ── 3. Dark gradient top ────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            height: 120,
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

          // ── 4. Dark gradient bottom ─────────────────────────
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

          // ── 5. Progress bars ────────────────────────────────
          Positioned(
            top: 48.h, left: 10.w, right: 10.w,
            child: Row(
              children: List.generate(user.stories.length, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2.w),
                    child: _ProgressBar(
                      filled: i < _storyIndex,
                      active: i == _storyIndex,
                      controller: _progressController,
                    ),
                  ),
                );
              }),
            ),
          ),

          // ── 6. User info + 3-dot button (topmost layer) ────
          Positioned(
            top: 58.h, left: 12.w, right: 12.w,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 19.r,
                  backgroundImage: user.profilePic != null &&
                      user.profilePic!.isNotEmpty
                      ? NetworkImage(user.profilePic!) as ImageProvider
                      : const AssetImage(
                      "assets/image/profile_login.jpg"),
                ),
                SizedBox(width: 8.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isMyStory ? 'Your Story' : user.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _timeAgo(story.createdAt),
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                // ── 3-dot vertical menu (my stories only) ────
                if (_isMyStory)
                  GestureDetector(
                    onTap: _showOptionsMenu,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.all(8.r),
                      child: Icon(
                        Icons.more_vert,
                        color: Colors.white,
                        size: 24.sp,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── 7. Bottom caption + badge ───────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: 20.w, vertical: 20.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (story.caption != null &&
                        story.caption!.isNotEmpty)
                      Expanded(
                        child: Text(story.caption!,
                            style: MediumPopiMedi),
                      )
                    else
                      const Spacer(),
                    _MediaBadge(type: story.mediaType),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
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
  final void Function(Duration)? onVideoDuration;

  const _StoryMedia({
    super.key,
    required this.story,
    this.onVideoDuration,
  });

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
    widget.onVideoDuration?.call(_videoCtrl!.value.duration);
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
//  Animated progress bar segment
// ─────────────────────────────────────────────
class _ProgressBar extends StatelessWidget {
  final bool filled;
  final bool active;
  final AnimationController controller;

  const _ProgressBar({
    required this.filled,
    required this.active,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 2.5.h,
        child: filled
            ? const LinearProgressIndicator(
          value: 1,
          color: Colors.white,
          backgroundColor: Colors.white38,
        )
            : active
            ? AnimatedBuilder(
          animation: controller,
          builder: (_, __) => LinearProgressIndicator(
            value: controller.value,
            color: Colors.white,
            backgroundColor: Colors.white38,
          ),
        )
            : const LinearProgressIndicator(
          value: 0,
          color: Colors.white,
          backgroundColor: Colors.white38,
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