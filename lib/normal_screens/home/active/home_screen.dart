import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/component_model.dart';
import 'package:thematic_events/data/models/inspire_model.dart';
import 'package:thematic_events/data/models/moment_model.dart';
import 'package:thematic_events/data/models/wedding_plan_data.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/normal_screens/home/profile/praposal_screen.dart';
import 'package:thematic_events/normal_screens/home/profile_gate_screen.dart';
import 'package:thematic_events/normal_screens/home/thematic_expert_screen.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import 'package:thematic_events/utils/plan_mapper.dart';
import 'package:thematic_events/utils/snakebar_messenger.dart';

import '../../../theme/app_style.dart';
import '../profile/profile_screen.dart';
import 'concierge_screen.dart';
import 'plan_screen.dart';
import 'moments_screen.dart';
import 'inspire_screen.dart';
import 'search_screen.dart';

import '../steps/select_the_plan_screen.dart';
import '../steps/step2_screen.dart';
import '../steps/step3_screen.dart';
import '../steps/step4_screen.dart';

/// ── App Navigation ─────────────────────────────────────
enum AppPage { home, selectPlan, step2, step3, step4, search ,savedPlans }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 2;
  AppPage _currentPage = AppPage.home;

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// ── Navigation Methods ────────────────────────────────

  // void _goToSelectPlan() => setState(() => _currentPage = AppPage.selectPlan);

  void _goToSelectPlan() {
    setState(() {
      plan = WeddingPlanData(); // ✅ CLEAR OLD DATA
      _currentPage = AppPage.selectPlan;
    });
  }
  void _goToStep2(WeddingPlanData data) {
    setState(() {
      plan = data;
      _currentPage = AppPage.step2;
    });
  }
  void _goToStep3() => setState(() => _currentPage = AppPage.step3);
  void _goToStep4() => setState(() => _currentPage = AppPage.step4);
  void _goToSavedPlans() {
    setState(() {
      _currentPage = AppPage.savedPlans;
    });
  }

  WeddingPlanData plan = WeddingPlanData();
  MomentModel? momentModel;
  ComponentModel? componentModel;
  InspireModel? inspireModel;

  @override
  void initState() {
    super.initState();
   // fetchMoments();
  fetchComponent();
   // fetchInspire();
  }

  Future<void> fetchMoments() async {
    try {
      final res = await AuthApi().moment();
      setState(() {
        momentModel = res;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> fetchComponent() async {
    try {
      final res = await AuthApi().componetList();
      setState(() {
        componentModel = res;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> fetchInspire() async {
    try {
      final res = await AuthApi().inspire();
      setState(() {
        inspireModel = res;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _goToSearch() {
    setState(() {
      _currentPage = AppPage.search;
      _currentIndex = 3;
    });
  }

  void _goBack() {
    setState(() {
      switch (_currentPage) {
        case AppPage.search:
          _currentPage = AppPage.home;
          _currentIndex = 3;
          break;
        case AppPage.step4:
          _currentPage = AppPage.step3;
          break;
        case AppPage.step3:
          _currentPage = AppPage.step2;
          break;
        case AppPage.step2:
          _currentPage = AppPage.selectPlan;
          break;
        default:
          _currentPage = AppPage.home;
      }
    });
  }

  /// ── BODY ─────────────────────────────────────────────
  Widget _buildBody() {
    switch (_currentPage) {
      case AppPage.selectPlan:
        return CreateWeddingPlanScreen(
          initialData: plan,
          onNext: (data) {
            setState(() {
              plan = data;
              _goToStep2(data);
            });
          },
          onBack: _goBack,
          componentModel: componentModel,
        );
      case AppPage.step2:
        return Step2Screen(
          initialData: plan,
          onBack: _goBack,
          onNext: (updatedPlan) {
            setState(() {
              plan = updatedPlan;
              _goToStep3();
            });
          },
          componentModel: componentModel,
        );
      case AppPage.step3:
        return Step3Screen(
          initialData: plan,
          onBack: _goBack,
          onNext: (updatedPlan) {
            setState(() {
              plan = updatedPlan;
              _goToStep4();
            });
          },
          componentModel: componentModel,
        );
      case AppPage.step4:
        return Step4Screen(
          onBack: _goBack,
          plan: plan, // ✅ PASS DATA
          onOpenExpert: () {
            setState(() {
              _currentPage = AppPage.home;
              _currentIndex = 1;
            });
          },
          onEdit: (existingPlan) {
            setState(() {
              plan = existingPlan; // ✅ LOAD OLD DATA
              _currentPage = AppPage.selectPlan; // ✅ GO TO STEP1
            });
          },
            onSelectPlan: _goToSelectPlan
        );
      case AppPage.search:
        return SearchScreen(onBack: _goBack);
      case AppPage.savedPlans:
        return SavedProposalScreen(
          onBack: _goBack,
          onEdit: (plan) {
            setState(() {
              this.plan = mapUserPlanToUI(plan);
              _currentPage = AppPage.selectPlan; // ✅ Step1
            });
          },
        );
      case AppPage.home:
      default:
        return IndexedStack(
          index: _currentIndex,
          children: [
            PlanScreen(onSelectPlan: _goToSelectPlan,
                onEdit: (plan) {
                  setState(() {
                    this.plan = mapAdminPlanToUI(plan); // ✅ FIX
                    _currentPage = AppPage.selectPlan;
                  });
                }),

            ThematicExpertScreen(onSelectPlan: _goToSelectPlan),
            MomentsScreen(onSelectPlan: _goToSelectPlan),
            InspireScreen(onSearch: _goToSearch,onSelectPlan: _goToSelectPlan),
            ProfileGateScreen(onOpenSavedPlans: _goToSavedPlans,),

          ],
        );

    }
  }



  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return WillPopScope(
      onWillPop: () async {
        // 👇 If NOT on home → go back inside app
        if (_currentPage != AppPage.home) {
          _goBack();
          return false;
        }

        // 👇 If on home → show exit dialog
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text("Exit App"),
              content: const Text("Do you want to exit this app?"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("OK"),
                ),
              ],
            );
          },
        );

        return shouldExit ?? false;
      },
      child: Scaffold(
        extendBody: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            /// BACKGROUND
            Image.asset(
              'assets/images/login_background.png',
              fit: BoxFit.cover,
            ),

            _buildBody(),
          ],
        ),

        /// 🔻 BOTTOM NAV
        bottomNavigationBar: _BottomNav(
          currentIndex: _currentIndex,
          isDark: dark,
          onTap: (i) async {
            setState(() {
              _currentIndex = i;
              _currentPage = AppPage.home;
            });

            if (i == 1) {
              final token = await PrefService.getToken();

              if (token == null || token.isEmpty) {
                AppSnackbar.show("Please login first");
                return;
              }
            }

            setState(() {
              _currentIndex = i;
              _currentPage = AppPage.home;
            });


            /// ✅ CALL API BASED ON TAB
            if (i == 2) {
              fetchMoments();   // Moments tab
            } else if (i == 3) {
              fetchInspire();   // Inspire tab
            }
          },
        ),
      ),
    );
  }
}

/// ── Bottom Navigation ─────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final bool isDark;

  const _BottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.isDark,
  });

  static const _items = [
    _NavData('assets/images/nav_plan.png', 'Plan'),
    _NavData('assets/images/nav_concierge.png', 'Concierge'),
    _NavData('assets/images/nav_moments.png', 'Moments'),
    _NavData('assets/images/nav_inspire.png', 'Inspire'),
    _NavData('assets/images/nav_profile.png', 'Profile'),
  //  _NavData('assets/images/nav_profile.png', 'userPlan'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : AppStyle.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: List.generate(_items.length, (i) {
              final active = i == currentIndex;

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 4),
                      /// ICON
                      Image.asset(
                        _items[i].image,
                        width: 26,
                        height: 26,
                        color: active
                            ? AppStyle.primary
                            : Colors.grey,
                      ),

                      const SizedBox(height: 4),

                      /// ACTIVE INDICATOR
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 3,
                        width: active ? 24 : 0,
                        decoration: BoxDecoration(
                          color: AppStyle.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      SizedBox(height: 4),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// ── Nav Model ─────────────────────────────────────────
class _NavData {
  final String image;
  final String label;

  const _NavData(this.image, this.label);
}

class StepIndicator extends StatelessWidget {
  final int currentStep;
  final Function(int step) onStepTapped;

  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.onStepTapped,
  });

  static const primary = Color(0xFFE85C73);
  static const inactive = Colors.grey;

  Widget _buildStep(int step, String title) {
    final isActive = step == currentStep;
    final isCompleted = step < currentStep;

    return GestureDetector(
      onTap: () {
        if (step < currentStep) {
          onStepTapped(step);
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor:
              isActive || isCompleted ? primary : inactive,
              child: Text(
                step.toString(),
                style:  AppTextStyles.txt(
                    color: Colors.white, 12),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: AppTextStyles.txt(
               12,
                color: isActive ? primary : inactive,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(bool active) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Align(
          alignment: Alignment.topCenter, // ✅ THIS FIXES CENTER
          child: Container(
            height: 2,
            color: active ? primary : inactive.withOpacity(0.3),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 67, // ✅ important for vertical centering
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center, // ✅ key
        children: [
          _buildStep(1, "Step 1"),
          _line(currentStep > 1),
          _buildStep(2, "Step 2"),
          _line(currentStep > 2),
          _buildStep(3, "Step 3"),
        ],
      ),
    );
  }
}