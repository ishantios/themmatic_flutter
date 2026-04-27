// lib/Model/checked_in_user_model.dart

class CheckedInUser {
  final String userId;
  final String name;
  final String gender;
  final String? photoUrl;
  final String checkInTime;
  final String connectionStatus;

  CheckedInUser({
    required this.userId,
    required this.name,
    required this.gender,
    this.photoUrl,
    required this.checkInTime,
    required this.connectionStatus,
  });

  factory CheckedInUser.fromJson(Map<String, dynamic> json) {
    return CheckedInUser(
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      gender: json['gender'] ?? '',
      photoUrl: json['photo_url'],
      checkInTime: json['check_in_time'] ?? '',
      connectionStatus: json['connection_status'] ?? 'NOT_CONNECTED',
    );
  }

  bool get isConnected => connectionStatus == 'CONNECTED';

  /// e.g. "2h ago", "3d ago"
  String get timeAgo {
    try {
      final dt = DateTime.parse(checkInTime).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '';
    }
  }
}

class CheckedInUserPagination {
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  CheckedInUserPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory CheckedInUserPagination.fromJson(Map<String, dynamic> json) {
    return CheckedInUserPagination(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 1,
      hasNextPage: json['hasNextPage'] ?? false,
      hasPrevPage: json['hasPrevPage'] ?? false,
    );
  }
}