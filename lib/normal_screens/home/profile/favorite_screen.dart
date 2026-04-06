import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MyFavouritesScreen extends StatelessWidget {
  final VoidCallback onBack;

   MyFavouritesScreen({super.key, required this.onBack});

  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFF4ECEE);

  final List<Map<String, dynamic>> data = [
    {
      "image": "assets/images/Rectangle 19410.png",
      "title": "Riya & Ashish",
      "desc":
      "Ashish & Riya Had Dreamy Temple Style Decor With A Modern Flair",
      "location": "Hyderabad",
      "premium": true,
    },
    {
      "image": "assets/images/Rectangle 19410.png",
      "title": "Riya & Ashish",
      "desc":
      "Ashish & Riya Had Dreamy Temple Style Decor With A Modern Flair",
      "location": "Hyderabad",
      "premium": true,
    },
  ];

  TextStyle txt(double size,
      {FontWeight weight = FontWeight.w400,
        Color color = const Color(0xFF4A3A3A)}) =>
      GoogleFonts.cormorant(
        fontSize: size,
        fontWeight: weight,
        color: color,
      );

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
              const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                    "My Favourites",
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
                itemCount: data.length,
                itemBuilder: (_, i) =>
                    _card(data[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔥 CARD (FIGMA MATCH)
  Widget _card(Map item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [

          /// IMAGE + OVERLAY
          Stack(
            children: [

              /// IMAGE
              ClipRRect(
                borderRadius:
                BorderRadius.circular(20),
                child: Image.asset(
                  item["image"],
                  height: 260,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              /// GRADIENT
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(20),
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

              /// PREMIUM TAG
              if (item["premium"])
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(
                          20),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.diamond,
                          size: 14,
                          color: primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Premium",
                          style: txt(12,
                              weight:
                              FontWeight.w500,
                              color: primary),
                        ),
                      ],
                    ),
                  ),
                ),

              /// GLASS OVERLAY
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius:
                  const BorderRadius.vertical(
                    bottom:
                    Radius.circular(20),
                  ),
                  child: Container(
                    padding:
                    const EdgeInsets.fromLTRB(
                        14, 12, 14, 14),
                    decoration: BoxDecoration(
                      color: Colors.white
                          .withOpacity(0.70),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        /// TITLE
                        Text(
                          item["title"],
                          style: txt(16,
                              weight:
                              FontWeight.w600),
                        ),

                        const SizedBox(height: 4),

                        /// DESC
                        Text(
                          item["desc"],
                          style: txt(13),
                        ),

                        const SizedBox(height: 6),

                        /// LOCATION + HEART
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 14,
                              color: primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item["location"],
                              style: txt(13),
                            ),
                            const Spacer(),

                            /// ❤️ HEART
                            Container(
                              width: 40,
                              height: 40,
                              decoration:
                              BoxDecoration(
                                color: Colors.white,
                                shape:
                                BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors
                                        .black
                                        .withOpacity(
                                        0.2),
                                    blurRadius: 8,
                                  )
                                ],
                              ),
                              child: const Icon(
                                Icons.favorite,
                                color: primary,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          /// FEATURE STRIP
          Container(
            width: double.infinity,
            padding:
            const EdgeInsets.symmetric(
                vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
              const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withOpacity(0.05),
                  blurRadius: 6,
                )
              ],
            ),
            child: Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceEvenly,
              children: [
                _feature(Icons.home_outlined,
                    "Luxury Venue"),
                _feature(Icons.people_alt_outlined,
                    "250 Guests"),
                _feature(Icons.camera_alt_outlined,
                    "Pro Photography"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// FEATURE
  Widget _feature(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon,
            size: 16, color: primary),
        const SizedBox(width: 4),
        Text(
          text,
          style: txt(12, color: primary),
        ),
      ],
    );
  }
}