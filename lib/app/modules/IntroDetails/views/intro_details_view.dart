import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tap/app/routes/app_pages.dart';
import '../../../../SVG/svg.dart';
import '../../../../core/constant/appcolors.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/intro_details_controller.dart';

class IntroDetailsView extends GetView<IntroDetailsController> {
  const IntroDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(left: 21.w, right: 21.w, top: 25.h),
              child: Column(
                children: [
                  // ── Back button ──────────────────────────────────────────
                  Obx(() {
                    final step = controller.currentStep.value;
                    if (step == 1) return const SizedBox.shrink();
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => controller.previousStep(),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 26.sp,
                          color: Colors.black87,
                        ),
                      ),
                    );
                  }),
                  SizedBox(height: 14.h),

                  Obx(
                    () => LinearProgressIndicator(
                      value:
                          controller.currentStep.value / controller.totalSteps,
                      minHeight: 5.h,
                      borderRadius: BorderRadius.circular(10.r),
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.colorGLColor,
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Expanded(
                    child: Obx(
                      () => _buildStep(context, controller.currentStep.value),
                    ),
                  ),
                  SizedBox(height: 85.h),
                ],
              ),
            ),

            // ── Bottom bar ───────────────────────────────────────────
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 21.w, vertical: 25.h),
                child: Obx(() {
                  final step = controller.currentStep.value;
                  final nameVal = controller.name.value;
                  final emailVal = controller.email.value;
                  final profVal = controller.selectedProfession.value;
                  final genderVal = controller.selectedGender.value;
                  final relationVal = controller.selectedRelation.value;
                  final personalVal = controller.selectedPersonal.value;
                  final drinkVal = controller.selectedDrink.value;
                  final smokeVal = controller.selectedSmoke.value;
                  final langCount = controller.selectedLanguages.length;
                  final vibesCount = controller.selectedVibes.length;
                  final photosVal = controller.photos.toList();

                  String text = '';
                  switch (step) {
                    case 3:
                      text = 'Not now';
                      break;
                    case 4:
                      text = 'skip';
                      break;
                    case 5:
                      text = 'skip';
                      break;
                    case 6:
                      text = 'Skip';
                      break;
                    case 7:
                      text = 'Skip';
                      break;
                    case 8:
                      text = 'Skip';
                      break;
                    default:
                      text = '';
                  }

                  final isInfo = step == 2;

                  bool isValid = false;
                  switch (step) {
                    case 1:
                      isValid = nameVal.trim().isNotEmpty && profVal.isNotEmpty;
                      break;
                    case 2:
                      isValid = genderVal.isNotEmpty;
                      break;
                    case 3:
                      isValid =
                          emailVal.trim().isNotEmpty && emailVal.contains('@');
                      break;
                    case 4:
                      isValid = relationVal.isNotEmpty;
                      break;
                    case 5:
                      isValid = langCount > 0;
                      break;
                    case 6:
                      isValid = personalVal.isNotEmpty;
                      break;
                    case 7:
                      isValid = drinkVal.isNotEmpty && smokeVal.isNotEmpty;
                      break;
                    case 8:
                      isValid = vibesCount > 0;
                      break;
                    case 9:
                      isValid = photosVal.where((p) => p != null).length >= 1;
                      break;
                    default:
                      isValid = true;
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (text.isEmpty)
                        const SizedBox()
                      else if (isInfo)
                        Expanded(
                          child: Text(
                            text,
                            style: popLWC.copyWith(
                              fontSize: 12.sp,
                              color: Colors.grey,
                              height: 1,
                            ),
                          ),
                        )
                      else
                        GestureDetector(
                          //  Skip also goes through nextStep so data is saved
                          onTap: () => controller.nextStep(),
                          child: Text(
                            text,
                            style: PopSemiBol.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _handleNext(context, step),
                        child: CircleAvatar(
                          radius: 22.r,
                          backgroundColor: isValid
                              ? AppColors.colorGLColor
                              : AppColors.colorGrey,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                            size: 18.sp,
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ KEY FIX: Step 9 now calls controller.nextStep() which triggers
  //    _saveToProfile() before navigating — NO more direct Get.offAllNamed here
  void _handleNext(BuildContext context, int step) {
    final c = controller;

    // Validate
    bool valid = false;
    switch (step) {
      case 1:
        valid =
            c.name.value.trim().isNotEmpty &&
            c.selectedProfession.value.isNotEmpty;
        break;
      case 2:
        valid = c.selectedGender.value.isNotEmpty;
        break;
      case 3:
        valid = c.email.value.trim().isNotEmpty && c.email.value.contains('@');
        break;
      case 4:
        valid = c.selectedRelation.value.isNotEmpty;
        break;
      case 5:
        valid = c.selectedLanguages.isNotEmpty;
        break;
      case 6:
        valid = c.selectedPersonal.value.isNotEmpty;
        break;
      case 7:
        valid =
            c.selectedDrink.value.isNotEmpty &&
            c.selectedSmoke.value.isNotEmpty;
        break;
      case 8:
        valid = c.selectedVibes.isNotEmpty;
        break;
      case 9:
        valid = c.photos.where((p) => p != null).length >= 1;
        break;
      default:
        valid = true;
    }

    if (!valid) {
      switch (step) {
        case 1:
          if (c.name.value.isEmpty) {
            Get.snackbar('Error', 'Please enter your name');
            return;
          }
          if (c.selectedProfession.value.isEmpty) {
            Get.snackbar('Error', 'Please select a profession');
            return;
          }
          final age = DateTime.now().year - c.selectedYear.value;
          if (age < 18) {
            Get.snackbar(
              'Age Restriction',
              'You must be at least 18 years old to use this app.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFE07A5F),
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
              icon: const Icon(
                Icons.warning_amber_rounded,
                color: Colors.white,
              ),
            );
            return;
          }
          break;
        case 2:
          Get.snackbar('Error', 'Please select a gender');
          return;
        case 3:
          final emailVal = c.email.value.trim();
          if (emailVal.isNotEmpty) {
            if (c.emailFormKey.currentState != null) {
              if (!c.emailFormKey.currentState!.validate()) return;
            }
          }
          break;
        case 9:
          if (!c.validatePhotos()) return;
          break;
        case 4:
          Get.snackbar('Error', 'Please select your relationship status');
          return;
        case 5:
          Get.snackbar('Error', 'Please select at least one language');
          return;
        case 6:
          Get.snackbar('Error', 'Please select your personality');
          return;
        case 7:
          Get.snackbar('Error', 'Please answer lifestyle questions');
          return;
      }
      return;
    }

    // ✅ Always go through nextStep() — it handles saving on the last step
    c.nextStep();
  }

  Widget _buildStep(BuildContext context, int step) {
    switch (step) {
      case 1:
        return _step1(context);
      case 2:
        return _step2();
      case 3:
        return _step3();
      case 4:
        return _step4();
      case 5:
        return _step5();
      case 6:
        return _step6();
      case 7:
        return _step7();
      case 8:
        return _step8();
      case 9:
        return _step9(context);
      default:
        return const SizedBox();
    }
  }

  // ── Step 1: Name, Profession, DOB ─────────────────────────────────
  Widget _step1(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('step1'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 18.h),
          Text(
            "Oh hey! Lets start with an intro.",
            style: PopSemiBol.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          SizedBox(height: 18.h),
          _label("Your Name"),
          SizedBox(height: 15.h),
          TextFormField(
            controller: controller.nameController,
            onChanged: (v) => controller.name.value = v,
            style: PopSemiBol.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
            ),
            decoration: _inputDeco("Enter Name"),
          ),
          SizedBox(height: 15.h),
          _label("Profession"),
          SizedBox(height: 15.h),
          GestureDetector(
            onTap: () => _showProfessionSheet(context),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(
                    () => Text(
                      controller.selectedProfession.value.isEmpty
                          ? "Enter Profession"
                          : controller.selectedProfession.value,
                      style: PopSemiBol.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: controller.selectedProfession.value.isEmpty
                            ? Colors.grey.shade400
                            : Colors.black87,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.grey.shade400,
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 15.h),
          _label("Date of Birth"),
          SizedBox(height: 20.h),
          _DobPicker(controller: controller),
          SizedBox(height: 15.h),
          Center(
            child: Obx(
              () => Text(
                "Age ${controller.ageObs.value}",
                style: PopSemiBol.copyWith(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Center(
            child: Text(
              "This can't be changed later",
              style: popLWC.copyWith(fontSize: 12.sp, color: Colors.grey),
            ),
          ),
          SizedBox(height: 30.h),
        ],
      ),
    );
  }

  // ── Step 2: Gender ─────────────────────────────────────────────────
  Widget _step2() {
    return SingleChildScrollView(
      key: const ValueKey('step2'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 15.h),
          Obx(
            () => Text(
              "${controller.name.value.isEmpty ? 'That' : controller.name.value} is a Cool name",
              style: PopSemiBol.copyWith(
                fontSize: 24.sp,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
          SizedBox(height: 15.h),
          Text(
            "We love that you're here. pick the gender that best describes you, then add more about it if you like.",
            style: popLWC.copyWith(
              fontSize: 14.sp,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 25.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _GenderCard(
                title: "Man",
                imagePath: "assets/image/Male.svg",
                controller: controller,
              ),
              _GenderCard(
                title: "Woman",
                imagePath: "assets/image/Female.svg",
                controller: controller,
              ),
              _GenderCard(
                title: "Non Binary",
                imagePath: "assets/image/other.svg",
                controller: controller,
              ),
            ],
          ),
          SizedBox(height: 25.h),
          RichText(
            text: TextSpan(
              style: popLWC.copyWith(
                fontSize: 14.sp,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
              children: [
                const TextSpan(text: "You can always update this later. "),
                TextSpan(
                  text: "A note about gender on Tap.",
                  style: PopSemiBol.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 3: Email ──────────────────────────────────────────────────
  Widget _step3() {
    return SingleChildScrollView(
      key: const ValueKey('step3'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 15.h),
          Text(
            "Can we get your email?",
            style: PopSemiBol.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          SizedBox(height: 15.h),
          Text(
            "We'll use this to recover your account ASAP if you can't log in.",
            style: popLWC.copyWith(
              fontSize: 14.sp,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 15.h),
          _label("Your Email"),
          SizedBox(height: 15.h),
          Form(
            key: controller.emailFormKey,
            child: TextFormField(
              controller: controller.emailController,
              onChanged: (v) => controller.email.value = v,
              keyboardType: TextInputType.emailAddress,
              validator: controller.validateEmail,
              style: PopSemiBol.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
              decoration: _inputDeco("xyz@gmail.com"),
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 4: Relationship ───────────────────────────────────────────
  Widget _step4() {
    return SingleChildScrollView(
      key: const ValueKey('step4'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 5.h),
          Icon(Icons.favorite, size: 40.sp, color: AppColors.colorGLColor),
          SizedBox(height: 26.h),
          Text(
            "Your Relationship Status?",
            style: PopSemiBol.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            "You can change this later. It'll show on your profile.",
            style: popLWC.copyWith(
              fontSize: 14.sp,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 30.h),
          Obx(
            () => GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14.w,
              mainAxisSpacing: 14.h,
              childAspectRatio: 1,
              children: controller.relationshipList.map((item) {
                final isSelected =
                    controller.selectedRelation.value == item['title'];
                return GestureDetector(
                  onTap: () => controller.selectRelation(item['title']!),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFFEEEEEE),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.colorGLColor
                            : const Color(0xFFE7E5EA),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          item['image']!,
                          width: 28.w,
                          height: 28.h,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          item['title']!,
                          style: PopSemiBol.copyWith(
                            fontSize: 12.sp,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _step5() => _LanguageStep(controller: controller);

  // ── Step 6: Personality ────────────────────────────────────────────
  Widget _step6() {
    return SingleChildScrollView(
      key: const ValueKey('step6'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 5.h),
          Text(
            "What's Your Personality?",
            style: PopSemiBol.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            "You can change this later. It'll show on your profile.",
            style: popLWC.copyWith(
              fontSize: 14.sp,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 35.h),
          Row(
            children: [
              _PersonalityCard(
                title: "Introvert",
                image: "assets/image/introvert.png",
                controller: controller,
              ),
              SizedBox(width: 14.w),
              _PersonalityCard(
                title: "Extrovert",
                image: "assets/image/extrovert.png",
                controller: controller,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Step 7: Habits ─────────────────────────────────────────────────
  Widget _step7() {
    return SingleChildScrollView(
      key: const ValueKey('step7'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 5.h),
          Obx(
            () => Text(
              "Let's talk lifestyle habits, ${controller.name.value.isEmpty ? 'friend' : controller.name.value}",
              style: PopSemiBol.copyWith(
                fontSize: 24.sp,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            "Do their habits match yours? You go first.",
            style: popLWC.copyWith(
              fontSize: 14.sp,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 30.h),
          Text(
            "How often do you drink?",
            style: PopSemiBol.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 14.h),
          _habitChips(
            options: ["Regularly", "Occassionally", "Trying to quit", "Rarely"],
            selectedObs: controller.selectedDrink,
            onSelect: (v) => controller.selectedDrink.value = v,
          ),
          SizedBox(height: 28.h),
          Text(
            "How often do you Smoke?",
            style: PopSemiBol.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 14.h),
          _habitChips(
            options: ["Smoker", "Non-smoker", "Trying to quit"],
            selectedObs: controller.selectedSmoke,
            onSelect: (v) => controller.selectedSmoke.value = v,
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _habitChips({
    required RxString selectedObs,
    required List<String> options,
    required void Function(String) onSelect,
  }) {
    return Obx(
      () => Wrap(
        spacing: 12.w,
        runSpacing: 12.h,
        children: options.map((opt) {
          final sel = selectedObs.value == opt;
          return GestureDetector(
            onTap: () => onSelect(opt),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: sel ? const Color(0xFFE4F2F1) : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(25.r),
                border: Border.all(
                  color: sel ? const Color(0xFFB2D8D5) : Colors.grey.shade300,
                  width: 1.0,
                ),
              ),
              child: Text(
                opt,
                style: PopSemiBol.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _step8() => _VibesStep(controller: controller);

  // ── Step 9: Photos ─────────────────────────────────────────────────
  Widget _step9(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('step9'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 5.h),
          Text(
            "Add Your Photos",
            style: PopSemiBol.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            "you do you! Add at least 1 photo, whether it's you with your pet, eating your fave food, or in a place you love.",
            style: popLWC.copyWith(
              fontSize: 14.sp,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 30.h),
          Obx(
            () => GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14.w,
              mainAxisSpacing: 14.h,
              childAspectRatio: 1,
              children: List.generate(4, (index) {
                final photo = controller.photos[index];
                return GestureDetector(
                  onTap: () => _showPhotoSheet(context, index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEEEE),
                      borderRadius: BorderRadius.circular(20.r),
                      image: photo != null
                          ? DecorationImage(
                              image: FileImage(photo),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: photo == null
                        ? Center(
                            child: Icon(
                              Icons.add,
                              size: 32.sp,
                              color: Colors.black54,
                            ),
                          )
                        : Align(
                            alignment: Alignment.topRight,
                            child: GestureDetector(
                              onTap: () => controller.removePhoto(index),
                              child: Container(
                                margin: EdgeInsets.all(8.w),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                padding: EdgeInsets.all(4.w),
                                child: Icon(
                                  Icons.close,
                                  size: 14.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────
  Widget _label(String text) => Text(
    text,
    style: PopSemiBol.copyWith(
      fontSize: 16.sp,
      fontWeight: FontWeight.w400,
      color: const Color(0xFF1E1E1E),
    ),
  );

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: popLWC.copyWith(color: const Color(0xFF8F8F8F), fontSize: 16.sp),
    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: AppColors.colorGLColor, width: 1.5),
    ),
  );

  void _showProfessionSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: EdgeInsets.fromLTRB(21.w, 24.h, 21.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: Text(
                "Select Profession",
                style: PopSemiBol.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.55,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: controller.allProfessions.length,
                  itemBuilder: (_, i) {
                    final prof = controller.allProfessions[i];
                    return Obx(() {
                      final isSelected =
                          controller.selectedProfession.value == prof['name'];
                      return GestureDetector(
                        onTap: () =>
                            controller.selectedProfession.value = prof['name']!,
                        child: Container(
                          margin: EdgeInsets.only(bottom: 8.h),
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Row(
                            children: [
                              Text(
                                prof['icon']!,
                                style: TextStyle(fontSize: 22.sp),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  prof['name']!,
                                  style: PopSemiBol.copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              Container(
                                width: 24.w,
                                height: 24.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF2A9D8F)
                                        : Colors.grey.shade400,
                                    width: 1.5,
                                  ),
                                  color: isSelected
                                      ? const Color(0xFF2A9D8F)
                                      : Colors.transparent,
                                ),
                                child: isSelected
                                    ? Icon(
                                        Icons.check,
                                        size: 14.sp,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              height: 56.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE68569),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
                onPressed: () => Get.back(),
                child: Text(
                  "Continue",
                  style: PopSemiBol.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showPhotoSheet(BuildContext context, int index) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(21.w, 24.h, 21.w, 30.h),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Add Photos",
                  style: PopSemiBol.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(Icons.close, size: 22.sp),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Text(
              "Try to find ones that show off your smile.",
              style: popLWC.copyWith(fontSize: 12.sp, color: Colors.grey),
            ),
            SizedBox(height: 24.h),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.black87,
                  size: 22.sp,
                ),
              ),
              title: Text(
                "Camera",
                style: PopSemiBol.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16.sp,
                ),
              ),
              onTap: () {
                Get.back();
                controller.pickImage(index, ImageSource.camera);
              },
            ),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.image_outlined,
                  color: Colors.black87,
                  size: 22.sp,
                ),
              ),
              title: Text(
                "Media",
                style: PopSemiBol.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16.sp,
                ),
              ),
              subtitle: Text(
                "Share photos and videos",
                style: popLWC.copyWith(fontSize: 12.sp, color: Colors.grey),
              ),
              onTap: () {
                Get.back();
                controller.pickImage(index, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// LANGUAGE STEP
// ══════════════════════════════════════════════════════════════════

class _LanguageItem extends StatelessWidget {
  final IntroDetailsController controller;
  final Map<String, String> lang;
  const _LanguageItem({required this.controller, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSel = controller.selectedLanguages.contains(lang['name']);
      return GestureDetector(
        onTap: () {
          if (isSel)
            controller.selectedLanguages.remove(lang['name']);
          else
            controller.selectedLanguages.add(lang['name']!);
        },
        child: Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  lang['name']!,
                  style: PopSemiBol.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ),
              Text(lang['flag']!, style: TextStyle(fontSize: 20.sp)),
              SizedBox(width: 12.w),
              Container(
                width: 24.w,
                height: 24.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSel
                        ? const Color(0xFF2A9D8F)
                        : Colors.grey.shade300,
                    width: 1.5,
                  ),
                  color: isSel ? const Color(0xFF2A9D8F) : Colors.transparent,
                ),
                child: isSel
                    ? Icon(Icons.check, size: 14.sp, color: Colors.white)
                    : null,
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _LanguageStep extends StatefulWidget {
  final IntroDetailsController controller;
  const _LanguageStep({required this.controller});
  @override
  State<_LanguageStep> createState() => _LanguageStepState();
}

class _LanguageStepState extends State<_LanguageStep> {
  final TextEditingController _search = TextEditingController();
  List<Map<String, String>> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = List.from(widget.controller.allLanguages);
    _search.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _search.text.toLowerCase();
    setState(() {
      _filtered = widget.controller.allLanguages
          .where((l) => l['name']!.toLowerCase().contains(q))
          .toList();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('step5'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 5.h),
        Text(
          "Language You Know?",
          style: PopSemiBol.copyWith(
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          "You can change this later. It'll show on your profile.",
          style: popLWC.copyWith(
            fontSize: 14.sp,
            height: 1.4,
            color: Colors.grey.shade600,
          ),
        ),
        SizedBox(height: 24.h),
        TextField(
          controller: _search,
          style: PopSemiBol.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade200,
            hintText: "Select Language",
            hintStyle: popLWC.copyWith(color: Colors.black54, fontSize: 14.sp),
            prefixIcon: Icon(Icons.search, color: Colors.black54, size: 20.sp),
            contentPadding: EdgeInsets.symmetric(vertical: 12.h),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(color: Colors.black, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(color: Colors.black, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: AppColors.colorGLColor, width: 1.5),
            ),
          ),
        ),
        SizedBox(height: 20.h),
        Expanded(
          child: ListView.builder(
            itemCount: _filtered.length,
            padding: EdgeInsets.only(bottom: 20.h),
            itemBuilder: (context, i) => _LanguageItem(
              controller: widget.controller,
              lang: _filtered[i],
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// DOB PICKER
// ══════════════════════════════════════════════════════════════════

class _MonthItem extends StatelessWidget {
  final IntroDetailsController c;
  final int index;
  const _MonthItem({required this.c, required this.index});
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Center(
        child: Text(
          c.months[index],
          style: PopSemiBol.copyWith(
            fontSize: 18.sp,
            fontWeight: c.selectedMonth.value == index + 1
                ? FontWeight.bold
                : FontWeight.normal,
            color: c.selectedMonth.value == index + 1
                ? Colors.black
                : Colors.grey.shade400,
          ),
        ),
      ),
    );
  }
}

class _DayItem extends StatelessWidget {
  final IntroDetailsController c;
  final int index;
  const _DayItem({required this.c, required this.index});
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Center(
        child: Text(
          "${index + 1}",
          style: PopSemiBol.copyWith(
            fontSize: 18.sp,
            fontWeight: c.selectedDay.value == index + 1
                ? FontWeight.bold
                : FontWeight.normal,
            color: c.selectedDay.value == index + 1
                ? Colors.black
                : Colors.grey.shade400,
          ),
        ),
      ),
    );
  }
}

class _YearItem extends StatelessWidget {
  final IntroDetailsController c;
  final int index;
  const _YearItem({required this.c, required this.index});
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Center(
        child: Text(
          "${c.years[index]}",
          style: PopSemiBol.copyWith(
            fontSize: 18.sp,
            fontWeight: c.selectedYear.value == c.years[index]
                ? FontWeight.bold
                : FontWeight.normal,
            color: c.selectedYear.value == c.years[index]
                ? Colors.black
                : Colors.grey.shade400,
          ),
        ),
      ),
    );
  }
}

class _DobPicker extends StatelessWidget {
  final IntroDetailsController controller;
  const _DobPicker({required this.controller});
  @override
  Widget build(BuildContext context) {
    final c = controller;
    return SizedBox(
      height: 160.h,
      child: Row(
        children: [
          Expanded(
            child: CupertinoPicker(
              scrollController: c.monthCtrl,
              itemExtent: 40.h,
              onSelectedItemChanged: (i) => c.updateMonth(i + 1),
              selectionOverlay: const CupertinoPickerDefaultSelectionOverlay(
                background: Colors.transparent,
              ),
              children: List.generate(
                c.months.length,
                (i) => _MonthItem(c: c, index: i),
              ),
            ),
          ),
          Expanded(
            child: CupertinoPicker(
              scrollController: c.dayCtrl,
              itemExtent: 40.h,
              onSelectedItemChanged: (i) => c.selectedDay.value = i + 1,
              selectionOverlay: const CupertinoPickerDefaultSelectionOverlay(
                background: Colors.transparent,
              ),
              children: List.generate(31, (i) => _DayItem(c: c, index: i)),
            ),
          ),
          Expanded(
            child: CupertinoPicker(
              scrollController: c.yearCtrl,
              itemExtent: 40.h,
              onSelectedItemChanged: (i) => c.updateYear(c.years[i]),
              selectionOverlay: const CupertinoPickerDefaultSelectionOverlay(
                background: Colors.transparent,
              ),
              children: List.generate(
                c.years.length,
                (i) => _YearItem(c: c, index: i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// GENDER CARD
// ══════════════════════════════════════════════════════════════════

class _GenderCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final String? imagePath;
  final IntroDetailsController controller;
  const _GenderCard({
    required this.title,
    this.icon,
    this.imagePath,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sel = controller.selectedGender.value == title;
      return GestureDetector(
        onTap: () => controller.selectGender(title),
        child: Container(
          width: 100.w,
          height: 110.h,
          decoration: BoxDecoration(
            color: sel ? Colors.white : const Color(0xFFEEEEEE),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: sel ? AppColors.colorGLColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              imagePath != null
                  ? (imagePath!.endsWith(".svg")
                        ? SvgPicture.asset(
                            imagePath!,
                            width: 66.w,
                            height: 36.h,
                          )
                        : Image.asset(imagePath!, width: 66.w, height: 36.h))
                  : Icon(icon, size: 36.sp, color: Colors.black87),

              SizedBox(height: 6.h),

              Text(
                title,
                style: PopSemiBol.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// ══════════════════════════════════════════════════════════════════
// PERSONALITY CARD
// ══════════════════════════════════════════════════════════════════

class _PersonalityCard extends StatelessWidget {
  final String title;
  final String image;
  final IntroDetailsController controller;
  const _PersonalityCard({
    required this.title,
    required this.image,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sel = controller.selectedPersonal.value == title;
      return Expanded(
        child: GestureDetector(
          onTap: () => controller.selectPersonal(title),
          child: Container(
            height: 150.h,
            decoration: BoxDecoration(
              color: sel ? Colors.white : const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: sel ? const Color(0xFF2F5D62) : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(image, width: 40.w, height: 40.h),
                SizedBox(height: 10.h),
                Text(
                  title,
                  style: PopSemiBol.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

// ══════════════════════════════════════════════════════════════════
// VIBES STEP
// ══════════════════════════════════════════════════════════════════

class _VibesStep extends StatelessWidget {
  final IntroDetailsController controller;
  const _VibesStep({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Column(
      key: const ValueKey('step8'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 5.h),
        Text(
          "Which vibes describe your energy?",
          style: PopSemiBol.copyWith(
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        SizedBox(height: 14.h),
        Obx(
          () => RichText(
            text: TextSpan(
              style: popLWC.copyWith(
                fontSize: 14.sp,
                height: 1.5,
                color: Colors.grey.shade600,
              ),
              children: [
                const TextSpan(
                  text: "Select the vibes you enjoy being around. ",
                ),
                TextSpan(
                  text: "(${controller.selectedVibes.length}/5)",
                  style: popLWC.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: controller.selectedVibes.length >= 5
                        ? const Color(0xFFE07A5F)
                        : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 1.h),
        SizedBox(height: 20.h),
        Expanded(
          child: SingleChildScrollView(
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: c.vibeCategories.entries.map((entry) {
                  final label = entry.key == 'Social'
                      ? 'Fun & Social'
                      : entry.key;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: PopSemiBol.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: entry.value.map((vibe) {
                          final sel = c.selectedVibes.contains(vibe);
                          return GestureDetector(
                            onTap: () => c.toggleVibe(vibe),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 9.h,
                              ),
                              decoration: BoxDecoration(
                                color: sel
                                    ? const Color(0xFFE8F4F2)
                                    : const Color(0xFFF1F1F1),
                                borderRadius: BorderRadius.circular(30.r),
                                border: Border.all(
                                  color: sel
                                      ? AppColors.colorGLColor
                                      : Colors.transparent,
                                  width: 1.2,
                                ),
                              ),
                              child: Text(
                                vibe,
                                style: PopSemiBol.copyWith(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: sel
                                      ? AppColors.colorGLColor
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 20.h),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
