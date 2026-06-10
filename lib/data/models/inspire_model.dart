class InspireModel {
  final bool status;
  final String message;
  final List<Inspire> data;

  InspireModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory InspireModel.fromJson(Map<String, dynamic> json) {
    return InspireModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => Inspire.fromJson(e))
          .toList(),
    );
  }
}

class Inspire {
  final int id;

  final String title;
  final String description;
  final String shortDescription;

  final String? groomName;
  final String? brideName;

  final String location;
  final int guestCount;

  final String category;
  final String decorType;

  final String? image;
  final List<String> images;

  final bool isPopular;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  Inspire({
    required this.id,
    required this.title,
    required this.description,
    required this.shortDescription,
    this.groomName,
    this.brideName,
    required this.location,
    required this.guestCount,
    required this.category,
    required this.decorType,
    this.image,
    required this.images,
    required this.isPopular,
    this.createdAt,
    this.updatedAt,
  });

  factory Inspire.fromJson(Map<String, dynamic> json) {
    return Inspire(
      id: json['id'] ?? 0,

      title: json['title'] ?? '',
      description: json['description'] ?? '',
      shortDescription: json['short_description'] ?? '',

      groomName: json['groom_name'],
      brideName: json['bride_name'],

      location: json['location'] ?? '',

      /// 🔥 string → int safe
      guestCount:
      int.tryParse(json['guest_count']?.toString() ?? '0') ?? 0,

      category: json['category'] ?? '',
      decorType: json['decor_type'] ?? '',

      image: json['image'],

      /// ✅ LIST SAFE
      images: (json['images'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),

      /// 🔥 "0"/"1" → bool
      isPopular: json['is_popular']?.toString() == "1",

      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,

      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }
}