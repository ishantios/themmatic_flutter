import 'dart:io';

class WeddingPlanData {
  // Step 1
  final int? planId;
  final String? brideName;
  final String? groomName;
  final String? date;
  final String? city;
  final File? image;
  final List<String> functions;
  final String? imageUrl; // ✅ ADD
  // ✅ NEW (IMPORTANT)
  final List<FunctionPlan> functionPlans;

  // // Step 2 (REMOVE these global ones if using per function)
  // final String? selectedTime;
  // final int? guest;
  // final String? selectedTheme;
  // final List<String> entertainments;
  // final List<String> activities;

  // step 3
  List<String> managementTeam;
  List<String> vendors;
  List<String> weddingMaterial;
  List<String> supportService;

  /// pdf
  final String? pdfUrl;

  WeddingPlanData({
    this.brideName,
    this.groomName,
    this.date,
    this.city,
    this.image,
    this.functions = const [],
    this.planId,
    this.imageUrl,
    /// ✅ ADD THIS
    this.functionPlans = const [],

    // this.selectedTime,
    // this.guest,
    // this.selectedTheme,
    // this.entertainments = const [],
    // this.activities = const [],
    this.managementTeam = const [],
    this.vendors = const [],
    this.weddingMaterial = const [],
    this.supportService = const [],

    this.pdfUrl,
  });

  WeddingPlanData copyWith({
    String? brideName,
    String? groomName,
    String? date,
    String? city,
    File? image,
    List<String>? functions,
    int? planId,

    String? imageUrl,

    /// ✅ ADD THIS
    List<FunctionPlan>? functionPlans,

    String? selectedTime,
    int? guest,
    String? selectedTheme,
    List<String>? entertainments,
    List<String>? activities,
    List<String>? managementTeam,
    List<String>? vendors,
    List<String>? weddingMaterial,
    List<String>? supportService,

    String? pdfUrl,
  }) {
    return WeddingPlanData(
      brideName: brideName ?? this.brideName,
      groomName: groomName ?? this.groomName,
      date: date ?? this.date,
      city: city ?? this.city,
      image: image ?? this.image,
      functions: functions ?? this.functions,
      imageUrl: imageUrl ?? this.imageUrl,

      /// ✅ ADD THIS
      functionPlans: functionPlans ?? this.functionPlans,
      planId: planId ?? this.planId,

      // selectedTime: selectedTime ?? this.selectedTime,
      // guest: guest ?? this.guest,
      // selectedTheme: selectedTheme ?? this.selectedTheme,
      // entertainments: entertainments ?? this.entertainments,
      // activities: activities ?? this.activities,
      managementTeam: managementTeam ?? this.managementTeam,
      vendors: vendors ?? this.vendors,
      weddingMaterial: weddingMaterial ?? this.weddingMaterial,
      supportService: supportService ?? this.supportService,

      pdfUrl: pdfUrl ?? this.pdfUrl,
    );
  }
}

class FunctionPlan {
  final String functionName;
  String? time;
  int? guest;
  String? theme;
  List<String> entertainments;
  List<String> activities;

  FunctionPlan({
    required this.functionName,
    this.time,
    this.guest,
    this.theme,
    this.entertainments = const [],
    this.activities = const [],
  });

  FunctionPlan copyWith({
    String? time,
    int? guest,
    String? theme,
    List<String>? entertainments,
    List<String>? activities,
  }) {
    return FunctionPlan(
      functionName: functionName,
      time: time ?? this.time,
      guest: guest ?? this.guest,
      theme: theme ?? this.theme,
      entertainments: entertainments ?? this.entertainments,
      activities: activities ?? this.activities,
    );
  }
}