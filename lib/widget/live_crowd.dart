import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../app/modules/home/controllers/home_controller.dart';
import '../app/routes/app_pages.dart';

Widget liveCrowdCard(HomeController controller) {
  return Obx(
        () => Container(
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
          // ── TOP SECTION ───────────────────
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
                          "${controller.activeUsers.value}",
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
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: const Color(0XFF7A9B63),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.circle, size: 3.sp, color: Colors.white),
                          SizedBox(width: 4.w),
                          Text(
                            "LIVE",
                            style: TextStyle(
                              fontSize: 8.sp,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Updated 2 min ago",
                      style: TextStyle(fontSize: 8.sp, color: Colors.grey.shade500),
                    ),
                  ],
                ),

                SizedBox(height: 4.h),

                // Charts
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Donut Chart
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Gender Distribution", style: TextStyle(fontSize: 13.sp)),
                          SizedBox(height: 10.h),

                          /// Pie Chart (no Stack, no Positioned labels)
                          SizedBox(
                            height: 120.h,
                            child: PieChart(
                              PieChartData(
                                centerSpaceRadius: 32.r,
                                sectionsSpace: 0.r,
                                startDegreeOffset: 250,
                                sections: [
                                  _section(45, const Color(0xFFEBBAB5)),
                                  _section(8, const Color(0xFFA6ADCF)),
                                  _section(47, const Color(0xFF98C1C9)),
                                ],
                              ),
                            ),
                          ),

                          /// ── Dot Legend ──────────────────────────
                          SizedBox(height: 8.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _legendDot(const Color(0xFF98C1C9), "Male "),
                              _legendDot(const Color(0xFFEBBAB5), "Female "),
                              _legendDot(const Color(0xFFA6ADCF), "Other"),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: 4.w),

                    // Age Bars
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Age Groups", style: TextStyle(fontSize: 13.sp)),
                          SizedBox(height: 12.h),
                          _ageBar("18-24", "35%", "35", const Color(0xFF5D8289)),
                          SizedBox(height: 8.h),
                          _ageBar("25-30", "45%", "45", const Color(0xFF5D7B87)),
                          SizedBox(height: 8.h),
                          _ageBar("31-40", "20%", "20", const Color(0xFF6C7396)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── BOTTOM SECTION ──────────────────
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                _insightRow("🔥", "High activity right now", null, Colors.orange),
                SizedBox(height: 4.h),
                _insightRow("⭕", "Best time to visit: ", "9-11PM", const Color(0xFF00D193)),
                SizedBox(height: 4.h),
                _insightRow("👥", "Crowd level: Medium", null, Colors.black87),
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
                    onPressed: () => Get.toNamed(Routes.homeState),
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
    ),
  );
}

// ── Helpers ─────────────────────────────────────

/// Dot Legend Item
Widget _legendDot(Color color, String label) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8.w,
        height: 8.h,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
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
    value: val,
    color: col,
    radius: 30.r,
    title: "${val.toInt()}",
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
                Text(percent, style: TextStyle(fontSize: 8.sp, fontWeight: FontWeight.bold)),
                Text(count, style: TextStyle(fontSize: 8.sp, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _insightRow(String emoji, String text, String? highlight, Color color) {
  return Row(
    children: [
      Text(emoji, style: TextStyle(fontSize: 14.sp)),
      SizedBox(width: 4.w),
      RichText(
        text: TextSpan(
          style: TextStyle(
            color: Colors.black,
            fontSize: 14.sp,
          ),
          children: [
            TextSpan(text: text),
            if (highlight != null)
              TextSpan(
                text: highlight,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}