import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_style.dart';

class SearchScreen extends StatefulWidget {
  final VoidCallback onBack;

  const SearchScreen({super.key, required this.onBack});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  String? _selectedTag; // ✅ selected chip

  final List<String> _popularSearches = [
    'Mehendi Design',
    'DIY Decor',
    'Sangeet Songs',
    'Pre Wedding Shoot',
    'Bridal Makeup',
    'Venue in Delhi',
  ];

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor:
      dark ? const Color(0xFF121212) : AppStyle.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// 🔝 HEADER + SEARCH BAR
            Padding(
              padding:
              const EdgeInsets.fromLTRB(12, 16, 12, 12),
              child: Row(
                children: [

                  /// 🔙 BACK
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios,
                      size: 22,
                      color: dark
                          ? Colors.white
                          : AppStyle.black,
                    ),
                    onPressed: widget.onBack,
                  ),

                  /// 🔍 SEARCH FIELD
                  Expanded(
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14),
                      decoration: BoxDecoration(
                        color: dark
                            ? const Color(0xFF1E1E1E)
                            : Colors.white,
                        borderRadius:
                        BorderRadius.circular(30),
                        border: Border.all(
                          color: dark
                              ? Colors.white
                              .withOpacity(0.15)
                              : const Color(0xFFE0E0E0),
                        ),
                      ),
                      child: Row(
                        children: [

                          /// 🔍 ICON
                          Icon(
                            Icons.search,
                            size: 22,
                            color: dark
                                ? Colors.white70
                                : Colors.grey,
                          ),

                          const SizedBox(width: 10),

                          /// ✏️ INPUT
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              cursorColor:
                              AppStyle.primary,
                              style:
                              GoogleFonts.cormorant(
                                fontSize: 16,
                                color: dark
                                    ? Colors.white
                                    : AppStyle.black,
                              ),
                              decoration:
                              InputDecoration(
                                hintText:
                                'Search weddings...',
                                hintStyle:
                                GoogleFonts.cormorant(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),

                                /// ❌ NO BORDER
                                border: InputBorder.none,
                                enabledBorder:
                                InputBorder.none,
                                focusedBorder:
                                InputBorder.none,
                                disabledBorder:
                                InputBorder.none,
                                errorBorder:
                                InputBorder.none,
                                focusedErrorBorder:
                                InputBorder.none,

                                isDense: true,
                                contentPadding:
                                EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            /// 🔥 TITLE
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Popular Searches',
                style: GoogleFonts.cormorant(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: dark
                      ? Colors.white
                      : AppStyle.black,
                ),
              ),
            ),

            const SizedBox(height: 12),

            /// 🏷 SELECTABLE CHIPS
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children:
                _popularSearches.map((tag) {
                  final isSelected =
                      _selectedTag == tag;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTag = tag;
                        _controller.text = tag;
                      });
                    },
                    child: Container(
                      padding:
                      const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppStyle.primary
                            : (dark
                            ? const Color(0xFF1E1E1E)
                            : Colors.white),
                        borderRadius:
                        BorderRadius.circular(20),
                        border: Border.all(
                          color: AppStyle.primary,
                        ),
                      ),
                      child: Text(
                        tag,
                        style:
                        GoogleFonts.cormorant(
                          fontSize: 14,
                          color: isSelected
                              ? Colors.white
                              : (dark
                              ? Colors.white
                              : AppStyle.primary),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            /// 💡 EMPTY STATE
            Expanded(
              child: Center(
                child: Text(
                  'Start typing to search...',
                  style: GoogleFonts.cormorant(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}