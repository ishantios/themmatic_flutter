// lib/model/social_model.dart

class SocialModel {
  final String id;
  final String name;
  final String description;
  final List<String> vibe;
  final String? openTime;
  final String? closeTime;
  final List<String> amenities;
  final double latitude;
  final double longitude;
  final String? vendorName;
  final String? vendorPhone;
  final String categoryId;
  final String hubId;
  final int isTop;
  final int? topPosition;
  final double? distanceKm;

  SocialModel({
    required this.id,
    required this.name,
    required this.description,
    required this.vibe,
    this.openTime,
    this.closeTime,
    required this.amenities,
    required this.latitude,
    required this.longitude,
    this.vendorName,
    this.vendorPhone,
    required this.categoryId,
    required this.hubId,
    required this.isTop,
    this.topPosition,
    this.distanceKm,
  });

  factory SocialModel.fromJson(Map<String, dynamic> json) {
    List<String> parseList(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) return raw.map((e) => e.toString()).toList();
      try {
        // It's a JSON string like "[\"Parking\",\"Live Music\"]"
        final decoded = raw.toString()
            .replaceAll('[', '')
            .replaceAll(']', '')
            .replaceAll('"', '')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        return decoded;
      } catch (_) {
        return [];
      }
    }

    return SocialModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      vibe: parseList(json['vibe']),
      openTime: json['open_time'],
      closeTime: json['close_time'],
      amenities: parseList(json['amenities']),
      latitude: double.tryParse(json['latitude']?.toString() ?? '0') ?? 0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '0') ?? 0,
      vendorName: json['vendor_name'],
      vendorPhone: json['vendor_phone'],
      categoryId: json['category_id'] ?? '',
      hubId: json['hub_id'] ?? '',
      isTop: json['is_top'] ?? 0,
      topPosition: json['top_position'],
      distanceKm: json['distance_km'] != null
          ? double.tryParse(json['distance_km'].toString())
          : null,
    );
  }

  String get formattedDistance {
    if (distanceKm == null) return '';
    if (distanceKm! < 1) return '${(distanceKm! * 1000).toStringAsFixed(0)}m away';
    return '${distanceKm!.toStringAsFixed(1)}km away';
  }

  String get timings {
    if (openTime == null || closeTime == null) return 'Timings not available';
    return '$openTime – $closeTime';
  }
}

class CheckInModel {
  final String id;
  final String userId;
  final String socialId;
  final String status;
  final String checkInTime;
  final String? checkOutTime;

  CheckInModel({
    required this.id,
    required this.userId,
    required this.socialId,
    required this.status,
    required this.checkInTime,
    this.checkOutTime,
  });

  factory CheckInModel.fromJson(Map<String, dynamic> json) {
    return CheckInModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      socialId: json['social_id'] ?? '',
      status: json['status'] ?? '',
      checkInTime: json['check_in_time'] ?? '',
      checkOutTime: json['check_out_time'],
    );
  }

  bool get isActive => status == 'active';
}