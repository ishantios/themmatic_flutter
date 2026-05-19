import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../../../Model/conversation_model.dart';
import '../../../../core/constant/styles.dart';
import '../../../../providers/auth_service.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/chat_controller.dart';
import '../views/chat_messsge.dart';

class ChatView extends GetView<ChatController> {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E4A52),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Header ───────────────────────────────────────────
            Padding(
              padding:
              EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48.w,
                    height: 48.h,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/image/Search.png',
                        width: 22.w,
                        height: 22.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Text(
                    "Home",
                    style: PopSemiBol.copyWith(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.toNamed(Routes.profile),
                    child: Obx(() {
                      final profile = Get.find<ProfileController>();
                      final url = profile.photoUrl.value;
                      final localFile = profile.profilePhoto.value;
                      return CircleAvatar(
                        radius: 23.r,
                        backgroundImage: url.isNotEmpty
                            ? NetworkImage(url) as ImageProvider
                            : localFile != null
                            ? FileImage(localFile) as ImageProvider
                            : const AssetImage(
                            "assets/image/profile_login.jpg"),
                      );
                    }),
                  ),
                ],
              ),
            ),

            SizedBox(height: 8.h),

            // ── Body ─────────────────────────────────────────────
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.vertical(top: Radius.circular(28.r)),
                ),
                child: Column(
                  children: [
                    // Drag handle
                    Container(
                      margin:
                      EdgeInsets.only(top: 12.h, bottom: 4.h),
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),

                    Expanded(
                      child: Obx(() {
                        // ── Loading ─────────────────────────────
                        if (controller.isLoading.value) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        // ── Error ───────────────────────────────
                        if (controller.errorMessage.value.isNotEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.wifi_off_rounded,
                                    size: 48.sp,
                                    color: Colors.grey.shade400),
                                SizedBox(height: 12.h),
                                Text(
                                  controller.errorMessage.value,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 14.sp),
                                ),
                                SizedBox(height: 16.h),
                                ElevatedButton(
                                  onPressed:
                                  controller.fetchConversations,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                    const Color(0xFF2E4A52),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(
                                            12.r)),
                                  ),
                                  child: Text('Retry',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14.sp)),
                                ),
                              ],
                            ),
                          );
                        }

                        // ── Empty State ─────────────────────────
                        if (controller.conversations.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.chat_bubble_outline_rounded,
                                    size: 64.sp,
                                    color: Colors.grey.shade300),
                                SizedBox(height: 16.h),
                                Text(
                                  'No conversations yet',
                                  style: PopSemiBol.copyWith(
                                    fontSize: 16.sp,
                                    color: Colors.grey.shade500,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  'Start chatting with people at venues!',
                                  style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey.shade400),
                                ),
                              ],
                            ),
                          );
                        }

                        // ── Conversation List ───────────────────
                        return RefreshIndicator(
                          onRefresh: controller.fetchConversations,
                          child: ListView.builder(
                            padding: EdgeInsets.only(
                                top: 8.h, bottom: 20.h),
                            itemCount:
                            controller.conversations.length,
                            itemBuilder: (context, index) {
                              final convo =
                              controller.conversations[index];
                              return _ConversationTile(
                                convo: convo,
                                controller: controller,
                                index: index,
                                onDeleteTap: (ctx) async {
                                  bool? confirm =
                                  await _showDeleteDialog(
                                      context);
                                  if (confirm == true) {
                                    controller
                                        .deleteConversation(index);
                                  }
                                },
                                onArchiveTap: (ctx) =>
                                    controller
                                        .archiveConversation(index),
                              );
                            },
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      barrierDismissible: false,
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset("assets/image/delete.png",
                  width: 110.w, height: 110.h, fit: BoxFit.contain),
              SizedBox(height: 20.h),
              Text("Delete message?",
                  style: PopSemiBol.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black)),
              SizedBox(height: 10.h),
              Text(
                "Do you really want to delete this conversation?",
                textAlign: TextAlign.center,
                style: popLWC.copyWith(
                    fontSize: 14.sp,
                    color: Colors.grey.shade500,
                    height: 1.5),
              ),
              SizedBox(height: 28.h),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dialogContext, false),
                      child: Text("Cancel",
                          textAlign: TextAlign.center,
                          style: PopSemiBol.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87)),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE52030),
                        padding:
                        EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(14.r)),
                        elevation: 0,
                      ),
                      onPressed: () =>
                          Navigator.pop(dialogContext, true),
                      child: Text("Delete",
                          style: PopSemiBol.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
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
}

// ── Conversation Tile ─────────────────────────────────────────────────
class _ConversationTile extends StatelessWidget {
  final ConversationModel convo;
  final ChatController controller;
  final int index;
  final Function(BuildContext) onDeleteTap;
  final Function(BuildContext) onArchiveTap;

  const _ConversationTile({
    required this.convo,
    required this.controller,
    required this.index,
    required this.onDeleteTap,
    required this.onArchiveTap,
  });

  @override
  Widget build(BuildContext context) {
    final currentUserId = AuthService.to.userId.value;
    final name = convo.displayName(currentUserId);
    final avatarUrl = convo.avatarUrl(currentUserId);
    final lastMsg = convo.lastMessage ?? 'Start a conversation...';
    final time = convo.formattedTime;

    return Slidable(
      key: Key(convo.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          CustomSlidableAction(
            onPressed: onArchiveTap,
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Container(
              width: 45.w,
              height: 60.h,
              decoration: BoxDecoration(
                color: const Color(0xFFECEDFF),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(Icons.archive_outlined,
                  color: const Color(0xFF5B5FEF), size: 32.sp),
            ),
          ),
          CustomSlidableAction(
            onPressed: onDeleteTap,
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Container(
              width: 45.w,
              height: 60.h,
              decoration: BoxDecoration(
                color: const Color(0xFFFFD2D7),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(Icons.delete_outline,
                  color: const Color(0xFFE52030), size: 32.sp),
            ),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
        EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
        onTap: () {
          controller.openConversation(convo);
          Get.to(() => ChatDetailView());
        },
        leading: CircleAvatar(
          radius: 20.r,
          backgroundColor: const Color(0xFFD6EAF8),
          child: avatarUrl != null && avatarUrl.isNotEmpty
              ? ClipOval(
            child: Image.network(
              avatarUrl,
              fit: BoxFit.cover,
              width: 40.w,
              height: 40.h,
              errorBuilder: (_, __, ___) => Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: PopSemiBol.copyWith(
                    fontSize: 18.sp, color: Colors.black54),
              ),
            ),
          )
              : Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: PopSemiBol.copyWith(
                fontSize: 18.sp, color: Colors.black54),
          ),
        ),
        title: Text(name,
            style: PopSemiBol.copyWith(
                fontSize: 15.sp, fontWeight: FontWeight.w600)),
        subtitle: Text(
          lastMsg,
          style: popLWC.copyWith(
              fontSize: 12.sp, color: Colors.grey.shade500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: SizedBox(
          height: 50.h,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: popLWC.copyWith(
                    fontSize: 10.sp, color: Colors.grey.shade400),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}