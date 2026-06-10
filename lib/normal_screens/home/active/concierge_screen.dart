import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import 'package:thematic_events/utils/snakebar_messenger.dart';
import '../../../theme/app_style.dart';
import '../thematic_expert_screen.dart';
import 'FAQs_screen.dart';

class ConciergeScreen extends StatefulWidget {
  final VoidCallback onSelectPlan;
  const ConciergeScreen({super.key,required this.onSelectPlan});

  @override
  State<ConciergeScreen> createState() => _ConciergeScreenState();
}

class _ConciergeScreenState extends State<ConciergeScreen> {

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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    const SizedBox(width: 36),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Concierge',
                          style: GoogleFonts.cormorant(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: dark
                                ? Colors.white
                                : AppStyle.black,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        // const Icon(
                        //   Icons.search,
                        //   size: 24,
                        //   color: AppStyle.primary,
                        // ),
                        // const SizedBox(width: 12),
                        InkWell(
                          onTap: () async {
                            final token = await PrefService.getToken();

                            if (token == null || token.isEmpty) {
                              AppSnackbar.show("Please login first");
                              return; // ✅ better than throw
                            } else {
                              widget.onSelectPlan(); // ✅ CALL the function
                            }
                          },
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

              /// 🤝 TITLE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  child: Text(
                    'How can we assist you?',
                    style: AppTextStyles.base( fontSize: 18,
                      fontWeight: FontWeight.w600, color: dark
                        ? Colors.white
                        : AppStyle.brownDark,),

                  ),
                ),
              ),

              const SizedBox(height: 16),

              /// 🔲 QUICK CARDS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _QuickCard(
                      icon: Icons.help_outline,
                      label: 'FAQs',
                      dark: dark,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FAQsScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    _QuickCard(
                      icon: Icons.chat,
                      label: 'Live Chat',
                      dark: dark,
                      onTap: () {},
                    ),
                    const SizedBox(width: 10),
                    _QuickCard(
                      icon: Icons.confirmation_number,
                      label: 'Tickets',
                      dark: dark,
                      onTap: () {},
                    ),
                    const SizedBox(width: 10),
                    _QuickCard(
                      icon: Icons.lightbulb,
                      label: 'Tips',
                      dark: dark,
                      onTap: () {},
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// ⚡ QUICK HELP
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Need Quick Help?',
                  style: GoogleFonts.cormorant(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: dark ? Colors.white : AppStyle.black,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _Chip(label: 'Account Issue', dark: dark),
                    _Chip(label: 'Payment Problem', dark: dark),
                    _Chip(label: 'App Tutorial', dark: dark),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// 🎫 TICKETS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Recent Help Tickets',
                  style: GoogleFonts.cormorant(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: dark ? Colors.white : AppStyle.black,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _TicketTile(
                      title: 'Guest List Issue',
                      date: 'April 12, 2026',
                      status: 'Open',
                      dark: dark,
                    ),
                    const SizedBox(height: 10),
                    _TicketTile(
                      title: 'Payment Problem',
                      date: 'April 10, 2026',
                      status: 'Resolved',
                      dark: dark,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// 📞 CONTACT CARD
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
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
                        width: 80,
                        height: 80,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              "We're here to assist you!",
                              style: GoogleFonts.cormorant(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: dark
                                    ? Colors.white
                                    : AppStyle.black,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Reach out anytime!',
                              style: GoogleFonts.cormorant(
                                fontSize: 14,
                                color: dark
                                    ? Colors.white70
                                    : AppStyle.primaryLight,
                              ),
                            ),
                            const SizedBox(height: 10),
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
                                    horizontal: 16,
                                    vertical: 8),
                                decoration: BoxDecoration(
                                  borderRadius:
                                  BorderRadius.circular(20),
                                  gradient:
                                  AppStyle.primaryGradient,
                                ),
                                child: Text(
                                  'Contact Us',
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

/// 🔲 QUICK CARD
class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool dark;

  const _QuickCard({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1E1E1E) : AppStyle.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: dark
                  ? Colors.grey.shade700
                  : const Color(0xFFE0E0E0),
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppStyle.primary),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.cormorant(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 🟤 CHIP
class _Chip extends StatelessWidget {
  final String label;
  final bool dark;

  const _Chip({required this.label, required this.dark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding:
      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1E1E1E) : AppStyle.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
          dark ? Colors.grey.shade700 : const Color(0xFFE0E0E0),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.cormorant(fontSize: 12),
      ),
    );
  }
}

/// 🎫 TICKET TILE
class _TicketTile extends StatelessWidget {
  final String title;
  final String date;
  final String status;
  final bool dark;

  const _TicketTile({
    required this.title,
    required this.date,
    required this.status,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1E1E1E) : AppStyle.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
          dark ? Colors.grey.shade700 : const Color(0xFFE0E0E0),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.support_agent, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.cormorant(
                        fontWeight: FontWeight.w600)),
                Text(date,
                    style: GoogleFonts.cormorant(fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: AppStyle.primaryGradient,
            ),
            child: Text(
              status,
              style: GoogleFonts.cormorant(
                  color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}