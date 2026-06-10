class MomentModel {
  final bool status;
  final String message;
  final MomentPagination data;

  MomentModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory MomentModel.fromJson(Map<String, dynamic> json) {
    return MomentModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: MomentPagination.fromJson(json['data'] ?? {}),
    );
  }
}

class MomentPagination {
  final int currentPage;
  final int lastPage;
  final int total;
  final String? nextPageUrl;

  final List<Moment> data;

  MomentPagination({
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.nextPageUrl,
    required this.data,
  });

  factory MomentPagination.fromJson(Map<String, dynamic> json) {
    return MomentPagination(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      total: json['total'] ?? 0,
      nextPageUrl: json['next_page_url'],
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => Moment.fromJson(e))
          .toList(),
    );
  }
}

class Moment {
  final int id;
  final String title;
  final String? media;

  final int likesCount;
  final int savesCount;
  final int shareCount;
  final int downloadsCount;
  final int usedInWeddingsCount;

  final bool isLiked;
  final bool isSaved;
  final bool isDownloaded;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  Moment({
    required this.id,
    required this.title,
    this.media,
    required this.likesCount,
    required this.savesCount,
    required this.shareCount,
    required this.downloadsCount,
    required this.usedInWeddingsCount,
    required this.isLiked,
    required this.isSaved,
    required this.isDownloaded,
    this.createdAt,
    this.updatedAt,
  });

  factory Moment.fromJson(Map<String, dynamic> json) {
    return Moment(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      media: json['media'],

      likesCount:
      int.tryParse(json['likes_count']?.toString() ?? '0') ?? 0,

      savesCount:
      int.tryParse(json['saves_count']?.toString() ?? '0') ?? 0,

      shareCount:
      int.tryParse(json['share_count']?.toString() ?? '0') ?? 0,

      downloadsCount:
      int.tryParse(json['downloads_count']?.toString() ?? '0') ?? 0,

      usedInWeddingsCount:
      int.tryParse(
        json['used_in_weddings_count']?.toString() ?? '0',
      ) ??
          0,

      isLiked: json['is_liked'] ?? false,
      isSaved: json['is_saved'] ?? false,
      isDownloaded: json['is_downloaded'] ?? false,

      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,

      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  Moment copyWith({
    int? likesCount,
    int? savesCount,
    int? shareCount,
    int? downloadsCount,
    int? usedInWeddingsCount,
    bool? isLiked,
    bool? isSaved,
    bool? isDownloaded,
  }) {
    return Moment(
      id: id,
      title: title,
      media: media,

      likesCount: likesCount ?? this.likesCount,
      savesCount: savesCount ?? this.savesCount,
      shareCount: shareCount ?? this.shareCount,
      downloadsCount: downloadsCount ?? this.downloadsCount,

      usedInWeddingsCount:
      usedInWeddingsCount ?? this.usedInWeddingsCount,

      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      isDownloaded: isDownloaded ?? this.isDownloaded,

      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}