import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../Model/checked_in_user_model.dart';
import '../controllers/social_controller.dart';

class CheckedInUsersSheet extends StatefulWidget {
  final String socialId;

  const CheckedInUsersSheet({super.key, required this.socialId});

  /// Convenience: show as a draggable bottom sheet
  static Future<void> show(BuildContext context, {required String socialId}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CheckedInUsersSheet(socialId: socialId),
    );
  }

  @override
  State<CheckedInUsersSheet> createState() => _CheckedInUsersSheetState();
}

class _CheckedInUsersSheetState extends State<CheckedInUsersSheet> {
  final SocialController controller = Get.find<SocialController>();
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    controller.fetchCheckedInUsers(widget.socialId);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      controller.fetchMoreCheckedInUsers();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            children: [
              _buildHandle(),
              _buildTitle(),
              Expanded(child: _buildList(scrollController)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHandle() {
    return Container(
      margin: EdgeInsets.only(top: 12.h, bottom: 4.h),
      width: 40.w,
      height: 4.h,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(4.r),
      ),
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(() {
            final count = controller.checkedInUsers.length;
            return Text(
              'People Here ($count)',
              style: TextStyle(
                  fontSize: 17.sp, fontWeight: FontWeight.bold),
            );
          }),
          GestureDetector(
            onTap: () => controller.fetchCheckedInUsers(widget.socialId),
            child: Icon(Icons.refresh, size: 22.sp, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildList(ScrollController scrollController) {
    return Obx(() {
      if (controller.isCheckedInUsersLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final users = controller.checkedInUsers;

      if (users.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline, size: 48.sp, color: Colors.black26),
              SizedBox(height: 12.h),
              Text(
                'No one is here yet',
                style: TextStyle(fontSize: 15.sp, color: Colors.black45),
              ),
              SizedBox(height: 4.h),
              Text(
                'Be the first to check in!',
                style: TextStyle(fontSize: 13.sp, color: Colors.black38),
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        controller: scrollController,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        itemCount: users.length + (controller.isLoadingMoreUsers.value ? 1 : 0),
        separatorBuilder: (_, __) => Divider(height: 1.h, color: Colors.black),
        itemBuilder: (context, index) {
          if (index == users.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: const Center(child: CircularProgressIndicator()),
            );
          }
          return _UserTile(user: users[index]);
        },
      );
    });
  }
}

// ── User Tile ─────────────────────────────────────────────────────────
class _UserTile extends StatelessWidget {
  final CheckedInUser user;
  const _UserTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          // Avatar
          _buildAvatar(),
          SizedBox(width: 12.w),

          // Name + time
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                      fontSize: 14.sp, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Icon(Icons.access_time,
                        size: 11.sp, color: Colors.black38),
                    SizedBox(width: 3.w),
                    Text(
                      user.timeAgo,
                      style: TextStyle(
                          fontSize: 11.sp, color: Colors.black45),
                    ),
                    SizedBox(width: 8.w),
                    _GenderBadge(gender: user.gender),
                  ],
                ),
              ],
            ),
          ),

          // Connect button
          _ConnectButton(user: user),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final url = user.photoUrl;
    return CircleAvatar(
      radius: 24.r,
      backgroundColor: const Color(0xFFEEEDEF),
      backgroundImage: (url != null && url.isNotEmpty)
          ? NetworkImage(url)
          : null,
      child: (url == null || url.isEmpty)
          ? Text(
        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
        style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black54),
      )
          : null,
    );
  }
}

// ── Gender Badge ──────────────────────────────────────────────────────
class _GenderBadge extends StatelessWidget {
  final String gender;
  const _GenderBadge({required this.gender});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (gender.toLowerCase()) {
      case 'male':
        color = Colors.blue.shade100;
        label = '♂';
        break;
      case 'female':
        color = Colors.pink.shade100;
        label = '♀';
        break;
      default:
        color = Colors.purple.shade100;
        label = '⚧';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(label, style: TextStyle(fontSize: 10.sp)),
    );
  }
}

// ── Connect Button ────────────────────────────────────────────────────
class _ConnectButton extends StatelessWidget {
  final CheckedInUser user;
  const _ConnectButton({required this.user});

  @override
  Widget build(BuildContext context) {
    if (user.isConnected) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Text(
          'Connected',
          style: TextStyle(
              fontSize: 11.sp,
              color: Colors.green.shade700,
              fontWeight: FontWeight.w600),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        // TODO: wire your connect API here
        // e.g. Get.find<ConnectionController>().sendRequest(user.userId);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Text(
          'Connect',
          style: TextStyle(
              fontSize: 11.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}