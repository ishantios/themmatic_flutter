import 'package:thematic_events/data/models/moment_model.dart';

class SaveMomentModel {
  final bool status;
  final String message;
  final List<Data> data;

  SaveMomentModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory SaveMomentModel.fromJson(Map<String, dynamic> json) {
    return SaveMomentModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => Data.fromJson(e))
          .toList(),
    );
  }
}

class Data {
  final int id;
  final int userId;
  final int momentId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Moment moment;

  Data({
    required this.id,
    required this.userId,
    required this.momentId,
    required this.moment,
    this.createdAt,
    this.updatedAt,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['id'] ?? 0,
      userId: int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      momentId: int.tryParse(json['moment_id']?.toString() ?? '0') ?? 0,
      moment: Moment.fromJson(json['moment'] ?? {}),

      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }
}

// class MomentData {
//   final int id;
//   final String title;
//   final String? media;
//
//   final int likesCount;
//   final int savesCount;
//   final int downloadsCount;
//   final int usedInWeddingsCount;
//
//   final DateTime? createdAt;
//   final DateTime? updatedAt;
//
//   MomentData({
//     required this.id,
//     required this.title,
//     this.media,
//     required this.likesCount,
//     required this.savesCount,
//     required this.downloadsCount,
//     required this.usedInWeddingsCount,
//     this.createdAt,
//     this.updatedAt,
//   });
//
//   factory MomentData.fromJson(Map<String, dynamic> json) {
//     return MomentData(
//       id: json['id'] ?? 0,
//       title: json['title'] ?? '',
//       media: json['media'],
//
//       likesCount:
//       int.tryParse(json['likes_count']?.toString() ?? '0') ?? 0,
//       savesCount:
//       int.tryParse(json['saves_count']?.toString() ?? '0') ?? 0,
//       downloadsCount:
//       int.tryParse(json['downloads_count']?.toString() ?? '0') ?? 0,
//       usedInWeddingsCount:
//       int.tryParse(json['used_in_weddings_count']?.toString() ?? '0') ?? 0,
//
//       createdAt: json['created_at'] != null
//           ? DateTime.tryParse(json['created_at'])
//           : null,
//       updatedAt: json['updated_at'] != null
//           ? DateTime.tryParse(json['updated_at'])
//           : null,
//     );
//   }
// }