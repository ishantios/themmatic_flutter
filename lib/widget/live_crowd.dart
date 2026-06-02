import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../app/modules/social/controllers/social_controller.dart';
import '../app/routes/app_pages.dart';

Widget liveCrowdCard(String socialId) {
  final sc = Get.find<SocialController>();

  return Obx(() {
    final meta      = sc.socialMetaMap[socialId];
    final computed  = sc.activeUserDemographics[socialId];
    final isLoading = meta == null && computed == null && sc.isMetaLoading.value;

    // ── Loading State ──────────────────────────────────────────────
    if (isLoading) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28.r),
        ),
        height: 300.h,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    // ── Parse Meta ────────────────────────────────────────────────
    final liveActivity = meta?['live_activity'] as Map<String, dynamic>? ?? {};
    final peakTimes    = meta?['peak_times']   as Map<String, dynamic>? ?? {};

    final int totalActive = sc.activeUserMap[socialId]
        ?? (liveActivity['active_users'] as int? ?? 0);

    final metaDemographics = meta?['demographics'] as Map<String, dynamic>?;

    // Gender
    final metaGender     = metaDemographics?['gender_distribution'] as Map<String, dynamic>?;
    final computedGender = computed?['gender'] as Map<String, dynamic>?;
    final genderDist     = metaGender ?? computedGender ?? {};

    final double male   = (genderDist['male']   as num?)?.toDouble() ?? 0;
    final double female = (genderDist['female'] as num?)?.toDouble() ?? 0;
    final double other  = (genderDist['other']  as num?)?.toDouble() ?? 0;

    // Age groups
    final metaAge      = metaDemographics?['age_groups'] as Map<String, dynamic>?;
    final computedAge  = computed?['age'] as Map<String, dynamic>?;
    final ageGroupsMap = metaAge ?? computedAge ?? {};

    final int age1824 = (ageGroupsMap['18-24'] as num?)?.toInt() ?? 0;
    final int age2534 = (ageGroupsMap['25-34'] as num?)?.toInt() ?? 0;
    final int age3544 = (ageGroupsMap['35-44'] as num?)?.toInt() ?? 0;
    final int age45p  = (ageGroupsMap['45+']   as num?)?.toInt() ?? 0;
    final int totalInGroups = age1824 + age2534 + age3544 + age45p;

    int pct(int count) =>
        totalInGroups > 0 ? ((count / totalInGroups) * 100).round() : 0;

    // Peak times
    final String busiestDay  = peakTimes['busiest_day']  as String? ?? '';
    final String busiestHour = peakTimes['busiest_hour'] as String? ?? '';

    final bool hasGenderData = (male + female + other) > 0;
    final bool hasAgeData    = totalInGroups > 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20.r,
            offset: Offset(0.w, 10.h),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── TOP SECTION ───────────────────────────────────────────
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28.r),
              gradient: const LinearGradient(
                colors: [Color(0xFFF7F3FF), Color(0xFFE8E5F2)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Live Crowd Insights",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        letterSpacing: -0.5.sp,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.people, size: 16.sp, color: Colors.black),
                        SizedBox(width: 4.w),
                        Text("Active ", style: TextStyle(fontSize: 13.sp)),
                        Text(
                          "$totalActive",
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2E9D6F),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 4.h),

                // LIVE Badge
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 4.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7A9B63),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.circle, size: 3.sp, color: Colors.white),
                          SizedBox(width: 4.w),
                          Text(
                            "LIVE",
                            style: TextStyle(
                                fontSize: 8.sp, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      busiestDay.isNotEmpty
                          ? 'Busiest: $busiestDay'
                          '${busiestHour.isNotEmpty ? " at $busiestHour" : ""}'
                          : 'Updated live',
                      style: TextStyle(
                          fontSize: 8.sp, color: Colors.grey.shade500),
                    ),
                  ],
                ),

                SizedBox(height: 4.h),

                // Charts Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Donut Chart ──────────────────────────────
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Gender Distribution",
                              style: TextStyle(fontSize: 13.sp)),
                          SizedBox(height: 10.h),
                          SizedBox(
                            height: 120.h,
                            child: hasGenderData
                                ? PieChart(
                              PieChartData(
                                centerSpaceRadius: 32.r,
                                sectionsSpace: 0.r,
                                startDegreeOffset: 250,
                                sections: [
                                  _section(female,
                                      const Color(0xFFEBBAB5)),
                                  _section(other,
                                      const Color(0xFFA6ADCF)),
                                  _section(male,
                                      const Color(0xFF98C1C9)),
                                ],
                              ),
                            )
                                : Center(
                              child: Column(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.people_outline,
                                      size: 28.sp,
                                      color: Colors.black12),
                                  SizedBox(height: 6.h),
                                  Text(
                                    'Waiting for\ncheck-ins...',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 9.sp,
                                      color: Colors.black26,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceEvenly,
                            children: [
                              _legendDot(
                                  const Color(0xFF98C1C9), "Male"),
                              _legendDot(
                                  const Color(0xFFEBBAB5), "Female"),
                              _legendDot(
                                  const Color(0xFFA6ADCF), "Other"),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: 4.w),

                    // ── Age Bars ─────────────────────────────────
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Age Groups",
                              style: TextStyle(fontSize: 13.sp)),
                          SizedBox(height: 12.h),
                          hasAgeData
                              ? Column(
                            children: [
                              _ageBar(
                                  "18-24",
                                  "${pct(age1824)}%",
                                  "$age1824",
                                  const Color(0xFF5D8289)),
                              SizedBox(height: 8.h),
                              _ageBar(
                                  "25-34",
                                  "${pct(age2534)}%",
                                  "$age2534",
                                  const Color(0xFF5D7B87)),
                              SizedBox(height: 8.h),
                              _ageBar(
                                  "35-44",
                                  "${pct(age3544)}%",
                                  "$age3544",
                                  const Color(0xFF6C7396)),
                              SizedBox(height: 8.h),
                              _ageBar(
                                  "45+",
                                  "${pct(age45p)}%",
                                  "$age45p",
                                  const Color(0xFF8E7B9E)),
                            ],
                          )
                              : Column(
                            children: [
                              _emptyAgeBar("18-24",
                                  const Color(0xFF5D8289)),
                              SizedBox(height: 8.h),
                              _emptyAgeBar("25-34",
                                  const Color(0xFF5D7B87)),
                              SizedBox(height: 8.h),
                              _emptyAgeBar("35-44",
                                  const Color(0xFF6C7396)),
                              SizedBox(height: 8.h),
                              _emptyAgeBar(
                                  "45+", const Color(0xFF8E7B9E)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── BOTTOM SECTION ────────────────────────────────────────
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                _insightRow("🔥", "High activity right now", null,
                    Colors.orange),
                SizedBox(height: 4.h),
                _insightRow(
                    "⭕",
                    "Best time to visit: ",
                    busiestHour.isNotEmpty ? busiestHour : "9-11PM",
                    const Color(0xFF00D193)),
                SizedBox(height: 4.h),
                _insightRow(
                    "👥",
                    "Crowd level: ${totalActive > 50 ? 'High' : totalActive > 20 ? 'Medium' : 'Low'}",
                    null,
                    Colors.black87),
                SizedBox(height: 30.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE07A5F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      final socialModel = sc.socials
                          .firstWhereOrNull((s) => s.id == socialId);
                      if (socialModel != null) {
                        Get.toNamed(
                          Routes.social,
                          arguments: socialModel,
                        );
                      }
                    },
                    child: Text(
                      "View More Stats",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  });
}

// ── Helpers ──────────────────────────────────────────────────────────────────

Widget _legendDot(Color color, String label) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8.w,
        height: 8.h,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      SizedBox(width: 4.w),
      Text(
        label,
        style: TextStyle(
          fontSize: 8.sp,
          color: Colors.black54,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}

PieChartSectionData _section(double val, Color col) {
  return PieChartSectionData(
    value: val > 0 ? val : 0.001,
    color: col,
    radius: 30.r,
    showTitle: val > 0,
    title: val > 0 ? "${val.toInt()}" : '',
    titleStyle: TextStyle(
      fontSize: 12.sp,
      fontWeight: FontWeight.bold,
      color: Colors.black54,
    ),
  );
}

Widget _ageBar(String label, String percent, String count, Color color) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(10.r),
    child: Row(
      children: [
        Expanded(
          flex: 4,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            color: color.withOpacity(0.85),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 8.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            color: color.withOpacity(0.3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(percent,
                    style: TextStyle(
                        fontSize: 8.sp, fontWeight: FontWeight.bold)),
                Text(count,
                    style: TextStyle(
                        fontSize: 8.sp, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

// ── Empty age bar — faded style jab data nahi ────────────────────────────────
Widget _emptyAgeBar(String label, Color color) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(10.r),
    child: Row(
      children: [
        Expanded(
          flex: 4,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            color: color.withOpacity(0.3),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 8.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            color: color.withOpacity(0.08),
            alignment: Alignment.center,
            child: Text(
              '—',
              style: TextStyle(
                fontSize: 8.sp,
                color: Colors.black26,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _insightRow(
    String emoji, String text, String? highlight, Color color) {
  return Row(
    children: [
      Text(emoji, style: TextStyle(fontSize: 14.sp)),
      SizedBox(width: 4.w),
      RichText(
        text: TextSpan(
          style: TextStyle(color: Colors.black, fontSize: 14.sp),
          children: [
            TextSpan(text: text),
            if (highlight != null)
              TextSpan(
                text: highlight,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    ],
  );
}