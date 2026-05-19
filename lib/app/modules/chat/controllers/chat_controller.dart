import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../Model/conversation_model.dart';
import '../../../../Model/message_model.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/chat_provider.dart';

class ChatController extends GetxController {
  final ChatProvider _provider = ChatProvider();

  // ── Conversations from API ─────────────────────────────────────
  final RxList<ConversationModel> conversations =
      <ConversationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  String get _token => AuthService.to.token.value;
  String get _currentUserId => AuthService.to.userId.value;

  // ── Active Chat ────────────────────────────────────────────────
  var activeChatId = ''.obs;
  var activeChatName = ''.obs;
  var activeChatImage = ''.obs;
  var activeChatBgColor = const Color(0xFFD6EAF8).obs;

  // ── Messages per chat (local for now) ─────────────────────────
  final Map<String, RxList<ChatMessage>> _chatMessages = {};

  RxList<ChatMessage> getMessages(String chatId) {
    _chatMessages[chatId] ??= <ChatMessage>[].obs;
    return _chatMessages[chatId]!;
  }

  RxList<ChatMessage> get messages => getMessages(activeChatId.value);

  // ── Message Input ──────────────────────────────────────────────
  final TextEditingController msgController = TextEditingController();
  var messageText = ''.obs;

  // ── Lifecycle ──────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    msgController.addListener(() {
      messageText.value = msgController.text;
    });
    fetchConversations();
  }

  @override
  void onClose() {
    msgController.dispose();
    super.onClose();
  }

  // ── API ────────────────────────────────────────────────────────
  Future<void> fetchConversations() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await _provider.getConversations(_token);
      if (res.success && res.data is List) {
        conversations.value = (res.data as List)
            .map((e) =>
            ConversationModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (res.success && res.data != null && (res.data as List?)?.isEmpty == true) {
        // Empty list — valid response
        conversations.clear();
      } else {
        errorMessage.value = res.message.isNotEmpty
            ? res.message
            : 'Failed to load conversations';
      }
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
      debugPrint('Conversations error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Open Chat ──────────────────────────────────────────────────
  void openConversation(ConversationModel convo) {
    activeChatId.value = convo.id;
    activeChatName.value = convo.displayName(_currentUserId);
    activeChatImage.value = convo.avatarUrl(_currentUserId) ?? '';
    activeChatBgColor.value = const Color(0xFFD6EAF8);
    _chatMessages[convo.id] ??= <ChatMessage>[].obs;
  }

  // ── Send Message (local for now) ───────────────────────────────
  void sendMessage() {
    if (msgController.text.trim().isEmpty) return;
    getMessages(activeChatId.value).add(
      ChatMessage(
        message: msgController.text,
        isMe: true,
        time: TimeOfDay.now().format(Get.context!),
      ),
    );
    msgController.clear();
    messageText.refresh();
  }

  // ── Delete / Archive ───────────────────────────────────────────
  void deleteConversation(int index) => conversations.removeAt(index);
  void archiveConversation(int index) => conversations.removeAt(index);
}