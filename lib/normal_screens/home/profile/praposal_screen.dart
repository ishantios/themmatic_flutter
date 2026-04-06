import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_style.dart';

class SavedProposalScreen extends StatelessWidget {
  final VoidCallback onBack;

   SavedProposalScreen({super.key, required this.onBack});

  static const primary = AppStyle.primary;
  static const bg = Colors.white;

  TextStyle txt(double size,
      {FontWeight weight = FontWeight.w400,
        Color color = const Color(0xFF4A3A3A)}) {
    return GoogleFonts.cormorant(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  final List<Map<String, dynamic>> proposals = [
    {
      "title": "Ashish & Riya Wedding",
      "date": "Jaipur 25 May 2025",
      "progress": 1.0,
      "desc":
      "Ganesh Poojan · Haldi · Sangeet Glam\nRoyal Reception",
      "image": "assets/images/Rectangle 19410.png",
      "draft": false
    },
    {
      "title": "Haldi & Mehandi Celebration",
      "date": "Jaipur 23 May 2025",
      "progress": 0.6,
      "desc": "Haldi · Mehndi",
      "image": "assets/images/Rectangle 19410.png",
      "draft": true
    },
    {
      "title": "Sangeet Glam Evening",
      "date": "Jaipur 24 May 2025",
      "progress": 0.8,
      "desc": "Indoor stage · Live Music",
      "image": "assets/images/Rectangle 19410.png",
      "draft": false
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [

            /// 🔝 HEADER
            Padding(
              padding:
              const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onBack,
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "My Saved Proposal",
                    style: txt(22,
                        weight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            /// 📜 LIST
            Expanded(
              child: ListView.builder(
                padding:
                const EdgeInsets.symmetric(horizontal: 16),
                itemCount: proposals.length,
                itemBuilder: (_, i) {
                  return _buildCard(proposals[i]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔥 CARD
  Widget _buildCard(Map item) {
    final progress = item["progress"] as double;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [

          /// IMAGE
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(18),
            ),
            child: Image.asset(
              item["image"],
              height: 150,
              width: 120,
              fit: BoxFit.cover,
            ),
          ),

          /// CONTENT
          Expanded(
            child: Padding(
              padding:
              const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  /// TITLE
                  Text(
                    item["title"],
                    style: txt(17,
                        weight: FontWeight.w600),
                  ),

                  const SizedBox(height: 4),

                  /// DATE
                  Text(
                    item["date"],
                    style: txt(13)
                        .copyWith(color: Colors.grey),
                  ),

                  const SizedBox(height: 10),

                  /// PROGRESS HEADER
                  Row(
                    children: [
                      Text("Planning Progress",
                          style: txt(12)),
                      const Spacer(),

                      if (item["draft"])
                        Container(
                          padding:
                          const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3),
                          decoration: BoxDecoration(
                            color:
                            primary.withOpacity(0.15),
                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                          child: Text(
                            "Draft",
                            style: txt(11,
                                weight:
                                FontWeight.w500)
                                .copyWith(
                                color: primary),
                          ),
                        )
                      else
                        Text(
                          "${(progress * 100).toInt()}%",
                          style: txt(12,
                              weight: FontWeight.w600),
                        ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  /// PROGRESS BAR
                  ClipRRect(
                    borderRadius:
                    BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor:
                      const Color(0xFFF1E4E6),
                      valueColor:
                      const AlwaysStoppedAnimation(
                          primary),
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// DESCRIPTION
                  Text(
                    item["desc"],
                    style: txt(12),
                  ),

                  const SizedBox(height: 12),

                  /// BUTTON
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding:
                      const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius:
                        BorderRadius.circular(25),
                        border: Border.all(
                          color:
                          primary.withOpacity(0.4),
                        ),
                      ),
                      child: Text(
                        "View Proposal",
                        style: txt(12,
                            weight:
                            FontWeight.w600)
                            .copyWith(
                            color: primary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}