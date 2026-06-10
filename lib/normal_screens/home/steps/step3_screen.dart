import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/component_model.dart';
import 'package:thematic_events/data/models/wedding_plan_response.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';
import 'package:thematic_events/utils/app_textstyle.dart';

import '../../../data/models/wedding_plan_data.dart';

class Step3Screen extends StatefulWidget {
  final Function(WeddingPlanData data) onNext;
  final WeddingPlanData initialData;
  final VoidCallback onBack;
  final ComponentModel? componentModel;

  const Step3Screen({
    super.key,
    required this.onNext,
    required this.onBack,
    required this.initialData,
    this.componentModel
  });

  @override
  State<Step3Screen> createState() => _Step3ScreenState();
}

class _Step3ScreenState extends State<Step3Screen> {
  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFFEF7FB);
  static const card = Color(0xFFFEF7FB);
  static const chip = Color(0xFFF5E6EF);

  Map<String, bool> expanded = {
    "Management Team": true,
    "Vendors": true,
    "Wedding Material": true,
    "Support Service": true,
  };

  /// selection maps
  Map<String, bool> managementMap = {};
  Map<String, bool> vendorsMap = {};
  Map<String, bool> weddingMaterialMap = {};
  Map<String, bool> supportServicesMap = {};

  late WeddingPlanData plan;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    plan = widget.initialData;
    setComponentData();
  }

  void setComponentData() {
    final component = widget.componentModel?.data;
    if (component == null) return;

    managementMap = {
      for (var e in component.managementTeams) e.name: false
    };

    vendorsMap = {
      for (var e in component.vendors) e.name: false
    };

    weddingMaterialMap = {
      for (var e in component.weddingMaterials) e.name: false
    };

    supportServicesMap = {
      for (var e in component.supportServices) e.name: false
    };

// MANAGEMENT
    for (var m in plan.managementTeam ?? []) {
      if (managementMap.containsKey(m)) {
        managementMap[m] = true;
      }
    }

// VENDORS
    for (var v in plan.vendors ?? []) {
      if (vendorsMap.containsKey(v)) {
        vendorsMap[v] = true;
      }
    }

// MATERIAL
    for (var w in plan.weddingMaterial ?? []) {
      if (weddingMaterialMap.containsKey(w)) {
        weddingMaterialMap[w] = true;
      }
    }

// SUPPORT
    for (var s in plan.supportService ?? []) {
      if (supportServicesMap.containsKey(s)) {
        supportServicesMap[s] = true;
      }
    }
    setState(() {});
  }

  /// GET correct map by section
  Map<String, bool> _getMap(String title) {
    switch (title) {
      case "Management Team":
        return managementMap;
      case "Vendors":
        return vendorsMap;
      case "Wedding Material":
        return weddingMaterialMap;
      case "Support Service":
        return supportServicesMap;
      default:
        return {};
    }
  }

  List<String> getSelected(Map<String, bool> map) {
    return map.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
  }




  double get progressValue {
    double progress = 0.9; // start from 90%

    int completedSections = 0;

    if (managementMap.values.any((v) => v)) completedSections++;
    if (vendorsMap.values.any((v) => v)) completedSections++;
    if (weddingMaterialMap.values.any((v) => v)) completedSections++;
    if (supportServicesMap.values.any((v) => v)) completedSections++;

    double perSection = 0.10 / 4; // 2.5% each

    progress += completedSections * perSection;

    return progress.clamp(0.0, 1.0);
  }

  String get progressText {
    return "${(progressValue * 100).toInt()}%";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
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
              const SizedBox(height: 10),
              StepIndicator(
                currentStep: 3,
                onStepTapped: (step) {
                  if (step == 2) widget.onBack();
                  if (step == 1) {
                    widget.onBack(); // step3 → step2
                    widget.onBack(); // step2 → step1
                  }
                },
              ),
              /// TITLE


              const SizedBox(height: 20),

              /// COUPLE CARD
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
                      "Wedding Planning – $progressText Complete",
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

              const SizedBox(height: 16),

              if (widget.componentModel?.data != null)
                ...[
                  _buildSection(
                    "Management Team",
                    widget.componentModel!.data.managementTeams
                        .map((e) => e.name)
                        .toList(),
                  ),
                  _buildSection(
                    "Vendors",
                    widget.componentModel!.data.vendors
                        .map((e) => e.name)
                        .toList(),
                  ),
                  _buildSection(
                    "Wedding Material",
                    widget.componentModel!.data.weddingMaterials
                        .map((e) => e.name)
                        .toList(),
                  ),
                  _buildSection(
                    "Support Service",
                    widget.componentModel!.data.supportServices
                        .map((e) => e.name)
                        .toList(),
                  ),
                ],


              const SizedBox(height: 10),

              if (isLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              if (!isLoading)
              GestureDetector(
                onTap: () async {
                  final management = getSelected(managementMap);
                  final vendors = getSelected(vendorsMap);
                  final materials = getSelected(weddingMaterialMap);
                  final support = getSelected(supportServicesMap);

                  /// 🔴 VALIDATIONS
                  if (management.isEmpty) {
                    _showSnack("Please select at least one Management Team");
                    return;
                  }

                  if (vendors.isEmpty) {
                    _showSnack("Please select at least one Vendor");
                    return;
                  }

                  if (materials.isEmpty) {
                    _showSnack("Please select at least one Wedding Material");
                    return;
                  }

                  if (support.isEmpty) {
                    _showSnack("Please select at least one Support Service");
                    return;
                  }

                  /// ✅ ALL GOOD
                  final updatedPlan = plan.copyWith(
                    managementTeam: management,
                    vendors: vendors,
                    weddingMaterial: materials,
                    supportService: support,
                  );
                  setState(() => isLoading = true);
                  try {
                    /// 🔥 CALL FINAL API
                    final res = await AuthApi().planStep3(updatedPlan);

                    final model = WeddingPlanResponse.fromJson(res);

                    setState(() => isLoading = false);

                    if (model.status) {
                      print("Plan ID: ${model.data?.id}");
                      final data = updatedPlan;
                      final pdfUrl = res['pdf_url'];
                      widget.onNext(
                        updatedPlan.copyWith(
                          pdfUrl: pdfUrl,
                        ),
                      );

                      print("===== FINAL WEDDING PLAN =====");

                      print("Bride: ${data.brideName}");
                      print("Groom: ${data.groomName}");
                      print("Date: ${data.date}");
                      print("City: ${data.city}");
                      print("Functions: ${data.functions}");

                      print("\n===== FUNCTION DETAILS =====");

                      for (var fp in data.functionPlans) {
                        print("---- ${fp.functionName} ----");
                        print("Time: ${fp.time}");
                        print("Guest: ${fp.guest}");
                        print("Theme: ${fp.theme}");
                        print("Entertainment: ${fp.entertainments}");
                        print("Activities: ${fp.activities}");
                      }

                      print("\n===== STEP 3 DATA =====");
                      print("Management Team: ${data.managementTeam}");
                      print("Vendors: ${data.vendors}");
                      print("Wedding Material: ${data.weddingMaterial}");
                      print("Support Service: ${data.supportService}");

                    } else {
                      _showSnack(model.message);
                    }
                  } catch (e) {
                    setState(() => isLoading = false);
                    _showSnack("Step 3 failed");
                  }

                },
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFF76482),
                        Color(0xFFFC8AA0),
                        Color(0xFFFC8AA0),
                        Color(0xFFF76482),
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "Generate Wedding Plan",
                    style: AppTextStyles.txt(20,
                        weight: FontWeight.w800)
                        .copyWith(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }


  /// COMMON CARD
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

  Widget _buildSection(String title, List<String> items) {
    final isOpen = expanded[title] ?? true;
    final map = _getMap(title);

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
      child: Column(
        children: [
          /// HEADER
          GestureDetector(
            onTap: () {
              setState(() {
                expanded[title] =
                !isOpen;
              });
            },
            child: Padding(
              padding:
              const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(
                      Icons.groups,
                      color: primary,
                      size: 24),
                  const SizedBox(width: 8),
                  Text(title,
                      style: AppTextStyles.txt(16,
                          weight: FontWeight.w800)),
                  const Spacer(),
                  Icon(
                    isOpen
                        ? Icons
                        .keyboard_arrow_up
                        : Icons
                        .keyboard_arrow_down,
                    color: primary,
                  )
                ],
              ),
            ),
          ),

          /// DIVIDER
          if (isOpen)
            Container(
              height: 1,
              color: Color(0xff725C64)
                  .withOpacity(0.2),
            ),

          if (isOpen)
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: items.map((item) {
                  final selected = map[item] ?? false;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        map[item] = !selected;
                      });
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: selected ? primary : Colors.transparent,
                            border: Border.all(
                              color: primary,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: selected
                              ? const Icon(Icons.check,
                              size: 12, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Text(item),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}