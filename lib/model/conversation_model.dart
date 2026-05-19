class ConversationParticipant {
  final String id;
  final String name;
  final String? profilePhoto;

  ConversationParticipant({
    required this.id,
    required this.name,
    this.profilePhoto,
  });

  factory ConversationParticipant.fromJson(Map<String, dynamic> json) {
    return ConversationParticipant(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      profilePhoto: json['profile_photo']?.toString() ??
          json['avatar_url']?.toString() ??
          json['photo_url']?.toString(),
    );
  }
}

class ConversationModel {
  final String id;
  final List<ConversationParticipant> participants;
  final String? lastMessage;
  final String? createdAt;

  ConversationModel({
    required this.id,
    required this.participants,
    this.lastMessage,
    this.createdAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final rawParticipants = json['participants'];
    List<ConversationParticipant> parsedParticipants = [];
    if (rawParticipants is List) {
      parsedParticipants = rawParticipants
          .map((e) => ConversationParticipant.fromJson(
          e as Map<String, dynamic>))
          .toList();
    }

    return ConversationModel(
      id: json['id']?.toString() ?? '',
      participants: parsedParticipants,
      lastMessage: json['last_message']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  /// Current user ke alawa doosra participant (1-on-1 chat ke liye)
  ConversationParticipant? otherParticipant(String currentUserId) {
    try {
      return participants.firstWhere((p) => p.id != currentUserId);
    } catch (_) {
      return participants.isNotEmpty ? participants.first : null;
    }
  }

  /// Display name — other participant ka naam ya "Unknown"
  String displayName(String currentUserId) {
    return otherParticipant(currentUserId)?.name ?? 'Unknown';
  }

  /// Avatar URL
  String? avatarUrl(String currentUserId) {
    return otherParticipant(currentUserId)?.profilePhoto;
  }

  /// Formatted time from createdAt
  String get formattedTime {
    if (createdAt == null) return '';
    try {
      final dt = DateTime.parse(createdAt!).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '';
    }
  }
}