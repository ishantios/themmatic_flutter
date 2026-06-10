import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constant/appcolors.dart';
import '../../../routes/app_pages.dart';
import '../controllers/otp_controller.dart';

class OtpView extends GetView<OtpController> {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20.sp),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Scrollable Content ───────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),

                    // ── Title ──────────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.w),
                      child: Text(
                        'Verify your number',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF000000),
                          height: 35 / 24,
                        ),
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // ── Subtitle ───────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.w),
                      child: Obx(
                            () => Text(
                          "Enter the code we've sent by text to\n${controller.mobileNumber.value}",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF525252),
                            height: 22 / 14,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 30.h),

                    // ── Label ──────────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.only(left: 21.w),
                      child: Text(
                        "Verify OTP",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF1E1E1E),
                        ),
                      ),
                    ),

                    SizedBox(height: 12.h),

                    // ── OTP Boxes ──────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(6, (index) {
                          return _OtpBox(
                            controller: controller.otpControllers[index],
                            focusNode: controller.focusNodes[index],
                            onChanged: (value) =>
                                controller.onOtpChange(value, index),
                            onBackspace: () => controller.onBackspace(index), // 👈 added
                          );
                        }),
                      ),
                    ),

                    SizedBox(height: 14.h),

                    // ── Edit Phone + Timer ─────────────────────────────────
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Text(
                              "Edit Phone Number ?",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.black,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Icon(Icons.access_time, size: 16.sp, color: Colors.black),
                              SizedBox(width: 4.w),
                              Obx(
                                    () => Text(
                                  "00:${controller.seconds.value.toString().padLeft(2, '0')}",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 6.h),

                    // ── Resend ─────────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.only(right: 21.w),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Obx(() {
                          final bool canResend = controller.seconds.value == 0;
                          final bool isResending = controller.isResending.value;

                          return GestureDetector(
                            onTap: canResend && !isResending ? controller.resendOtp : null,
                            child: isResending
                                ? SizedBox(
                              width: 14.w,
                              height: 14.h,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF2F5D62),
                              ),
                            )
                                : Text(
                              "Resend",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: canResend
                                    ? const Color(0xFF2F5D62)
                                    : const Color(0xFFA89797),
                                height: 22 / 12,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ─── Error Message ────────────────────────────────────────────
            Obx(
                  () => controller.errorMessage.value.isNotEmpty
                  ? Padding(
                padding: EdgeInsets.only(
                  left: 22.w,
                  right: 22.w,
                  bottom: 6.h,
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red, size: 14.sp),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        controller.errorMessage.value,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12.sp,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              )
                  : const SizedBox.shrink(),
            ),

            // ─── Bottom Row ───────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.only(
                left: 22.w,
                right: 22.w,
                bottom: 30.h,
                top: 10.h,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 268.w,
                    child: Obx(
                          () => Text(
                        "This code should arrive within ${controller.seconds.value}s",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF525252),
                          height: 22 / 12,
                        ),
                      ),
                    ),
                  ),

                  // ── Arrow / Loader Button ──────────────────────────────
                  Obx(() {
                    final bool isActive = controller.isOtpComplete.value;
                    final bool isLoading = controller.isLoading.value;

                    return GestureDetector(
                      onTap: isActive && !isLoading
                          ? () => controller.submitOtp()
                          : null,
                      // onTap: () => Get.toNamed(Routes.intro), //without API login
                      child: Container(
                        width: 42.w,
                        height: 42.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive
                              ? const Color(0xFF2F5D62)
                              : AppColors.colorGrey,
                        ),
                        child: isLoading
                            ? Padding(
                          padding: EdgeInsets.all(12.r),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : Icon(
                          Icons.arrow_forward_ios,
                          color: isActive ? Colors.white : Colors.black,
                          size: 18.sp,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── OTP Box Widget ────────────────────────────────────────────────────────
class _OtpBox extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onBackspace;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onBackspace,
  });

  @override
  State<_OtpBox> createState() => _OtpBoxState();
}

class _OtpBoxState extends State<_OtpBox> {
  @override
  void initState() {
    super.initState();
    // 👇 added: backspace on empty box → go to previous
    widget.focusNode.onKeyEvent = (node, event) {
      if (event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.backspace &&
          widget.controller.text.isEmpty) {
        widget.onBackspace();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50.w,
      height: 48.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFF8F8F8F), width: 1),
      ),
      child: Center(
        child: TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          textAlignVertical: TextAlignVertical.center,
          maxLength: 1,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.black,
            height: 1,
          ),
          decoration: const InputDecoration(
            counterText: "",
            isDense: true,
            contentPadding: EdgeInsets.zero,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
          onChanged: widget.onChanged,
        ),
      ),
    );
  }
}