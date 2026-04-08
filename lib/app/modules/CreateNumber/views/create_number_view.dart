import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constant/appcolors.dart';
import '../../../routes/app_pages.dart';
import '../controllers/create_number_controller.dart';

class CreateNumberView extends StatefulWidget {
  const CreateNumberView({super.key});

  @override
  State<CreateNumberView> createState() => _CreateNumberViewState();
}

class _CreateNumberViewState extends State<CreateNumberView> {
  final _formKey = GlobalKey<FormState>();
  final controller = Get.find<CreateNumberController>();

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
          children: [
            // ─── Scrollable Content ───────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),

                    // ── Title ─────────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.w),
                      child: Text(
                        'Can we get your number please?',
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

                    // ── Subtitle ──────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 22.w),
                      child: Text(
                        "We only use phone numbers to make sure everyone on Tap is real.",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF525252),
                          height: 22 / 14,
                        ),
                      ),
                    ),

                    SizedBox(height: 30.h),

                    // ── Label ─────────────────────────────────────────────
                    Padding(
                      padding: EdgeInsets.only(left: 21.w),
                      child: Text(
                        "Mobile Number",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF1E1E1E),
                        ),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    // ── Phone Input Row ───────────────────────────────────
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.w),
                      child: Form(
                        key: _formKey,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Country Picker Button
                            GestureDetector(
                              onTap: () => controller.openCountryPicker(),
                              child: Container(
                                width: 101.w,
                                height: 48.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: const Color(0xFF8F8F8F),
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 8.w),
                                child: Obx(
                                      () => Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        controller.countryFlag.value,
                                        style: TextStyle(fontSize: 20.sp),
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        controller.countryCode.value,
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
                                      ),
                                      Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 18.sp,
                                        color: Colors.grey,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(width: 10.w),

                            // ── Number Input Field ────────────────────────
                            Expanded(
                              child: SizedBox(
                                height: 48.h,
                                child: TextFormField(
                                  controller: controller.numberController,
                                  keyboardType: TextInputType.number,
                                  autofillHints: const [],
                                  enableSuggestions: false,
                                  autocorrect: false,
                                  maxLength: 10,
                                  buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 14.h,
                                      horizontal: 16.w,
                                    ),
                                    hintText: "Enter Number",
                                    hintStyle: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 16.sp,
                                      color: const Color(0xFF8F8F8F),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10.r),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF8F8F8F),
                                        width: 1,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10.r),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF8F8F8F),
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10.r),
                                      borderSide: const BorderSide(
                                        color: Colors.black,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    // ── Terms & Conditions Checkbox ───────────────────────
                    Padding(
                      padding: EdgeInsets.only(left: 21.w),
                      child: Obx(
                            () => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 22.w,
                              height: 22.h,
                              child: Checkbox(
                                value: controller.isChecked.value,
                                activeColor: Colors.black,
                                side: const BorderSide(
                                  color: Color(0xFF000000),
                                  width: 1,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                                onChanged: (value) =>
                                controller.isChecked.value = value!,
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              "I agree to the ",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14.sp,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              "Term & Conditions*",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.black,
                              ),
                            ),
                          ],
                        ),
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
                    Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 14.sp,
                    ),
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

            // ─── Bottom Row: Disclaimer + Arrow Button ────────────────────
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
                  // Disclaimer Text
                  SizedBox(
                    width: 268.w,
                    child: Text(
                      "We never share this with anyone and it won't be on your profile.",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF525252),
                        height: 22 / 12,
                      ),
                    ),
                  ),

                  // Arrow / Loader Button
                  Obx(() {
                    final bool isActive = controller.isChecked.value &&
                        controller.isNumberValid.value;
                    final bool isLoading = controller.isLoading.value;

                    return GestureDetector(
                      onTap: isActive && !isLoading
                          ? () => controller.requestOtp()
                          : null,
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