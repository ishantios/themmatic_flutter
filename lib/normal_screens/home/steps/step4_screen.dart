import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Step4Screen extends StatelessWidget {
  final VoidCallback onBack;

  const Step4Screen({super.key, required this.onBack});

  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFF4ECEE);
  static const card = Color(0xFFF8F1F2);

  TextStyle txt(double s,
      {FontWeight w = FontWeight.w400}) =>
      GoogleFonts.cormorant(
        fontSize: s,
        fontWeight: w,
        color: const Color(0xFF4A3A3A),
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
              padding: const EdgeInsets.fromLTRB(
                  16, 10, 16, 10),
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
                    "Your Wedding Plan",
                    style: txt(22,
                        w: FontWeight.w600),
                  ),
                ],
              ),
            ),

            /// 📜 CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [

                    const SizedBox(height: 10),

                    /// 🖼 IMAGE CARD
                    Container(
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius:
                        BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color:
                            Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                          )
                        ],
                      ),
                      child: Column(
                        children: [

                          /// IMAGE
                          ClipRRect(
                            borderRadius:
                            const BorderRadius.vertical(
                                top: Radius.circular(16)),
                            child: Image.asset(
                              "assets/images/Rectangle 19410.png",
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),

                          /// TEXT
                          Padding(
                            padding:
                            const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                Text(
                                  "Ashish & Riya Wedding",
                                  style: txt(20,
                                      w: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Jaipur 25 May 2025",
                                  style: txt(16),
                                ),
                              ],
                            ),
                          ),

                          /// DIVIDER
                          Divider(
                            color:
                            Colors.grey.withOpacity(0.3),
                            height: 1,
                          ),

                          /// PROGRESS
                          Padding(
                            padding:
                            const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Text("Planning Progress",
                                        style: txt(16)),
                                    const Spacer(),
                                    Text("100%",
                                        style: txt(14,
                                            w: FontWeight.w500)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius:
                                  BorderRadius.circular(
                                      6),
                                  child:
                                  const LinearProgressIndicator(
                                    value: 1,
                                    minHeight: 6,
                                    backgroundColor:
                                    Color(0xFFEAD9DC),
                                    valueColor:
                                    AlwaysStoppedAnimation(
                                        primary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// 📄 DOWNLOAD BUTTON
                    _outlineButton(
                      icon: Icons.picture_as_pdf,
                      label:
                      "Download Wedding Plan (PDF)",
                      onTap: () {},
                    ),

                    const SizedBox(height: 12),

                    /// SUPPORT + EDIT
                    Row(
                      children: [
                        Expanded(
                          child: _outlineButton(
                            icon: Icons.support_agent,
                            label: "Support Service",
                            onTap: () {},
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _outlineButton(
                            icon: Icons.edit,
                            label: "Edit Proposal",
                            onTap: () {},
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    /// ➕ NEW PROPOSAL
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        height: 55,
                        decoration: BoxDecoration(
                          borderRadius:
                          BorderRadius.circular(14),
                          gradient:
                          const LinearGradient(
                            colors: [
                              Color(0xFFE85C73),
                              Color(0xFFF07C8E)
                            ],
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_circle,
                                color: Colors.white,
                                size: 22),
                            const SizedBox(width: 8),
                            Text(
                              "Make New Proposal",
                              style: txt(18,
                                  w: FontWeight.w600)
                                  .copyWith(
                                  color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔘 OUTLINE BUTTON
  Widget _outlineButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: const Color(0xFFEAD9DC)),
        ),
        child: Row(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: primary, size: 22),
            const SizedBox(width: 8),
            Text(label,
                style: txt(16,
                    w: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}