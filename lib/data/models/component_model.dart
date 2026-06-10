class ComponentModel {
  final bool status;
  final String message;
  final ComponentData data;

  ComponentModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ComponentModel.fromJson(Map<String, dynamic> json) {
    return ComponentModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: ComponentData.fromJson(json['data'] ?? {}),
    );
  }
}

class ComponentData {
  final List<Plan> plans;
  final List<CommonItem> functions;
  final List<CommonItem> entertainments;
  final List<CommonItem> activities;
  final List<CommonItem> managementTeams;
  final List<CommonItem> vendors;
  final List<CommonItem> weddingMaterials;
  final List<CommonItem> supportServices;

  /// ✅ NEW
  final List<CommonItem> themes;
  final List<CommonItem> cultures;
  final List<CityItem> cities;

  ComponentData({
    required this.plans,
    required this.functions,
    required this.entertainments,
    required this.activities,
    required this.managementTeams,
    required this.vendors,
    required this.weddingMaterials,
    required this.supportServices,
    required this.themes,
    required this.cultures,
    required this.cities,
  });

  factory ComponentData.fromJson(Map<String, dynamic> json) {
    return ComponentData(
      plans: (json['plans'] as List? ?? [])
          .map((e) => Plan.fromJson(e))
          .toList(),

      functions: _parseList(json['functions']),
      entertainments: _parseList(json['entertainments']),
      activities: _parseList(json['activities']),
      managementTeams: _parseList(json['management_teams']),
      vendors: _parseList(json['vendors']),
      weddingMaterials: _parseList(json['wedding_materials']),
      supportServices: _parseList(json['support_services']),

      /// ✅ NEW PARSE
      themes: _parseList(json['themes']),
      cultures: _parseList(json['cultures']),
      cities: _parseCityList(json['cities']),
    );
  }

  static List<CommonItem> _parseList(dynamic list) {
    return (list as List? ?? [])
        .map((e) => CommonItem.fromJson(e))
        .toList();
  }

  static List<CityItem> _parseCityList(dynamic list) {
    return (list as List? ?? [])
        .map((e) => CityItem.fromJson(e))
        .toList();
  }
}

class CommonItem {
  final int id;
  final String name;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CommonItem({
    required this.id,
    required this.name,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory CommonItem.fromJson(Map<String, dynamic> json) {
    return CommonItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      status: json['status']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? ''),
    );
  }
}

class Plan {
  final int id;
  final int functionId;
  final String title;
  final String description;
  final String location;
  final String image;
  final String musicType;
  final String planType;
  final int guestCount;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Plan({
    required this.id,
    required this.functionId,
    required this.title,
    required this.description,
    required this.location,
    required this.image,
    required this.musicType,
    required this.planType,
    required this.guestCount,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['id'] ?? 0,
      functionId: int.tryParse(json['function_id']?.toString() ?? '0') ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      image: json['image'] ?? '',
      musicType: json['music_type'] ?? '',
      planType: json['plan_type'] ?? '',
      guestCount: int.tryParse(json['guest_count']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? ''),
    );
  }
}

class CityItem {
  final String id; // ⚠️ STRING
  final String countryId;
  final String name;
  final String? createdAt;
  final String? updatedAt;

  CityItem({
    required this.id,
    required this.countryId,
    required this.name,
    this.createdAt,
    this.updatedAt,
  });

  factory CityItem.fromJson(Map<String, dynamic> json) {
    return CityItem(
      id: json['id']?.toString() ?? '',
      countryId: json['country_id']?.toString() ?? '',
      name: json['name'] ?? '',
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}