import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../app/modules/HomeState/controllers/home_state_controller.dart';
import '../core/constant/styles.dart';

Widget homeState(HomeStateController controller) {
  return Obx(
        () => Container(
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
          /// ── Header ─────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Live Crowd Insights",
                  style: InterSemiBold.copyWith(fontSize: 18, color: Colors.black)),
              Row(
                children: [
                  const Icon(Icons.people, size: 16, color: Colors.black54),
                  const SizedBox(width: 4),
                  Text("Active ", style: TextStyle(color: Colors.black54, fontSize: 13)),
                  Text("${controller.activeUsers.value}",
                      style: const TextStyle(
                          color: Color(0xFF2E9D6F),
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),

          /// ── LIVE Badge ──────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0XFF7A9B63),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text("LIVE",
                    style: InterSemi.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Text("Updated 2 min ago",
                  style: InterLight.copyWith(
                      fontSize: 11, color: Colors.grey.shade500)),
            ],
          ),

          const SizedBox(height: 20),

          /// ── Charts Row ──────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Gender Pie with Legend
              Expanded(
                flex: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Gender Distribution",
                        style: InterSemiB.copyWith(fontSize: 13)),
                    const SizedBox(height: 10),

                    /// Pie Chart
                    SizedBox(
                      height: 130,
                      child: PieChart(
                        PieChartData(
                          centerSpaceRadius: 42,
                          sectionsSpace: 0,
                          startDegreeOffset: 250,
                          sections: [
                            PieChartSectionData(
                              value: 45,
                              color: const Color(0xFFD9A6A0),
                              radius: 28,
                              showTitle: true,
                              title: "45",
                              titleStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            PieChartSectionData(
                              value: 8,
                              color: const Color(0xFF9FA8DA),
                              radius: 28,
                              showTitle: true,
                              title: "8",
                              titleStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            PieChartSectionData(
                              value: 47,
                              color: const Color(0xFF8FB7BE),
                              radius: 28,
                              showTitle: true,
                              title: "47",
                              titleStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    /// ── Dot Legend ──────────────────────────────
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _legendDot(const Color(0xFF8FB7BE), "Male  "),
                        _legendDot(const Color(0xFFD9A6A0), "Female  "),
                        _legendDot(const Color(0xFF9FA8DA), "Other"),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              /// Age Groups Segmented Bars
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Age Groups", style: InterSemiB.copyWith(fontSize: 13)),
                    const SizedBox(height: 12),
                    _ageSegment("18-24", "35%", "35", const Color(0xFF62888E)),
                    const SizedBox(height: 8),
                    _ageSegment("25-30", "45%", "45", const Color(0xFF6F8F95)),
                    const SizedBox(height: 8),
                    _ageSegment("31-40", "20%", "20", const Color(0xFF7E84B5)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// ── Dot Legend Item ─────────────────────────────────────────────────────────
Widget _legendDot(Color color, String label) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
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

/// ── Age Segment Bar ─────────────────────────────────────────────────────────
Widget _ageSegment(String label, String percent, String count, Color color) {
  return Container(
    height: 30,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      children: [
        // Label Part
        Container(
          width: 55,
          alignment: Alignment.center,
          color: color,
          child: Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
        ),
        // Percent Part
        Expanded(
          child: Container(
            alignment: Alignment.center,
            color: color.withOpacity(0.2),
            child: Text(percent,
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
          ),
        ),
        // Count Part
        Container(
          width: 35,
          alignment: Alignment.center,
          color: color.withOpacity(0.4),
          child: Text(count,
              style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
        ),
      ],
    ),
  );
}