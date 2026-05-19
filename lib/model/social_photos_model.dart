// lib/model/social_photos_model.dart

class SocialPhoto {
  final String id;
  final String photoUrl;

  SocialPhoto({required this.id, required this.photoUrl});

  factory SocialPhoto.fromJson(Map<String, dynamic> json) {
    return SocialPhoto(
      id: json['id'] ?? '',
      photoUrl: json['photo_url'] ?? '',
    );
  }
}

class SocialPhotosModel {
  final SocialPhoto? cover;
  final List<SocialPhoto> gallery;

  SocialPhotosModel({this.cover, required this.gallery});

  factory SocialPhotosModel.fromJson(Map<String, dynamic> json) {
    return SocialPhotosModel(
      cover: json['cover'] != null
          ? SocialPhoto.fromJson(json['cover'] as Map<String, dynamic>)
          : null,
      gallery: json['gallery'] != null
          ? (json['gallery'] as List)
          .map((e) => SocialPhoto.fromJson(e as Map<String, dynamic>))
          .toList()
          : [],
    );
  }
}