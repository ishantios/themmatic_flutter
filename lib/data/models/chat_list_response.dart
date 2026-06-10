class ChatListModel {
  final bool status;
  final List<ChatMessage> data;

  ChatListModel({
    required this.status,
    required this.data,
  });

  factory ChatListModel.fromJson(Map<String, dynamic> json) {
    return ChatListModel(
      status: json['status'] ?? false,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => ChatMessage.fromJson(e))
          .toList(),
    );
  }
}
class ChatMessage {
  final int id;
  final int senderId;
  final int receiverId;
  final String message;
  final String? attachment;

  final bool isClearedSender;
  final bool isClearedReceiver;
  final bool isRead;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    this.attachment,
    required this.isClearedSender,
    required this.isClearedReceiver,
    required this.isRead,
    this.createdAt,
    this.updatedAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? 0,

      /// 🔥 string → int safe conversion
      senderId: int.tryParse(json['sender_id']?.toString() ?? '0') ?? 0,
      receiverId: int.tryParse(json['receiver_id']?.toString() ?? '0') ?? 0,

      message: json['message'] ?? '',
      attachment: json['attachment'],

      /// 🔥 string "0"/"1" → bool
      isClearedSender: json['is_cleared_sender'].toString() == "1",
      isClearedReceiver: json['is_cleared_receiver'].toString() == "1",
      isRead: json['is_read'].toString() == "1",

      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,

      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }
}