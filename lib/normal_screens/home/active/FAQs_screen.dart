import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_style.dart';
import '../thematic_expert_screen.dart';

class FAQsScreen extends StatefulWidget {
  const FAQsScreen({super.key});

  @override
  State<FAQsScreen> createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> {
  final TextEditingController _searchController = TextEditingController();
  int? _expandedIndex;

  final List<Map<String, String>> _faqs = [
    {
      'question': 'How do I download my wedding plan?',
      'answer':
      'You can download your wedding plan from the Plan screen using the download option.',
    },
    {
      'question': 'Can I edit my wedding proposal?',
      'answer':
      'Yes, you can edit your wedding proposal anytime from the Plan section.',
    },
    {
      'question': 'How do I contact concierge support?',
      'answer':
      'You can reach out via Concierge or Chat with Us option below.',
    },
  ];

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// 🔝 HEADER
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios,
                          color: dark ? Colors.white : AppStyle.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'FAQs',
                      style: GoogleFonts.cormorant(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: dark ? Colors.white : AppStyle.black,
                      ),
                    ),
                  ],
                ),
              ),

              /// 🔍 SEARCH
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xFF1E1E1E)
                        : AppStyle.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: dark
                          ? Colors.grey.shade700
                          : const Color(0xFFE0E0E0),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: GoogleFonts.cormorant(
                            color: dark
                                ? Colors.white
                                : AppStyle.black,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search help topics...',
                            hintStyle: GoogleFonts.cormorant(
                              color: Colors.grey,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// 📌 TITLE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Popular Questions',
                  style: GoogleFonts.cormorant(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: dark ? Colors.white : AppStyle.black,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              /// ❓ FAQ LIST
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: List.generate(_faqs.length, (index) {
                    final isExpanded = _expandedIndex == index;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _expandedIndex =
                          isExpanded ? null : index;
                        });
                      },
                      child: Container(
                        margin:
                        const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: dark
                              ? const Color(0xFF1E1E1E)
                              : AppStyle.white,
                          borderRadius:
                          BorderRadius.circular(14),
                          border: Border.all(
                            color: dark
                                ? Colors.grey.shade700
                                : const Color(0xFFE0E0E0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _faqs[index]['question']!,
                                    style:
                                    GoogleFonts.cormorant(
                                      fontSize: 16,
                                      fontWeight:
                                      FontWeight.w600,
                                      color: dark
                                          ? Colors.white
                                          : AppStyle.black,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isExpanded
                                      ? Icons.remove
                                      : Icons.add,
                                  color: AppStyle.primary,
                                ),
                              ],
                            ),

                            if (isExpanded) ...[
                              const SizedBox(height: 10),
                              Divider(
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _faqs[index]['answer']!,
                                style:
                                GoogleFonts.cormorant(
                                  fontSize: 14,
                                  color: dark
                                      ? Colors.white70
                                      : AppStyle.primaryLight,
                                ),
                              ),
                            ]
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 20),

              /// 🆘 HELP
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Still Need Help?',
                  style: GoogleFonts.cormorant(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: dark ? Colors.white : AppStyle.black,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              /// 💬 CHAT CARD
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xFF1E1E1E)
                        : AppStyle.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: dark
                          ? Colors.grey.shade700
                          : const Color(0xFFE0E0E0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/Contact Us.png',
                        width: 70,
                        height: 70,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Our team is ready to assist you.',
                              style: GoogleFonts.cormorant(
                                fontSize: 14,
                                color: dark
                                    ? Colors.white
                                    : AppStyle.black,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () {
                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(
                                //     builder: (_) =>
                                //     const ThematicExpertScreen(),
                                //   ),
                                // );
                              },
                              child: Container(
                                padding:
                                const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius:
                                  BorderRadius.circular(20),
                                  gradient:
                                  AppStyle.primaryGradient,
                                ),
                                child: Text(
                                  'Chat with Us',
                                  style: GoogleFonts.cormorant(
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}