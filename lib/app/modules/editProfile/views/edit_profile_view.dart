// lib/app/modules/edit_profile/views/edit_profile_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tap/core/constant/appcolors.dart';
import '../../../../core/constant/styles.dart';
import '../../../../widget/dob_picker_view.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  // ── Photo source bottom sheet (matches Figma design) ──────────────
  void _showPhotoSheet(BuildContext context, int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 30.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Add Photos",
                    style: PopMed.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(Icons.close, size: 22.sp, color: Colors.black),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                "Try to find ones that show off your smile.",
                style: RegReg.copyWith(fontSize: 13.sp, color: Colors.grey.shade600),
              ),
              SizedBox(height: 24.h),

              // ── Camera option ────────────────────────────────────────
              GestureDetector(
                onTap: () async {
                  Get.back();
                  await controller.pickPhoto(index, ImageSource.camera);
                },
                child: Row(
                  children: [
                    Container(
                      width: 48.w,
                      height: 48.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.black87,
                        size: 22.sp,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Text(
                      "Camera",
                      style: PopMed.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: const Divider(height: 1, color: Color(0xFFEEEEEE)),
              ),

              // ── Media / Gallery option ───────────────────────────────
              GestureDetector(
                onTap: () async {
                  Get.back();
                  await controller.pickPhoto(index, ImageSource.gallery);
                },
                child: Row(
                  children: [
                    Container(
                      width: 48.w,
                      height: 48.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.image_outlined,
                        color: Colors.black87,
                        size: 22.sp,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Media",
                          style: PopMed.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "Share photos and videos",
                          style: RegReg.copyWith(
                            fontSize: 12.sp,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.only(top: 14.h),
                child: const Divider(height: 1, color: Color(0xFFEEEEEE)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showProfessionBottomSheet(BuildContext context) {
    final TextEditingController searchController = TextEditingController();
    searchController.text = controller.searchQuery.value;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                height: 520.h,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text("Select Profession", style: SemiPop),
                    SizedBox(height: 14.h),
                    TextField(
                      controller: searchController,
                      onChanged: (val) {
                        controller.searchQuery.value = val;
                        setState(() {});
                      },
                      style: RegReg,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: const BorderSide(color: Color(0xFF525252)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: const BorderSide(color: Color(0xFF525252)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: const BorderSide(color: Color(0xFF525252)),
                        ),
                        hintText: "Search profession...",
                        hintStyle: RegReg,
                        prefixIcon: Icon(Icons.search, size: 20.sp),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 12.h,
                          horizontal: 14.w,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Expanded(
                      child: Obx(() => ListView.builder(
                        itemCount: controller.filteredProfessions.length,
                        itemBuilder: (context, index) {
                          final profession = controller.filteredProfessions[index];
                          final isSelected =
                              controller.selectedProfession.value == profession['name'];
                          return GestureDetector(
                            onTap: () {
                              controller.selectedProfession.value = profession['name']!;
                              setState(() {});
                            },
                            child: Container(
                              margin: EdgeInsets.only(bottom: 8.h),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 10.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEEDEF),
                                borderRadius: BorderRadius.circular(6.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF593674).withOpacity(0.26),
                                    offset: const Offset(0, 1),
                                    blurRadius: 3,
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 32.w,
                                    height: 32.h,
                                    child: Center(
                                      child: Text(
                                        profession['icon']!,
                                        style: TextStyle(fontSize: 22.sp),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Text(
                                      profession['name']!,
                                      style: RegReg.copyWith(
                                        color: const Color(0xFF525252),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 18.w,
                                    height: 18.h,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF20A090)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10.r),
                                      border: isSelected
                                          ? Border.all(color: const Color(0xFF20A090), width: 1.5)
                                          : Border.all(color: const Color(0xFFB0B0B0), width: 1.5),
                                    ),
                                    child: isSelected
                                        ? Icon(Icons.check, size: 12.sp, color: Colors.white)
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )),
                    ),
                    SizedBox(height: 16.h),
                    GestureDetector(
                      onTap: () {
                        controller.searchQuery.value = '';
                        searchController.clear();
                        Get.back();
                      },
                      child: Container(
                        height: 50.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE07A5F),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Center(child: Text("Update", style: PopMediu)),
                      ),
                    ),
                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(56.h),
        child: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          title: Padding(
            padding: EdgeInsets.only(left: 16.w),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(Icons.arrow_back_ios_new, size: 18.sp, color: Colors.black),
                ),
                SizedBox(width: 10.w),
                Text(
                  "Edit Profile",
                  style: SemiPop.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Photo Grid ─────────────────────────────────────────
              Padding(
                padding: EdgeInsets.all(12.r),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 10.h,
                  crossAxisSpacing: 10.w,
                  children: List.generate(4, (index) {
                    return Obx(() {
                      final photo = controller.photos[index];
                      return GestureDetector(
                        // ← now opens camera/media sheet instead of direct gallery
                        onTap: () => _showPhotoSheet(context, index),
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEEDEF),
                                borderRadius: BorderRadius.circular(12.r),
                                image: photo != null
                                    ? DecorationImage(
                                  image: FileImage(photo),
                                  fit: BoxFit.cover,
                                )
                                    : null,
                              ),
                              child: photo == null
                                  ? Center(
                                child: Container(
                                  height: 41.h,
                                  width: 41.w,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF2F5D62),
                                  ),
                                  child: Icon(Icons.add, size: 20.sp, color: Colors.white),
                                ),
                              )
                                  : null,
                            ),
                            if (photo != null)
                              Positioned(
                                top: 6.h,
                                right: 6.w,
                                child: GestureDetector(
                                  onTap: () => controller.removePhoto(index),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: EdgeInsets.all(4.r),
                                    child: Icon(Icons.close, size: 18.sp, color: Colors.white),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    });
                  }),
                ),
              ),

              // ── Full Name ──────────────────────────────────────────
              Padding(padding: EdgeInsets.only(left: 21.w), child: Text("Full Name", style: PopMed)),
              SizedBox(height: 10.h),
              Padding(
                padding: EdgeInsets.only(left: 21.w),
                child: SizedBox(
                  height: 50.h,
                  width: 333.w,
                  child: TextField(
                    keyboardType: TextInputType.text,
                    controller: controller.nameController,
                    style: RegReg,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        borderSide: const BorderSide(color: Color(0xFF525252)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        borderSide: const BorderSide(color: Color(0xFF525252)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        borderSide: const BorderSide(color: Color(0xFF525252)),
                      ),
                      hintText: "Enter Name",
                      hintStyle: RegReg,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.h),

              // ── Profession ─────────────────────────────────────────
              Padding(padding: EdgeInsets.only(left: 21.w), child: Text("Profession", style: PopMed)),
              SizedBox(height: 10.h),
              Padding(
                padding: EdgeInsets.only(left: 21.w),
                child: GestureDetector(
                  onTap: () => _showProfessionBottomSheet(context),
                  child: Container(
                    height: 50.h,
                    width: 333.w,
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFFFF),
                      border: Border.all(color: const Color(0xFF525252)),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Obx(() => Text(
                            controller.selectedProfession.value.isEmpty
                                ? "Select Profession"
                                : controller.selectedProfession.value,
                            style: RegReg.copyWith(
                              color: controller.selectedProfession.value.isEmpty
                                  ? const Color(0xFF9E9E9E)
                                  : AppColors.colorBlack,
                            ),
                            overflow: TextOverflow.ellipsis,
                          )),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            size: 22.sp, color: AppColors.colorBlack),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.h),

              // ── About Me ───────────────────────────────────────────
              Padding(padding: EdgeInsets.only(left: 21.w), child: Text("About Me", style: PopMed)),
              SizedBox(height: 10.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 21.w),
                child: TextField(
                  controller: controller.aboutController,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  style: RegReg,
                  decoration: InputDecoration(
                    hintText: "Tell something about yourself",
                    hintStyle: RegReg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: const BorderSide(color: Color(0xFF525252)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: const BorderSide(color: Color(0xFF525252)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: const BorderSide(color: Color(0xFF525252)),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.h),

              // ── Profile Rows ───────────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _profileRow(title: "Gender",              value: controller.gender,       route: Routes.updateGender),
                  _profileRow(title: "Relationship Status", value: controller.relationship, route: Routes.updateRelation),
                  _profileRow(title: "Personality",         value: controller.personality,  route: Routes.updatePersonality),

                  _profileRowList(
                    title: "Vibes",
                    value: controller.selectedVibesList,
                    route: Routes.updateVibes,
                  ),

                  // ── Date of Birth ──────────────────────────────────
                  Obx(() => Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    child: GestureDetector(
                      onTap: () async {
                        DateTime? existingDate;
                        if (controller.selectedDate.value.isNotEmpty) {
                          try {
                            final parts = controller.selectedDate.value.split(' ');
                            final monthNames = [
                              'January','February','March','April','May','June',
                              'July','August','September','October','November','December'
                            ];
                            final month = monthNames.indexWhere(
                                    (m) => m.toLowerCase() == parts[0].toLowerCase()) + 1;
                            final day  = int.parse(parts[1].replaceAll(',', ''));
                            final year = int.parse(parts[2]);
                            existingDate = DateTime(year, month, day);
                          } catch (_) {}
                        }
                        final result = await Get.to(
                              () => DobPickerScreen(initialDate: existingDate),
                        );
                        if (result != null && result is DateTime) {
                          controller.updateDobFromDate(result);
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Date of Birth", style: PopMed),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                controller.selectedDate.value.isEmpty
                                    ? "Not set"
                                    : controller.selectedDate.value,
                                style: PopMed,
                              ),
                              SizedBox(width: 5.w),
                              Icon(Icons.arrow_forward_ios, size: 15.sp),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),

                  // ── Language Known ─────────────────────────────────
                  Obx(() => Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    child: GestureDetector(
                      onTap: () => Get.toNamed(Routes.updateLanguage),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Language Known", style: PopMed),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Flexible(
                                  child: Text(
                                    controller.language.isEmpty
                                        ? 'Select'
                                        : controller.language.first,
                                    style: PopMed,
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                                SizedBox(width: 5.w),
                                Padding(
                                  padding: EdgeInsets.only(top: 2.h),
                                  child: Icon(Icons.arrow_forward_ios, size: 15.sp),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),

                  _profileRow(title: "Habit", value: controller.smoke, route: Routes.updateHabits),
                ],
              ),

              SizedBox(height: 5.h),

              // ── Social Media ───────────────────────────────────────
              Padding(padding: EdgeInsets.only(left: 21.w), child: Text("Social Media", style: PopMed)),
              SizedBox(height: 15.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Obx(() => Column(
                  children: List.generate(controller.socialList.length, (index) {
                    final item = controller.socialList[index];
                    final textController = TextEditingController(text: item['url']);
                    textController.selection = TextSelection.fromPosition(
                      TextPosition(offset: textController.text.length),
                    );
                    return Padding(
                      padding: EdgeInsets.only(bottom: 15.h),
                      child: Row(
                        children: [
                          Container(
                            height: 35.h,
                            width: 35.w,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2F5D62),
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Padding(
                                padding: EdgeInsets.all(8.r),
                                child: Image.asset(item["image"]!, fit: BoxFit.contain),
                              ),
                            ),
                          ),
                          SizedBox(width: 15.w),
                          Expanded(
                            child: Container(
                              height: 48.h,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: const Color(0xFF525252), width: 1),
                              ),
                              child: TextField(
                                controller: textController,
                                style: RegReg,
                                keyboardType: TextInputType.url,
                                onChanged: (val) => controller.updateSocialLink(index, val),
                                decoration: InputDecoration(
                                  hintText: 'Paste your ${item['key']} link',
                                  hintStyle: RegReg.copyWith(color: Colors.grey.shade400),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 15.w,
                                    vertical: 12.h,
                                  ),
                                  suffixIcon: (item['url'] ?? '').isNotEmpty
                                      ? GestureDetector(
                                    onTap: () {
                                      controller.updateSocialLink(index, '');
                                      textController.clear();
                                    },
                                    child: Icon(Icons.close, size: 16.sp, color: Colors.grey),
                                  )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                )),
              ),

              // ── Save Button ────────────────────────────────────────
              Obx(() {
                final isSaving = Get.find<ProfileController>().isLoading.value;
                return GestureDetector(
                  onTap: isSaving
                      ? null
                      : () async {
                    await controller.saveProfile();
                    if (!Get.find<ProfileController>().isLoading.value) {
                      Get.offNamed(Routes.profile);
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.all(12.r),
                    child: Container(
                      height: 48.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isSaving
                            ? const Color(0xFFE07A5F).withOpacity(0.6)
                            : const Color(0xFFE07A5F),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Center(
                        child: isSaving
                            ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : Text("Save", style: PopMediu),
                      ),
                    ),
                  ),
                );
              }),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileRow({
    required String title,
    required RxString value,
    required String route,
  }) {
    return Obx(() => ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
      title: Text(title, style: PopMed),
      trailing: GestureDetector(
        onTap: () => Get.toNamed(route),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value.value.isEmpty ? 'Select' : value.value, style: PopMed),
            SizedBox(width: 5.w),
            Icon(Icons.arrow_forward_ios, size: 15.sp),
          ],
        ),
      ),
    ));
  }

  Widget _profileRowList({
    required String title,
    required RxList<String> value,
    required String route,
  }) {
    return Obx(() => ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
      title: Text(title, style: PopMed),
      trailing: GestureDetector(
        onTap: () => Get.toNamed(route),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 180.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  value.isEmpty ? 'Select' : value.join(', '),
                  style: PopMed,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              SizedBox(width: 5.w),
              Icon(Icons.arrow_forward_ios, size: 15.sp),
            ],
          ),
        ),
      ),
    ));
  }
}

String _monthName(int month) {
  const months = [
    "January", "February", "March",    "April",
    "May",     "June",     "July",     "August",
    "September","October", "November", "December",
  ];
  return months[month - 1];
}