import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/other_profle_controllers.dart';

class OtherProfileView extends GetView<OtherProfileController> {
  const OtherProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final person = controller.person;

    return Scaffold(
      backgroundColor: Colors.white,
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
                  child: Icon(Icons.arrow_back_ios_new,
                      size: 24.sp, color: Colors.black),
                ),
                SizedBox(width: 10.w),
                Text(person.name,
                    style: PopSemiBol.copyWith(color: Colors.black)),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Profile Photo ──────────────────────────────────
                Container(
                  height: 380.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 2)
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20.r),
                    child: _buildPhoto(person.photo),
                  ),
                ),
                SizedBox(height: 25.h),

                // ── Name, Age, Profession ──────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  person.age > 0
                                      ? "${person.name}, ${person.age}"
                                      : person.name,
                                  style: PopSemiBol.copyWith(
                                      fontSize: 24.sp, color: Colors.black),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          if (person.profession.isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            Text(
                              person.profession,
                              style: RegReg.copyWith(
                                  fontSize: 16.sp, color: Colors.grey[600]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // ── Attributes Row ─────────────────────────────────
                if (person.gender.isNotEmpty ||
                    person.relationship.isNotEmpty ||
                    person.personality.isNotEmpty) ...[
                  Row(
                    children: [
                      if (person.gender.isNotEmpty) ...[
                        _attributeItem(
                            person.gender,
                            person.gender.toLowerCase() == 'female' ||
                                person.gender.toLowerCase() == 'woman'
                                ? 'assets/image/Female.png'
                                : 'assets/image/Male.png'),
                        SizedBox(width: 25.w),
                      ],
                      if (person.relationship.isNotEmpty) ...[
                        _attributeItem(person.relationship,
                            'assets/image/single.png'),
                        SizedBox(width: 25.w),
                      ],
                      if (person.personality.isNotEmpty)
                        _attributeItem(
                            person.personality, 'assets/image/introvert.png'),
                    ],
                  ),
                  SizedBox(height: 15.h),
                  const Divider(thickness: 1),
                ],

                // ── About Me ───────────────────────────────────────
                // Only show if non-empty
                if (person.about.isNotEmpty) ...[
                  SizedBox(height: 15.h),
                  Text("About Me",
                      style: PopMed.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                  SizedBox(height: 8.h),
                  Text(
                    person.about,
                    style: RegReg.copyWith(
                        fontSize: 15.sp,
                        color: Colors.black87,
                        fontWeight: FontWeight.w400,
                        height: 1.5),
                  ),
                  SizedBox(height: 15.h),
                  const Divider(thickness: 1),
                ],

                // ── Vibes ──────────────────────────────────────────
                if (person.vibes.isNotEmpty) ...[
                  SizedBox(height: 15.h),
                  Text("Vibes",
                      style: PopMed.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                  SizedBox(height: 12.h),
                  Wrap(
                    spacing: 10.w,
                    runSpacing: 10.h,
                    children: person.vibes.map((v) => _chipItem(v)).toList(),
                  ),
                  SizedBox(height: 15.h),
                  const Divider(thickness: 1),
                ],

                // ── Language Known ─────────────────────────────────
                if (person.languages.isNotEmpty) ...[
                  SizedBox(height: 15.h),
                  Text("Language Known",
                      style: PopMed.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                  SizedBox(height: 12.h),
                  Wrap(
                    spacing: 10.w,
                    runSpacing: 10.h,
                    children:
                    person.languages.map((l) => _chipItem(l)).toList(),
                  ),
                  SizedBox(height: 15.h),
                  const Divider(thickness: 1),
                ],

                // ── Smoke ──────────────────────────────────────────
                if (person.smoke.isNotEmpty) ...[
                  SizedBox(height: 15.h),
                  Text("Smoke",
                      style: PopMed.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                  SizedBox(height: 12.h),
                  _chipItem(person.smoke),
                  SizedBox(height: 15.h),
                  const Divider(thickness: 1),
                ],

                // ── Drink ──────────────────────────────────────────
                if (person.drink.isNotEmpty) ...[
                  SizedBox(height: 15.h),
                  Text("Drink",
                      style: PopMed.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                  SizedBox(height: 12.h),
                  _chipItem(person.drink),
                  SizedBox(height: 15.h),
                  const Divider(thickness: 1),
                ],

                // ── Social Media ───────────────────────────────────
                SizedBox(height: 15.h),
                Text("Social Media",
                    style: PopMed.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black)),
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _socialIcon(Icons.facebook),
                    SizedBox(width: 20.w),
                    _socialImage("assets/image/insta.png"),
                    SizedBox(width: 20.w),
                    _socialImage("assets/image/in.png"),
                    SizedBox(width: 20.w),
                    _socialImage("assets/image/X.png"),
                  ],
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Photo Builder — handles network, file, asset ───────────────────
  Widget _buildPhoto(String photo) {
    if (photo.isEmpty) {
      return Container(
        color: Colors.grey.shade200,
        child: Center(
          child: Icon(Icons.person, size: 80.sp, color: Colors.grey.shade400),
        ),
      );
    }
    if (photo.startsWith('http')) {
      return Image.network(
        photo,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.grey.shade200,
          child: Center(
            child:
            Icon(Icons.person, size: 80.sp, color: Colors.grey.shade400),
          ),
        ),
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return Container(
            color: Colors.grey.shade100,
            child: const Center(
              child: CircularProgressIndicator(color: Color(0xFF2F5D62)),
            ),
          );
        },
      );
    }
    if (photo.startsWith('/')) {
      return Image.file(File(photo), fit: BoxFit.cover);
    }
    return Image.asset(photo, fit: BoxFit.cover);
  }

  Widget _attributeItem(String label, String imagePath) {
    return Row(
      children: [
        Image.asset(imagePath,
            width: 16.w, height: 16.h, fit: BoxFit.contain),
        SizedBox(width: 4.w),
        Text(label, style: PopMed.copyWith(fontSize: 12.sp)),
      ],
    );
  }

  Widget _chipItem(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F5),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(label,
          style: RegReg.copyWith(fontSize: 14.sp, color: Colors.black87)),
    );
  }

  Widget _socialIcon(IconData icon) {
    return Container(
      height: 44.h,
      width: 44.w,
      decoration:
      const BoxDecoration(color: Color(0xFF2F5D62), shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 20.sp),
    );
  }

  Widget _socialImage(String asset) {
    return Container(
      height: 44.h,
      width: 44.w,
      padding: EdgeInsets.all(12.r),
      decoration:
      const BoxDecoration(color: Color(0xFF2F5D62), shape: BoxShape.circle),
      child: Image.asset(asset, color: Colors.white, fit: BoxFit.contain),
    );
  }
}