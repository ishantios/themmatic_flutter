import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/theme/app_style.dart';

class PlanScreen extends StatefulWidget {
  final VoidCallback onSelectPlan;


  const PlanScreen({super.key, required this.onSelectPlan});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  int _selectedTab = 0;

  final List<String> _tabs = [
    'Ganesh Poojan',
    'Haldi',
    'Mehandi',
    'Sangeet',
    'Cocktail',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          children: [

            /// 🔝 HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const SizedBox(width: 36),

                  Expanded(
                    child: Center(
                      child: Text(
                        'Plan',
                        style: GoogleFonts.cormorant(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: AppStyle.primary,
                        ),
                      ),
                    ),
                  ),

                  Row(
                    children: [
                      const Icon(Icons.search,
                          color: AppStyle.primary, size: 26),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap:widget.onSelectPlan,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppStyle.primary, width: 1.5),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Icon(Icons.add,
                              size: 18, color: AppStyle.primary),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            /// 🧾 TABS
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _tabs.length,
                separatorBuilder: (_, __) =>
                const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final active = index == _selectedTab;

                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedTab = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: active
                            ? null
                            : AppStyle.tabdeselect,
                        gradient: active
                            ? const LinearGradient(
                          colors: [
                            Color(0xFFE57373),
                            Color(0xFFF06292)
                          ],
                        )
                            : null,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _tabs[index],
                        style: GoogleFonts.cormorant(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? Colors.white
                              : const Color(0xFF78533C),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            /// 📦 CARDS
            Expanded(
              child: ListView(
                padding:
                const EdgeInsets.symmetric(horizontal: 16),
                children: [

                  _PlanCard(
                    title: 'Sangeet Glam',
                    tag: 'Popular',
                    image: 'assets/images/plan_card1.png',
                    onTap: widget.onSelectPlan,
                    features: const [
                      'Indoor Stage',
                      '200 Guests',
                      'Live Music'
                    ],
                  ),

                  _PlanCard(
                    title: 'Tactorete Reception',
                    tag: 'Premium',
                    image: 'assets/images/plan_card1.png',
                    onTap: widget.onSelectPlan,
                    features: const [
                      'Indoor Stage',
                      '200 Guests',
                      'Fine Dining'
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String tag;
  final String image;
  final VoidCallback onTap;
  final List<String> features;

  const _PlanCard({
    required this.title,
    required this.tag,
    required this.image,
    required this.onTap,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [

            /// IMAGE
            Image.asset(
              image,
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
            ),

            /// OVERLAY
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.88),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// TITLE + BUTTON
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: GoogleFonts.cormorant(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppStyle.listtextColor,
                            ),
                          ),
                        ),

                        GestureDetector(
                          onTap: onTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppStyle.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Select the Plan',
                              style: GoogleFonts.cormorant(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '• Used in Wedding',
                      style: GoogleFonts.cormorant(
                        fontSize: 14,
                        color: AppStyle.listtextColor,
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// ✅ WHITE FEATURE ROW
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          _feature(Icons.home_outlined,
                              features[0]),
                          _feature(Icons.people_alt_outlined,
                              features[1]),
                          _feature(Icons.music_note_outlined,
                              features[2]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// TAG
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      tag == "Popular"
                          ? Icons.star
                          : Icons.workspace_premium,
                      size: 14,
                      color: tag == "Popular"
                          ? Colors.orange
                          : Colors.pink,
                    ),
                    const SizedBox(width: 4),
                    Text(tag,
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.pinkAccent),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.cormorant(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}