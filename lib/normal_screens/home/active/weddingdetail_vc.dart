import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DetailScreen extends StatelessWidget {
  final VoidCallback onBack;

   DetailScreen({super.key, required this.onBack});

  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFF6EFF1);

  TextStyle txt(double size,
      {FontWeight weight = FontWeight.w400,
        Color color = const Color(0xFF4A3A3A)}) {
    return GoogleFonts.cormorant(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  final List<String> tags = [
    "Bridal Veil",
    "Bride holding veil shot",
    "Bride in veil",
    "Bride in veil shot",
    "Bride under veil",
    "Bridal with Veil",
    "Bride with veil shot",
    "Bright red lehenga",
    "Dupatta as veil",
    "Lehenga with pockets",
    "Red Lehanga",
    "Sheer Veil",
    "Veil",
    "Veil dupatta",
    "Bridal portraits",
    "Wedding"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// 🔝 HEADER
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: onBack,
                      child: const Icon(Icons.arrow_back_ios_new,
                          color: primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Text("Detail",
                        style: txt(22, weight: FontWeight.w600)),
                  ],
                ),
              ),

              /// 🖼 MAIN IMAGE (FIXED HEIGHT)
              ClipRRect(
                borderRadius: BorderRadius.circular(0),
                child: Image.asset(
                  "assets/images/Rectangle 19410.png",
                  height: 340, // 🔥 FIXED
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 14),

              /// ⏱ UPLOAD INFO
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(Icons.access_time,
                        size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      "Uploaded 7 months ago",
                      style: txt(13, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              /// 🏷 TITLE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text("Photo Tags",
                    style: txt(20, weight: FontWeight.w600)),
              ),

              const SizedBox(height: 10),

              /// 🏷 TAGS (IMPROVED DESIGN)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: primary.withOpacity(0.35),
                        ),
                      ),
                      child: Text(
                        tag,
                        style: txt(13),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 22),

              /// 📸 MORE PHOTOS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "View More photos from this Real Wedding",
                  style: txt(16, weight: FontWeight.w600),
                ),
              ),

              const SizedBox(height: 12),

              /// 🔹 SMALL IMAGES
              SizedBox(
                height: 85,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      "assets/images/Rectangle 19410.png",
                      width: 85,
                      height: 85,
                      fit: BoxFit.cover,
                    ),
                  ),
                  separatorBuilder: (_, __) =>
                  const SizedBox(width: 10),
                  itemCount: 3,
                ),
              ),

              const SizedBox(height: 20),

              /// 📸 SIMILAR TITLE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "Browse Similar Photos",
                  style: txt(16, weight: FontWeight.w600),
                ),
              ),

              const SizedBox(height: 10),

              /// 🔲 GRID (FIXED RATIO)
              GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 5,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.75, // 🔥 FIXED
                ),
                itemBuilder: (_, i) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      "assets/images/Rectangle 19410.png",
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}