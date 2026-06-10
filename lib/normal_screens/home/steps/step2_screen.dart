import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/component_model.dart';
import 'package:thematic_events/data/models/wedding_plan_data.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';
import 'package:thematic_events/utils/app_textstyle.dart';

class Step2Screen extends StatefulWidget {
  final Function(WeddingPlanData data) onNext;
  final WeddingPlanData initialData;
  final VoidCallback onBack;
  final ComponentModel? componentModel;

  const Step2Screen({
    super.key,
    required this.onNext,
    required this.onBack,
    required this.initialData,
    this.componentModel,
  });

  @override
  State<Step2Screen> createState() => _Step2ScreenState();
}

class _Step2ScreenState extends State<Step2Screen> {
  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFFEF7FB);
  static const card = Color(0xFFFEF7FB);
  static const chip = Color(0xFFF5E6EF);



  List<String> get functions => widget.initialData.functions;

  late WeddingPlanData plan;

  List<FunctionPlan> functionPlans = [];
  int selectedIndex = 0;

  Map<String, bool> entertainmentMap = {};
  Map<String, bool> activitiesMap = {};
  List<String> themes = [];



  @override
  void initState() {
    super.initState();
    plan = widget.initialData;

    if (plan.functionPlans != null && plan.functionPlans!.isNotEmpty) {
      functionPlans = List.from(plan.functionPlans!); // ✅ EDIT MODE
    } else {
      functionPlans = plan.functions
          .map((f) => FunctionPlan(functionName: f))
          .toList();
    }

    setComponentData();
  }
  void setComponentData() {
    final data = widget.componentModel?.data;

    if (data != null) {
      entertainmentMap = {
        for (var e in data.entertainments) e.name: false
      };

      activitiesMap = {
        for (var e in data.activities) e.name: false
      };

      themes = data.themes.map((e) => e.name).toList();
    }
  }

  FunctionPlan get currentPlan => functionPlans[selectedIndex];

  // TextStyle txt(double s, {FontWeight w = FontWeight.w400}) =>
  //     GoogleFonts.cormorant(
  //       fontSize: s,
  //       fontWeight: w,
  //       color: const Color(0xff725C64),
  //     );

  // TextStyle txtPrime(double size,
  //     {FontWeight weight = FontWeight.w400}) =>
  //     GoogleFonts.cormorant(
  //       fontSize: size,
  //       fontWeight: weight,
  //       color: primary,
  //     );

  double get progressValue {
    if (functionPlans.isEmpty) return 0.2;

    int completed = 0;

    for (var fp in functionPlans) {
      final isDone =
          fp.time != null &&
              fp.guest != null &&
              fp.guest! > 0 &&
              fp.theme != null &&
              fp.entertainments.isNotEmpty &&
              fp.activities.isNotEmpty;

      if (isDone) completed++;
    }

    final perFunction = 0.7 / functionPlans.length;

    return 0.2 + (completed * perFunction);
  }
  int get progressPercent => (progressValue * 100).toInt();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
                            Row(
                children: [
                  GestureDetector(
                    onTap: widget.onBack,
                    child: const Icon(Icons.arrow_back,
                      color: primary, size: 30,),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Create Your Wedding Plan",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.txt(22, weight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 20),
                ],
              ),


              const SizedBox(height: 20),
              StepIndicator(
                currentStep: 2,
                onStepTapped: (step) {
                  if (step == 1) widget.onBack();
                },
              ),
              const SizedBox(height: 20),
              /// FUNCTION SELECTOR
              SizedBox(
                height: 30,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: functions.length,
                  itemBuilder: (_, index) {
                    final isSelected = selectedIndex == index;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIndex = index;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? primary : chip,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Text(
                          functions[index],
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xff725C64),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),
              _card(
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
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
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text("${plan.groomName} & ${plan.brideName}",
                            style: AppTextStyles.txt(18,
                              weight: FontWeight.w600,)),
                        Text(
                            "Wedding , ${plan.city} & ${plan.date}",
                            style: AppTextStyles.txt(16, weight: FontWeight.w500,)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              /// PROGRESS
              _card(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Wedding Planning – $progressPercent% Complete",
                      style: AppTextStyles.txt(16, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progressValue,
                        minHeight: 6,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: const AlwaysStoppedAnimation(primary),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Text("Select Function",
                  style: AppTextStyles.txt(24,
                      weight: FontWeight.w800)),

              const SizedBox(height: 12),

              /// TIME
              _row("Time", Row(
                children: [
                  SizedBox(width:100,
                      child: _dropdown()),
                ],
              )),

              const SizedBox(height: 12),

              /// GUEST COUNT
              _row("Guest Count", Row(
                children: [
                  SizedBox(
                      width:120,
                      child: _counter()),
                ],
              )),

              const SizedBox(height: 12),
              /// THEME
              _row(
                "Theme Preference",
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: themes.map((t) {
                        final selected = currentPlan.theme == t;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              functionPlans[selectedIndex] =
                                  currentPlan.copyWith(theme: t);
                            });
                          },
                          child: Container(
                            margin: EdgeInsets.only(right: 6),
                            padding:
                            const EdgeInsets.symmetric(horizontal: 12),
                            alignment:
                            Alignment.center,
                            decoration:
                            BoxDecoration(
                              color: selected
                                  ? primary
                                  : chip,
                              borderRadius:
                              BorderRadius
                                  .circular(
                                  4),
                            ),
                            child: Center(
                              child: Text(
                                t,
                                style: AppTextStyles.txt(12,
                                    weight: FontWeight
                                        .w500)
                                    .copyWith(
                                    color: selected
                                        ? Colors.white
                                        : const Color(0xff725C64)
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              _checkboxCard("Entertainment", entertainmentMap, true),
              _checkboxCard("Activities", activitiesMap, false),

              const SizedBox(height: 20),

              GestureDetector(
                onTap: _validateAndProceed,
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFF76482),
                        Color(0xFFFC8AA0),
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "Save & Continue",
                    style: AppTextStyles.txt(20, weight: FontWeight.w800)
                        .copyWith(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// VALIDATION
  Future<void> _validateAndProceed() async {
    for (var fp in functionPlans) {
      if (fp.time == null) {
        _showSnack("Select time for ${fp.functionName}");
        return;
      }
      if (fp.guest == null || fp.guest! <= 0) {
        _showSnack("Enter guest for ${fp.functionName}");
        return;
      }
      if (fp.theme == null) {
        _showSnack("Select theme for ${fp.functionName}");
        return;
      }
      if (fp.entertainments.isEmpty) {
        _showSnack("Select entertainment for ${fp.functionName}");
        return;
      }
      if (fp.activities.isEmpty) {
        _showSnack("Select activities for ${fp.functionName}");
        return;
      }
    }
    try {
      final res = await AuthApi().planStep2(plan.planId!,functionPlans);

      if (res['status'] == true) {
        widget.onNext(
          widget.initialData.copyWith(
            functionPlans: functionPlans,
          ),
        );
      } else {
        _showSnack(res['message']);
      }
    } catch (e) {
      _showSnack("Step 2 failed");
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  /// DROPDOWN
  Widget _dropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chip,
        borderRadius: BorderRadius.circular(4),

      ),
      child: DropdownButton<String>(
        value: currentPlan.time ?? "Evening",
        underline: const SizedBox(),
        icon:
        const Icon(Icons.keyboard_arrow_down,color: primary,),
        items: ["Morning", "Evening", "Night"]
            .map((e) => DropdownMenuItem(value: e, child: Text(e,style: AppTextStyles.txt(16,weight: FontWeight.w600))))
            .toList(),
        onChanged: (v) {
          setState(() {
            functionPlans[selectedIndex] =
                currentPlan.copyWith(time: v);
          });
        },
      ),
    );
  }

  /// COUNTER
  Widget _counter() {
    final g = currentPlan.guest ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: chip,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                functionPlans[selectedIndex] =
                    currentPlan.copyWith(guest: g - 10);
              });
            },
            icon: const Icon(Icons.remove, size: 16, color: primary),
          ),
          Container(
            height: 20,
            width: 1,
            color: Colors.grey.shade300,
          ),
          Text("$g",style: AppTextStyles.txt(16, weight: FontWeight.w600),),
          Container(
            height: 20,
            width: 1,
            color: Colors.grey.shade300,
          ),
          IconButton(
            onPressed: () {
              setState(() {
                functionPlans[selectedIndex] =
                    currentPlan.copyWith(guest: g + 10);
              });
            },
            icon: const Icon(Icons.add, size: 16, color: primary),
          ),
        ],
      ),
    );
  }

  Widget _checkboxCard(
      String title, Map<String, bool> data, bool isEntertainment) {
    return _card(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              title,
              style: AppTextStyles.txt(16, weight: FontWeight.w500),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...data.keys.map((key) {
                  final selected = isEntertainment
                      ? currentPlan.entertainments.contains(key)
                      : currentPlan.activities.contains(key);

                  return GestureDetector(
                    onTap: () {
                      final list = isEntertainment
                          ? List<String>.from(currentPlan.entertainments)
                          : List<String>.from(currentPlan.activities);

                      if (list.contains(key)) {
                        list.remove(key);
                      } else {
                        list.add(key);
                      }

                      setState(() {
                        functionPlans[selectedIndex] = isEntertainment
                            ? currentPlan.copyWith(entertainments: list)
                            : currentPlan.copyWith(activities: list);
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          /// ✅ CUSTOM CHECKBOX UI (SAME AS YOUR OLD)
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: selected
                                  ? primary
                                  : Colors.transparent,
                              border: Border.all(
                                color: primary,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: selected
                                ? const Icon(
                              Icons.check,
                              size: 12,
                              color: Colors.white,
                            )
                                : null,
                          ),

                          const SizedBox(width: 10),

                          /// TEXT
                          Expanded(
                            child: Text(
                              key,
                              style: AppTextStyles.txt(14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String title, Widget child) {
    return SizedBox(height: 66,
      child: _card(
        Row(
          crossAxisAlignment:
          CrossAxisAlignment.center,
          children: [
            SizedBox(
                width: 120,
                child: Text(title, style: AppTextStyles.txt(16,weight: FontWeight.w600))),
            const SizedBox(width: 10),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
  Widget _card(Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10), // 👈 IMPORTANT
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            offset: const Offset(0, 8),
            blurRadius: 16,
          ),
        ],
      ),
      child: child,
    );
  }
}

