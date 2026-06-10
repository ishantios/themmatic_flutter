class WeddingPlanResponse {
  final bool status;
  final String message;
  final WeddingPlan? data;

  WeddingPlanResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory WeddingPlanResponse.fromJson(Map<String, dynamic> json) {
    return WeddingPlanResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? WeddingPlan.fromJson(json['data'])
          : null,
    );
  }
}

List<String> parseStringList(dynamic value) {
  if (value == null) return [];
  if (value is List) return List<String>.from(value);
  if (value is String) {
    return value.split(',').map((e) => e.trim()).toList();
  }
  return [];
}

class WeddingPlan {
  final int id;
  final String userId;

  final String brideName;
  final String groomName;
  final String weddingDate;
  final String city;
  final String couplePhoto;

  final bool step1Complete;
  final bool step2Complete;
  final bool step3Complete;

  final List<String> functionName;

  final List<String> managementTeam;
  final List<String> vendors;
  final List<String> weddingMaterial;
  final List<String> supportService;

  final String? pdfUrl;

  final String createdAt;
  final String updatedAt;
  final List<FunctionDetails> functionDetails;

  WeddingPlan({
    required this.id,
    required this.userId,
    required this.brideName,
    required this.groomName,
    required this.weddingDate,
    required this.city,
    required this.couplePhoto,
    required this.step1Complete,
    required this.step2Complete,
    required this.step3Complete,
    required this.functionName,
    required this.managementTeam,
    required this.vendors,
    required this.weddingMaterial,
    required this.supportService,
    required this.pdfUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.functionDetails,
  });

  factory WeddingPlan.fromJson(Map<String, dynamic> json) {
    List<dynamic> functionJson =
        json['functions'] ?? json['function_details'] ?? [];

    return WeddingPlan(
      id: json['id'] ?? 0,
      userId: json['user_id']?.toString() ?? '',

      brideName: json['bride_name'] ?? '',
      groomName: json['groom_name'] ?? '',
      weddingDate: json['wedding_date'] ?? '',
      city: json['city'] ?? '',
      couplePhoto: json['couple_photo'] ?? '',

      step1Complete: json['step1_complete'] ?? false,
      step2Complete: json['step2_complete'] ?? false,
      step3Complete: json['step3_complete'] ?? false,

      functionName: (json['function_name'] ?? '')
          .toString()
          .split(',')
          .where((e) => e.isNotEmpty)
          .toList(),

      managementTeam: parseStringList(json['management_team']),
      vendors: parseStringList(json['vendors']),
      weddingMaterial: parseStringList(json['wedding_material']),
      supportService: parseStringList(json['support_service']),

      functionDetails: functionJson
          .map((e) => FunctionDetails.fromJson(e))
          .toList(),

      pdfUrl: json['pdf_url'],

      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

class FunctionDetails {
  final String functionName;
  final String? time;
  final int? guest;
  final String? theme;
  final List<String> entertainment;
  final List<String> activities;

  FunctionDetails({
    required this.functionName,
    this.time,
    this.guest,
    this.theme,
    this.entertainment = const [],
    this.activities = const [],
  });

  factory FunctionDetails.fromJson(Map<String, dynamic> json) {
    List<String> parse(dynamic val) {
      if (val == null) return [];
      return val.toString().split(',').map((e) => e.trim()).toList();
    }

    return FunctionDetails(
      functionName: json['function_name'] ?? '',
      time: json['function_time'],
      guest: int.tryParse(json['guest_count']?.toString() ?? ''),
      theme: json['theme_preference'],
      entertainment: parse(json['entertainment']),
      activities: parse(json['activities']),
    );
  }
}