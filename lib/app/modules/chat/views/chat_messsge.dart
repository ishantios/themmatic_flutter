import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constant/styles.dart';
import '../controllers/chat_controller.dart';

class ChatDetailView extends StatelessWidget {
  ChatDetailView({super.key});

  final controller = Get.find<ChatController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Obx(() => Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 22.r,
                  backgroundColor: controller.activeChatBgColor.value,
                  child: ClipOval(
                    child: Image.asset(
                      controller.activeChatImage.value.isNotEmpty
                          ? controller.activeChatImage.value
                          : 'assets/image/arjit.jpg',
                      fit: BoxFit.cover,
                      width: 44.w,
                      height: 44.h,
                      errorBuilder: (_, __, ___) => Text(
                        controller.activeChatName.value.isNotEmpty
                            ? controller.activeChatName.value[0]
                            : '?',
                        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 1,
                  right: 1,
                  child: Container(
                    height: 11.h,
                    width: 11.w,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.activeChatName.value,
                  style: PopSemiBol.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Text(
                  "Active now",
                  style: popLWC.copyWith(fontSize: 12.sp, color: Colors.grey),
                ),
              ],
            ),
          ],
        )),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              child: Text(
                "Today",
                style: popLWC.copyWith(fontSize: 13.sp, color: Colors.grey.shade500),
              ),
            ),
            Expanded(
              child: Obx(() => ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final msg = controller.messages[index];
                  final showHeader = !msg.isMe &&
                      (index == 0 || controller.messages[index - 1].isMe);
                  return msg.isMe
                      ? _myMessage(msg)
                      : _otherMessage(msg, controller, showHeader);
                },
              )),
            ),
            _messageInput(),
          ],
        ),
      ),
    );
  }

  Widget _myMessage(msg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (msg.isVoice)
          Container(
            margin: EdgeInsets.only(top: 6.h, bottom: 2.h),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            constraints: BoxConstraints(maxWidth: 260.w),
            decoration: BoxDecoration(
              color: const Color(0xFF2E4A52),
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34.w,
                  height: 34.h,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.play_arrow, color: const Color(0xFF2E4A52), size: 20.sp),
                ),
                SizedBox(width: 10.w),
                Row(
                  children: List.generate(18, (i) {
                    final heights = [
                      6.0, 10.0, 14.0, 8.0, 16.0, 10.0, 6.0,
                      12.0, 16.0, 8.0, 14.0, 10.0, 6.0, 12.0,
                      8.0, 16.0, 10.0, 6.0
                    ];
                    return Container(
                      margin: EdgeInsets.symmetric(horizontal: 1.w),
                      width: 2.5.w,
                      height: heights[i].h,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    );
                  }),
                ),
                SizedBox(width: 10.w),
                Text("00:16", style: popLWC.copyWith(fontSize: 12.sp, color: Colors.white)),
              ],
            ),
          )
        else
          Container(
            margin: EdgeInsets.only(top: 6.h, bottom: 2.h),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            constraints: BoxConstraints(maxWidth: 260.w),
            decoration: BoxDecoration(
              color: const Color(0xFF2E4A52),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18.r),
                topRight: Radius.circular(18.r),
                bottomLeft: Radius.circular(18.r),
                bottomRight: Radius.circular(4.r),
              ),
            ),
            child: Text(msg.message, style: popLWC.copyWith(fontSize: 14.sp, color: Colors.white)),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: 8.h, right: 2.w),
          child: Text(msg.time, style: popLWC.copyWith(fontSize: 11.sp, color: Colors.grey.shade400)),
        ),
      ],
    );
  }

  Widget _otherMessage(msg, ChatController controller, bool showHeader) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          SizedBox(height: 10.h),
          Obx(() => Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: controller.activeChatBgColor.value,
                child: ClipOval(
                  child: Image.asset(
                    controller.activeChatImage.value.isNotEmpty
                        ? controller.activeChatImage.value
                        : 'assets/image/arjit.jpg',
                    fit: BoxFit.cover,
                    width: 36.w,
                    height: 36.h,
                    errorBuilder: (_, __, ___) => Text(
                      controller.activeChatName.value.isNotEmpty
                          ? controller.activeChatName.value[0]
                          : '?',
                      style: TextStyle(fontSize: 14.sp),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                controller.activeChatName.value,
                style: PopSemiBol.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
            ],
          )),
          SizedBox(height: 6.h),
        ],
        Padding(
          padding: EdgeInsets.only(left: 44.w),
          child: Container(
            margin: EdgeInsets.only(bottom: 2.h),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            constraints: BoxConstraints(maxWidth: 240.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(4.r),
                topRight: Radius.circular(18.r),
                bottomLeft: Radius.circular(18.r),
                bottomRight: Radius.circular(18.r),
              ),
            ),
            child: Text(msg.message, style: popLWC.copyWith(fontSize: 14.sp, color: Colors.black87)),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: 44.w, bottom: 8.h),
          child: Text(msg.time, style: popLWC.copyWith(fontSize: 11.sp, color: Colors.grey.shade400)),
        ),
      ],
    );
  }

  Widget _messageInput() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade100, width: 1)),
      ),
      child: Row(
        children: [
          // Icon(Icons.attach_file, color: Colors.grey.shade600, size: 24.sp),
          // SizedBox(width: 8.w),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6F6),
                borderRadius: BorderRadius.circular(25.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.msgController,
                      decoration: InputDecoration(
                        hintText: "Write your message",
                        hintStyle: popLWC.copyWith(fontSize: 14.sp, color: Colors.grey.shade400),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                      ),
                    ),
                  ),
                  // Icon(Icons.emoji_emotions_outlined, color: Colors.amber.shade400, size: 20.sp),
                  // SizedBox(width: 6.w),
                  // Icon(Icons.sticky_note_2_outlined, color: Colors.grey.shade400, size: 20.sp),
                ],
              ),
            ),
          ),
          SizedBox(width: 8.w),
          // Icon(Icons.camera_alt_outlined, color: Colors.grey.shade600, size: 24.sp),
          // SizedBox(width: 10.w),
          Obx(() => GestureDetector(
            onTap: controller.sendMessage,
            child: Icon(
              Icons.send,
              color: controller.messageText.value.trim().isNotEmpty
                  ? Colors.black
                  : Colors.grey.shade600,
              size: 26.sp,
            ),
          )),
        ],
      ),
    );
  }
}