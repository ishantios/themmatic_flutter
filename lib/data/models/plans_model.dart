class PlanModel {
  final bool status;
  final String message;

  final int currentPage;
  final int lastPage;
  final int total;
  final String? nextPageUrl;

  final List<WeddingPlan> data;

  PlanModel({
    required this.status,
    required this.message,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.nextPageUrl,
    required this.data,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    final pagination = json['data'] ?? {};

    return PlanModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',

      currentPage: pagination['current_page'] ?? 1,
      lastPage: pagination['last_page'] ?? 1,
      total: pagination['total'] ?? 0,
      nextPageUrl: pagination['next_page_url'],

      data: (pagination['data'] as List<dynamic>? ?? [])
          .map((e) => WeddingPlan.fromJson(e))
          .toList(),
    );
  }
}
class WeddingPlan {
  final int id;
  final String? brideName;
  final String? groomName;
  final DateTime? weddingDate;
  final String city;
  final String? couplePhoto;

  final List<String> functions;
  final List<String> managementTeam;
  final List<String> vendors;
  final List<String> weddingMaterial;
  final List<String> supportService;

  final String? pdfUrl;
  final String title;
  final String description;

  final List<FunctionDetail> functionDetails;

  WeddingPlan({
    required this.id,
    this.brideName,
    this.groomName,
    this.weddingDate,
    required this.city,
    this.couplePhoto,
    required this.functions,
    required this.managementTeam,
    required this.vendors,
    required this.weddingMaterial,
    required this.supportService,
    this.pdfUrl,
    required this.title,
    required this.description,
    required this.functionDetails,
  });

  factory WeddingPlan.fromJson(Map<String, dynamic> json) {
    return WeddingPlan(
      id: json['id'] ?? 0,
      brideName: json['bride_name'],
      groomName: json['groom_name'],

      weddingDate: json['wedding_date'] != null
          ? DateTime.tryParse(json['wedding_date'])
          : null,

      city: json['city'] ?? '',
      couplePhoto: json['couple_photo'],

      functions: _split(json['function_name']),
      managementTeam: _split(json['management_team']),
      vendors: _split(json['vendors']),
      weddingMaterial: _split(json['wedding_material']),
      supportService: _split(json['support_service']),

      pdfUrl: json['pdf_url'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',

      functionDetails:
      (json['function_details'] as List<dynamic>? ?? [])
          .map((e) => FunctionDetail.fromJson(e))
          .toList(),
    );
  }

  static List<String> _split(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return [];
    }

    return value
        .toString()
        .split(',')
        .map((e) => e.trim())
        .toList();
  }
}

class FunctionDetail {
  final String functionName;
  final String functionTime;
  final int guestCount;
  final String theme;
  final List<String> entertainment;
  final List<String> activities;

  FunctionDetail({
    required this.functionName,
    required this.functionTime,
    required this.guestCount,
    required this.theme,
    required this.entertainment,
    required this.activities,
  });

  factory FunctionDetail.fromJson(Map<String, dynamic> json) {
    return FunctionDetail(
      functionName: json['function_name'] ?? '',
      functionTime: json['function_time'] ?? '',

      guestCount:
      int.tryParse(json['guest_count']?.toString() ?? '0') ?? 0,

      theme: json['theme_preference'] ?? '',

      entertainment: _split(json['entertainment']),
      activities: _split(json['activities']),
    );
  }

  static List<String> _split(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return [];
    }

    return value
        .toString()
        .split(',')
        .map((e) => e.trim())
        .toList();
  }
}