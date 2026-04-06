import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/normal_screens/home/active/weddingdetail_vc.dart';
import '../../../theme/app_style.dart';
import 'filter_screen.dart';
 // ✅ ADD THIS

class InspireScreen extends StatefulWidget {
  final VoidCallback onSearch;
  final VoidCallback onSelectPlan;
  const InspireScreen({super.key, required this.onSearch,required this.onSelectPlan});

  @override
  State<InspireScreen> createState() => _InspireScreenState();
}

class _InspireScreenState extends State<InspireScreen> {

  final List<Map<String, dynamic>> _cards = [
    {
      'name': 'Riya & Ashish',
      'description':
      'Ashish & Riya had dreamy temple style decor with a modern flair',
      'location': 'Hyderabad',
      'image': 'assets/images/Riya & Ashish1.PNG',
    },
    {
      'name': 'Rita & Ashutosh',
      'description':
      'Ashu & Rita had wedding ceremony at Srinath Ji Vihar Indore',
      'location': 'Indore',
      'image': 'assets/images/Riya & Ashish1.PNG',
    },
  ];

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  TextStyle txt(double size,
      {FontWeight weight = FontWeight.w400,
        Color color = const Color(0xFF4A3A3A)}) {
    return GoogleFonts.cormorant(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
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
                        'Inspire',
                        style: txt(22,
                            weight: FontWeight.w600,
                            color: dark ? Colors.white : AppStyle.black),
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

            /// 🔍 SEARCH + FILTER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [

                  /// SEARCH
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onSearch,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: dark
                              ? const Color(0xFF1E1E1E)
                              : AppStyle.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search,
                                color: AppStyle.white, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Search Real Wedding',
                              style: txt(14,
                                  color: AppStyle.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  /// FILTER
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FilterScreen(
                            onBack: () => Navigator.pop(context),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/Filter.png',
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Filter',
                            style: txt(14,
                                color: AppStyle.black),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// 📸 CARDS
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _cards.length,
                itemBuilder: (context, i) {
                  return _buildCard(_cards[i], i);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔥 CARD WITH NAVIGATION
  Widget _buildCard(Map item, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailScreen(
              onBack: () => Navigator.pop(context),
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: Column(
          children: [

            /// IMAGE + OVERLAY
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    item["image"],
                    height: 260,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.25),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),

                /// TEXT OVERLAY
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding:
                    const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        Text(item["name"],
                            style: txt(16,
                                weight: FontWeight.w600)),

                        const SizedBox(height: 4),

                        Text(item["description"],
                            style: txt(13)),

                        const SizedBox(height: 6),

                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 14,
                                color: AppStyle.primary),
                            const SizedBox(width: 4),
                            Text(item["location"],
                                style: txt(13)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            /// FEATURE STRIP
            Container(
              width: double.infinity,
              padding:
              const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                    Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
                children: [
                  _feature(Icons.home_outlined, "Venue"),
                  _feature(Icons.people_alt_outlined, "Guests"),
                  _feature(Icons.camera_alt_outlined, "Shoot"),
                ],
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
        Icon(icon,
            size: 16, color: AppStyle.primary),
        const SizedBox(width: 4),
        Text(text,
            style: txt(12,
                color: AppStyle.primary)),
      ],
    );
  }
}