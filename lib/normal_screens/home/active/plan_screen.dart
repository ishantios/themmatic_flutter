import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/component_model.dart';
import 'package:thematic_events/data/models/plans_model.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/theme/app_style.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import 'package:thematic_events/utils/snakebar_messenger.dart';

class PlanScreen extends StatefulWidget {
  final VoidCallback onSelectPlan;
  final Function(WeddingPlan) onEdit;

  const PlanScreen({super.key, required this.onSelectPlan,required this.onEdit});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  int _selectedTab = 0;
  PlanModel? planModel;
  ComponentModel? componentModel;
  bool isLoading = true;

  List<String> _tabs = [];

  int currentPage = 1;
  bool hasMore = true;
  bool isPaginationLoading = false;

  final ScrollController scrollController = ScrollController();

  List<WeddingPlan> plans = [];


  @override
  void initState() {
    super.initState();
    fetchPlans();
    fetchComponent();

    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200 &&
          !isPaginationLoading &&
          hasMore) {
        fetchPlans(isLoadMore: true);
      }
    });
  }
  Future<void> fetchComponent() async {
    try {
      final res = await AuthApi().componetList();

      setState(() {
        componentModel = res;

        /// ✅ SET TABS AFTER DATA ARRIVES
        _tabs = componentModel?.data.functions
            .map((e) => e.name)
            .toList() ??
            [];

        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint(e.toString());
    }
  }

  Future<void> fetchPlans({bool isLoadMore = false}) async {
    try {
      if (isLoadMore) {
        isPaginationLoading = true;
      } else {
        isLoading = true;
      }

      setState(() {});

      final res = await AuthApi().plans(page: currentPage);

      if (res.data.isEmpty) {
        hasMore = false;
      } else {
        plans.addAll(res.data);
        currentPage++;
      }

      planModel = res;
    } catch (e) {
      debugPrint(e.toString());
    }

    isLoading = false;
    isPaginationLoading = false;

    setState(() {});
  }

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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const SizedBox(width: 36),

                  Expanded(
                    child: Center(
                      child: Text(
                        'Plan',
                        style: AppTextStyles.txt(
                         24,
                          weight: FontWeight.w600,
                          color: AppStyle.primary,
                        ),
                      ),
                    ),
                  ),

                  Row(
                    children: [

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



            /// 📦 CARDS
        Expanded(
          child: planModel == null
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: plans.length,
            controller: scrollController,
            itemBuilder: (context, index) {
              final plan = plans[index];
              return _PlanCard(
                title: plan.title,
                description: plan.description,
                tag: plan.city, // ✅ use city instead of planType
                image: plan.couplePhoto ?? "assets/images/plan_card1.png",

                onTap: () async {
                  final token = await PrefService.getToken();

                  if (token == null || token.isEmpty) {
                    AppSnackbar.show("Please login first");
                    return;
                  } else {
                    widget.onSelectPlan();
                  }
                },
                onEdit: () {
                  widget.onEdit(plan); // 🔥 SEND PLAN
                },

                features: [
                  plan.city,
                  "${_totalGuests(plan)} Guests", // ✅ calculated
                  plan.functions.join(", "), // ✅ show functions
                ],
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

class _PlanCard extends StatelessWidget {
  final String title;
  final String description;
  final String tag;
  final String image;
  final VoidCallback onTap;
  final List<String> features;
  final VoidCallback onEdit;
  const _PlanCard({
    required this.title,
    required this.description,
    required this.tag,
    required this.image,
    required this.onTap,
    required this.features,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260, // ✅ FIXED HEIGHT
      margin: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [

            /// ✅ IMAGE FIXED
            Positioned.fill(
              child: image.startsWith("http")
                  ? CachedNetworkImage(
                imageUrl:  image,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                placeholder: (context, url) => Container(
                  color: Colors.grey.shade300,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.broken_image),
                ),
              )
                  : Image.asset(
                image,
                fit: BoxFit.cover,
              ),
            ),

            /// OVERLAY
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.88),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// TITLE + BUTTON
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyles.txt(
                            20,
                              weight: FontWeight.w600,
                              color: AppStyle.listtextColor,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            final token = await PrefService.getToken();

                            if (token == null || token.isEmpty) {
                              AppSnackbar.show("Please login first");
                              return; // ✅ better than throw
                            } else {
                              onEdit(); // ✅ CALL the function
                            }
                          },


                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppStyle.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Select the Plan',
                              style: AppTextStyles.txt(
                                 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '• $description',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.txt(
                        11,
                        color: AppStyle.listtextColor,
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// FEATURES
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Row(
                      //  mainAxisAlignment:
                      //  MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: _feature( Icons.location_on_outlined, features[0])),
                          Expanded(child: _feature(Icons.people_alt_outlined, features[1])),
                          Expanded(child: _feature(  Icons.celebration_outlined, features[2])),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// TAG
            // Positioned(
            //   right: 10,
            //   top: 10,
            //   child: Container(
            //     padding: const EdgeInsets.symmetric(
            //         horizontal: 10, vertical: 4),
            //     decoration: BoxDecoration(
            //       color: Colors.white,
            //       borderRadius: BorderRadius.circular(20),
            //     ),
            //     child: Row(
            //       children: [
            //         Icon(
            //           tag == "Popular"
            //               ? Icons.star
            //               : Icons.workspace_premium,
            //           size: 14,
            //           color: tag == "Popular"
            //               ? Colors.orange
            //               : Colors.pink,
            //         ),
            //         const SizedBox(width: 4),
            //         Text(tag, style: const TextStyle(fontSize: 12)),
            //       ],
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.pinkAccent),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.txt(
               12,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}
