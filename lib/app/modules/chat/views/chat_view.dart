import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../../core/constant/styles.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../social/views/checked_in_users_sheet.dart';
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
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      CheckedInUsersSheet.show(context, socialId: 'f8f064e7-38e6-4d85-b7be-d39422110864');
                    },
                    child: Container(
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
                  ),
                  Text(
                    "Home",
                    style: PopSemiBol.copyWith(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(right: 1.w, left: 4.w),
                    child: GestureDetector(
                      onTap: () => Get.toNamed(Routes.profile),
                      child: Obx(() {
                        final profile    = Get.find<ProfileController>();
                        final url        = profile.photoUrl.value;
                        final localFile  = profile.profilePhoto.value;
                        return CircleAvatar(
                          radius: 23.r,
                          backgroundImage: url.isNotEmpty
                              ? NetworkImage(url)  as ImageProvider
                              : localFile != null
                              ? FileImage(localFile) as ImageProvider
                              : const AssetImage("assets/image/profile_login.jpg"),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
                ),
                child: Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 12.h, bottom: 4.h),
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    Expanded(
                      child: Obx(
                            () => ListView.builder(
                          padding: EdgeInsets.only(top: 8.h, bottom: 20.h),
                          itemCount: controller.chatList.length,
                          itemBuilder: (context, index) {
                            final chat = controller.chatList[index];
                            return Slidable(
                              key: Key(chat.id),
                              endActionPane: ActionPane(
                                motion: const DrawerMotion(),
                                extentRatio: 0.25,
                                children: [
                                  CustomSlidableAction(
                                    onPressed: (_) => controller.archiveChat(index),
                                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                                    child: Container(
                                      width: 45.w,
                                      height: 60.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECEDFF),
                                        borderRadius: BorderRadius.circular(16.r),
                                      ),
                                      child: Icon(Icons.archive_outlined, color: const Color(0xFF5B5FEF), size: 32.sp),
                                    ),
                                  ),
                                  CustomSlidableAction(
                                    onPressed: (_) async {
                                      bool? confirm = await _showDeleteDialog(context);
                                      if (confirm == true) {
                                        controller.deleteChat(index);
                                      }
                                    },
                                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                                    child: Container(
                                      width: 45.w,
                                      height: 60.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFD2D7),
                                        borderRadius: BorderRadius.circular(16.r),
                                      ),
                                      child: Icon(Icons.delete_outline, color: const Color(0xFFE52030), size: 32.sp),
                                    ),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
                                onTap: () {
                                  controller.openChat(chat);
                                  Get.to(() => ChatDetailView());
                                },
                                leading: CircleAvatar(
                                  radius: 20.r,
                                  backgroundColor: chat.avatarBgColor,
                                  child: ClipOval(
                                    child: Image.asset(
                                      chat.image,
                                      fit: BoxFit.cover,
                                      width: 52.w,
                                      height: 52.h,
                                      errorBuilder: (_, __, ___) => Text(
                                        chat.name[0],
                                        style: PopSemiBol.copyWith(fontSize: 20.sp, color: Colors.black54),
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(chat.name, style: PopSemiBol.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                  chat.lastMessage,
                                  style: popLWC.copyWith(fontSize: 12.sp, color: Colors.grey.shade500),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: SizedBox(
                                  height: 50.h, // limit height
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          chat.time,
                                          style: popLWC.copyWith(
                                            fontSize: 10.sp,
                                            color: Colors.grey.shade400,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),

                                      if (chat.unreadCount > 0)
                                        Container(
                                          padding: EdgeInsets.all(5.r),
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            chat.unreadCount.toString(),
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 8.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Image.asset("assets/image/delete.png", width: 110.w, height: 110.h, fit: BoxFit.contain),
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(width: 24.w, height: 24.h),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Text(
                "Delete message?",
                style: PopSemiBol.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700, color: Colors.black),
              ),
              SizedBox(height: 10.h),
              Text(
                "Do you really want to delete this conversation?",
                textAlign: TextAlign.center,
                style: popLWC.copyWith(fontSize: 14.sp, color: Colors.grey.shade500, height: 1.5),
              ),
              SizedBox(height: 28.h),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dialogContext, false),
                      child: Text(
                        "Cancel",
                        textAlign: TextAlign.center,
                        style: PopSemiBol.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w500, color: Colors.black87),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE52030),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: Text("Delete", style: PopSemiBol.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.white)),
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