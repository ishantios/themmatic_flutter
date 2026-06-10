import 'package:thematic_events/data/models/save_list_model.dart';

class LikeMomentModel {
  final bool status;
  final String message;
  final List<Data> data;

  LikeMomentModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory LikeMomentModel.fromJson(Map<String, dynamic> json) {
    return LikeMomentModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => Data.fromJson(e))
          .toList(),
    );
  }
}