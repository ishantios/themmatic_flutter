import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
enum AppPage { home, selectPlan, step2, step3, step4, search }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  AppPage _currentPage = AppPage.home;

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// ── Navigation Methods ────────────────────────────────
  void _goToSelectPlan() => setState(() => _currentPage = AppPage.selectPlan);
  void _goToStep2() => setState(() => _currentPage = AppPage.step2);
  void _goToStep3() => setState(() => _currentPage = AppPage.step3);
  void _goToStep4() => setState(() => _currentPage = AppPage.step4);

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
        return CreateWeddingPlanScreen(onNext: _goToStep2, onBack: _goBack);
      case AppPage.step2:
        return Step2Screen(onBack: _goBack, onNext: _goToStep3);
      case AppPage.step3:
        return Step3Screen(onNext: _goToStep4, onBack: _goBack);
      case AppPage.step4:
        return Step4Screen(onBack: _goBack);
      case AppPage.search:
        return SearchScreen(onBack: _goBack);
      case AppPage.home:
      default:
        return IndexedStack(
          index: _currentIndex,
          children: [
            PlanScreen(onSelectPlan: _goToSelectPlan),
             MomentsScreen(onSelectPlan: _goToSelectPlan),
             ConciergeScreen(onSelectPlan: _goToSelectPlan),
            InspireScreen(onSearch: _goToSearch,onSelectPlan: _goToSelectPlan),
             ProfileScreen(),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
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
        onTap: (i) {
          setState(() {
            _currentIndex = i;
            _currentPage = AppPage.home;
          });
        },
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
    _NavData('assets/images/nav_moments.png', 'Moments'),
    _NavData('assets/images/nav_concierge.png', 'Concierge'),
    _NavData('assets/images/nav_inspire.png', 'Inspire'),
    _NavData('assets/images/nav_profile.png', 'Profile'),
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

                      /// TEXT
                      Text(
                        _items[i].label,
                        style: GoogleFonts.cormorant(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? AppStyle.primary
                              : Colors.grey,
                        ),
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
                style: const TextStyle(
                    color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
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