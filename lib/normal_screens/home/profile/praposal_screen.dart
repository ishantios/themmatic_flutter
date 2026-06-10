import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/plans_model.dart';
import 'package:thematic_events/data/models/user_plan_model.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';
import 'package:thematic_events/utils/app_textstyle.dart';

import '../../../theme/app_style.dart';

class SavedProposalScreen extends StatefulWidget {
  final VoidCallback onBack;
  final Function(WeddingPlan) onEdit;
  const SavedProposalScreen({super.key, required this.onBack, required this.onEdit});

  @override
  State<SavedProposalScreen> createState() =>
      _SavedProposalScreenState();
}

class _SavedProposalScreenState
    extends State<SavedProposalScreen> {
  PlanModel? planModel;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPlans();
  }

  Future<void> fetchPlans() async {
    try {
      final res = await AuthApi().userPlans();
      setState(() {
        planModel = res;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  /// ✅ TOTAL GUESTS CALCULATION
  int _totalGuests(WeddingPlan plan) {
    return plan.functionDetails.fold(
      0,
          (sum, f) => sum + f.guestCount,
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            /// 🔝 HEADER
            Padding(
              padding:
              const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onBack,
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: AppStyle.black,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "My Proposal",
                    style: AppTextStyles.heading()
                  ),
                ],
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : planModel == null || planModel!.data.isEmpty
                  ? const Center(child: Text("No Plans Found"))
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: planModel!.data.length,
                itemBuilder: (context, index) {
                  final plan = planModel!.data[index];

                  return
                    _PlanListCard(
                    plan: plan,
                    totalGuests: _totalGuests(plan),
                    onEdit: () async {
                      await widget.onEdit(plan);
                    },
                  );

                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _PlanListCard extends StatelessWidget {
  final WeddingPlan plan;
  final int totalGuests;
  final VoidCallback onEdit;

  const _PlanListCard({
    required this.plan,
    required this.totalGuests,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final image = plan.couplePhoto;
    final title = "${plan.brideName ?? ''} & ${plan.groomName ?? ''}";
    final city = plan.city ?? "N/A";

    return Container(
      height: 150,
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [

          /// 🔹 IMAGE LEFT
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(18),
            ),
            child: (image != null && image.isNotEmpty)
                ? CachedNetworkImage(
              imageUrl: image,
              height: 150,
              width: 120,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: Colors.grey.shade300,
                child: const Center(
                    child: CircularProgressIndicator()),
              ),
              errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
            )
                : Image.asset(
              "assets/images/plan_card1.png",
              height: 150,
              width: 120,
              fit: BoxFit.cover,
            ),
          ),

          /// 🔹 CONTENT RIGHT
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// TITLE + EDIT
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.semiTitle(),
                        ),
                      ),

                    ],
                  ),

                  const SizedBox(height: 4),

                  /// CITY
                  Text(
                    city,
                    style: AppTextStyles.small(color: AppStyle.black),
                  ),

                  const SizedBox(height: 6),



                  /// FUNCTIONS
                  Text(
                    plan.functions.isNotEmpty
                        ? plan.functions.join(", ")
                        : "No Functions",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.small(color: AppStyle.black),
                  ),

                  const Spacer(),

                  /// BUTTON
                  Align(
                    alignment: Alignment.bottomRight,
                    child: InkWell(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppStyle.primary.withOpacity(0.4),
                          ),
                        ),
                        child: Text(
                          "Edit Proposal",
                          style: AppTextStyles.small(color: AppStyle.primary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
