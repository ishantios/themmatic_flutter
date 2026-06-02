import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../app/modules/social/controllers/social_controller.dart';
import '../core/constant/styles.dart';

class HomeStateWidget extends StatefulWidget {
  final String socialId;
  const HomeStateWidget({super.key, required this.socialId});

  @override
  State<HomeStateWidget> createState() => _HomeStateWidgetState();
}

class _HomeStateWidgetState extends State<HomeStateWidget> {
  final sc = Get.find<SocialController>();

  @override
  void initState() {
    super.initState();
    // ✅ Sirf fallback — controller ne already fetch kar liya
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!sc.socialMetaMap.containsKey(widget.socialId) ||
          !sc.activeUserDemographics.containsKey(widget.socialId)) {
        debugPrint('⚡ Fallback fetch: ${widget.socialId}');
        sc.fetchSocialMeta(widget.socialId);
        sc.fetchActiveUsers(widget.socialId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final meta     = sc.socialMetaMap[widget.socialId];
      final computed = sc.activeUserDemographics[widget.socialId];
      final isLoading =
          meta == null && computed == null && sc.isMetaLoading.value;

      if (isLoading) {
        return Container(
          margin: const EdgeInsets.all(16),
          height: 220,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F0F9),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      final liveActivity =
          meta?['live_activity'] as Map<String, dynamic>? ?? {};
      final peakTimes =
          meta?['peak_times'] as Map<String, dynamic>? ?? {};

      final int totalActive = sc.activeUserMap[widget.socialId]
          ?? (liveActivity['active_users'] as int? ?? 0);

      final metaDemographics =
      meta?['demographics'] as Map<String, dynamic>?;
      final metaGender = metaDemographics?['gender_distribution']
      as Map<String, dynamic>?;
      final computedGender =
      computed?['gender'] as Map<String, dynamic>?;
      final genderDist = metaGender ?? computedGender ?? {};

      final double male   = (genderDist['male']   as num?)?.toDouble() ?? 0;
      final double female = (genderDist['female'] as num?)?.toDouble() ?? 0;
      final double other  = (genderDist['other']  as num?)?.toDouble() ?? 0;

      final metaAge =
      metaDemographics?['age_groups'] as Map<String, dynamic>?;
      final computedAge = computed?['age'] as Map<String, dynamic>?;
      final ageGroupsMap = metaAge ?? computedAge ?? {};

      final int age1824 = (ageGroupsMap['18-24'] as num?)?.toInt() ?? 0;
      final int age2534 = (ageGroupsMap['25-34'] as num?)?.toInt() ?? 0;
      final int age3544 = (ageGroupsMap['35-44'] as num?)?.toInt() ?? 0;
      final int age45p  = (ageGroupsMap['45+']   as num?)?.toInt() ?? 0;
      final int totalInGroups = age1824 + age2534 + age3544 + age45p;

      int pct(int count) =>
          totalInGroups > 0 ? ((count / totalInGroups) * 100).round() : 0;

      final String busiestDay  = peakTimes['busiest_day']  as String? ?? '';
      final String busiestHour = peakTimes['busiest_hour'] as String? ?? '';

      final bool hasGenderData = (male + female + other) > 0;

      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFFF2F0F9), Color(0xFFF9F8FD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ─────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Live Crowd Insights",
                  style: InterSemiBold.copyWith(
                      fontSize: 18, color: Colors.black),
                ),
                Row(
                  children: [
                    const Icon(Icons.people,
                        size: 16, color: Colors.black54),
                    const SizedBox(width: 4),
                    Text("Active ",
                        style: TextStyle(
                            color: Colors.black54, fontSize: 13)),
                    Text(
                      "$totalActive",
                      style: const TextStyle(
                        color: Color(0xFF2E9D6F),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 6),

            // ── LIVE Badge ──────────────────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7A9B63),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.circle,
                          size: 6, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        "LIVE",
                        style: InterSemi.copyWith(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  busiestDay.isNotEmpty
                      ? 'Busiest: $busiestDay'
                      '${busiestHour.isNotEmpty ? " at $busiestHour" : ""}'
                      : 'Updated live',
                  style: InterLight.copyWith(
                      fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Charts Row ──────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Gender Pie ────────────────────────────────────
                Expanded(
                  flex: 8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Gender Distribution",
                          style: InterSemiB.copyWith(fontSize: 13)),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 130,
                        child: hasGenderData
                            ? PieChart(
                          PieChartData(
                            centerSpaceRadius: 42,
                            sectionsSpace: 0,
                            startDegreeOffset: 250,
                            sections: [
                              _pieSection(
                                  female,
                                  const Color(0xFFD9A6A0)),
                              _pieSection(
                                  other,
                                  const Color(0xFF9FA8DA)),
                              _pieSection(
                                  male,
                                  const Color(0xFF8FB7BE)),
                            ],
                          ),
                        )
                            : const Center(
                          child: Text(
                            'No data',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.black38),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceEvenly,
                        children: [
                          _legendDot(
                              const Color(0xFF8FB7BE), "Male"),
                          _legendDot(
                              const Color(0xFFD9A6A0), "Female"),
                          _legendDot(
                              const Color(0xFF9FA8DA), "Other"),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // ── Age Bars ──────────────────────────────────────
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Age Groups",
                          style: InterSemiB.copyWith(fontSize: 13)),
                      const SizedBox(height: 12),
                      totalInGroups == 0
                          ? const Text(
                        'No data',
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.black38),
                      )
                          : Column(
                        children: [
                          _ageSegment(
                              "18-24",
                              "${pct(age1824)}%",
                              "$age1824",
                              const Color(0xFF62888E)),
                          const SizedBox(height: 8),
                          _ageSegment(
                              "25-34",
                              "${pct(age2534)}%",
                              "$age2534",
                              const Color(0xFF6F8F95)),
                          const SizedBox(height: 8),
                          _ageSegment(
                              "35-44",
                              "${pct(age3544)}%",
                              "$age3544",
                              const Color(0xFF7E84B5)),
                          const SizedBox(height: 8),
                          _ageSegment(
                              "45+",
                              "${pct(age45p)}%",
                              "$age45p",
                              const Color(0xFF8E7B9E)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────

PieChartSectionData _pieSection(double val, Color col) {
  return PieChartSectionData(
    value: val > 0 ? val : 0.001,
    color: col,
    radius: 28,
    showTitle: val > 0,
    title: val > 0 ? "${val.toInt()}" : '',
    titleStyle: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.bold,
      color: Colors.black,
    ),
  );
}

Widget _legendDot(Color color, String label) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration:
        BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 2),
      Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          color: Colors.black54,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}

Widget _ageSegment(
    String label, String percent, String count, Color color) {
  return Container(
    height: 30,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      children: [
        Container(
          width: 55,
          alignment: Alignment.center,
          color: color,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Container(
            alignment: Alignment.center,
            color: color.withOpacity(0.2),
            child: Text(
              percent,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ),
        Container(
          width: 35,
          alignment: Alignment.center,
          color: color.withOpacity(0.4),
          child: Text(
            count,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    ),
  );
}