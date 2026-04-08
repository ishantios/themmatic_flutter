import 'package:flutter/material.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const TextField(
              decoration: InputDecoration(
                hintText: 'Search cafes, bars, lounges, artists...',
                hintStyle: TextStyle(color: Colors.black54, fontSize: 14),
                border: InputBorder.none,
                contentPadding:
                EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),

          /// Category Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildCategoryItem("All", isSelected: true),
                _buildCategoryItem("Cafes"),
                _buildCategoryItem("Bars"),
                _buildCategoryItem("Lounges"),
                _buildCategoryItem("Artists"),
                _buildCategoryItem("Events"),
              ],
            ),
          ),

          const Divider(thickness: 1, height: 20),

          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "Trending in Indore",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          /// Grid of Items
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.1,
              children: [
                _buildTrendingCard(
                  "Josh's Dive Bar",
                  "Enjoy Drink",
                  "assets/image/JoshsDiveBar.jpg",   // ← real image
                ),
                _buildTrendingCard(
                  "Karan Aujala",
                  "Enjoy Concert",
                  "assets/image/Karan Aujala.jpg",       // ← real image
                ),
                _buildTrendingCard(
                  "Music Jamming Sundown Live",
                  "Event • Music",
                  "assets/image/Music Jamming.jpg",      // ← real image
                ),
                _buildTrendingCard(
                  "Chase Sapphire Lounge",
                  "Enjoy Services",
                  "assets/image/Chase Sapphire.jpg",     // ← real image
                ),
                _buildTrendingCard(
                  "Namo Sandwitch",
                  "Restaurant • 6 Km",
                  "assets/image/Namo Sandwitch.jpg",     // ← real image
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String title, {bool isSelected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: isSelected
            ? const Border(
            bottom: BorderSide(color: Color(0xFF004D40), width: 3))
            : null,
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildTrendingCard(String title, String subtitle, String imagePath) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
            child: Image.asset(           // ← Image.asset instead of Image.network
              imagePath,
              width: 70,
              height: double.infinity,
              fit: BoxFit.cover,          // ← covers the area nicely
              errorBuilder: (context, error, stackTrace) =>
                  Container(
                    width: 70,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style:
                  const TextStyle(color: Colors.grey, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
