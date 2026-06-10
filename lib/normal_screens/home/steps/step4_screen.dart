import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/data/models/wedding_plan_data.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import 'package:url_launcher/url_launcher.dart';

class Step4Screen extends StatelessWidget {
  final VoidCallback onBack;
  final WeddingPlanData plan; // ✅ ADD
  final VoidCallback onOpenExpert;
  final Function(WeddingPlanData) onEdit;
  final VoidCallback onSelectPlan;

  const Step4Screen({
    super.key,
    required this.onBack,
    required this.plan,
    required this.onOpenExpert,
    required this.onEdit,
    required this.onSelectPlan,
  });

  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFF4ECEE);
  static const card = Color(0xFFF8F1F2);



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
                    style: AppTextStyles.txt(22,
                        weight: FontWeight.w600),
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
                          // ClipRRect(
                          //   borderRadius: const BorderRadius.vertical(
                          //     top: Radius.circular(16),
                          //   ),
                          //   child: plan.image != null
                          //       ? Image.file(
                          //     plan.image!,
                          //     height: 200,
                          //     width: double.infinity,
                          //     fit: BoxFit.cover,
                          //   )
                          //       : Image.asset(
                          //     "assets/images/Rectangle 19410.png",
                          //     height: 200,
                          //     width: double.infinity,
                          //     fit: BoxFit.cover,
                          //   ),
                          // ),
                          CircleAvatar(
                            radius: 80,
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage: plan.image != null
                                ? FileImage(plan.image!) as ImageProvider
                                : (plan.imageUrl != null && plan.imageUrl!.isNotEmpty)
                                ? NetworkImage(plan.imageUrl!)
                                : null,
                            child: (plan.image == null &&
                                (plan.imageUrl == null || plan.imageUrl!.isEmpty))
                                ? const Icon(Icons.person, color: Colors.grey)
                                : null,
                          ),

                          /// TEXT
                          Padding(
                            padding:
                            const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                Text(
                            "${plan.groomName ?? ''} & ${plan.brideName ?? ''} Wedding",
                                  style: AppTextStyles.txt(20,
                                      weight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                    "${plan.city ?? ''} ${plan.date ?? ''}",
                                  style: AppTextStyles.txt(16),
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
                                        style: AppTextStyles.txt(16)),
                                    const Spacer(),
                                    Text("100%",
                                        style: AppTextStyles.txt(14,
                                            weight: FontWeight.w500)),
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
                      label: "Download Wedding Plan (PDF)",
                      onTap: () async {
                        final url = plan.pdfUrl;

                        if (url == null || url.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("PDF not available")),
                          );
                          return;
                        }

                        try {
                          final uri = Uri.parse(url);

                          if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                            throw "Could not launch";
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Unable to open PDF")),
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 12),

                    /// SUPPORT + EDIT
                    Row(
                      children: [
                        Expanded(
                          child: _outlineButton(
                            icon: Icons.support_agent,
                            label: "Support Service",
                            onTap: onOpenExpert, // ✅ DIRECT CALL
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _outlineButton(
                            icon: Icons.edit,
                            label: "Edit Proposal",
                            onTap: () {
                              onEdit(plan);
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    /// ➕ NEW PROPOSAL
                    GestureDetector(
                      onTap: onSelectPlan,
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
                              style: AppTextStyles.txt(18,
                                  weight: FontWeight.w600)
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
                style: AppTextStyles.txt(16,
                    weight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}