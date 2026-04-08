import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../Model/chat_model.dart';
import '../../../../Model/message_model.dart';

class ChatController extends GetxController {
  // User List
  var chatList = <ChatUser>[
    ChatUser(
      name: "Alex Linderson",
      lastMessage: "How are you today?",
      time: "2 min ago",
      unreadCount: 3,
      id: '1',
      image: 'assets/image/alesx.png',
      avatarBgColor: const Color(0xFFD6EAF8),
    ),
    ChatUser(
      name: "Team Align",
      lastMessage: "Don't miss to attend the meeting.",
      time: "2 min ago",
      unreadCount: 4,
      id: '2',
      image: 'assets/image/alesx.png', // group fallback
      avatarBgColor: const Color(0xFFE8DAEF),
    ),
    ChatUser(
      name: "John Ahraham",
      lastMessage: "Hey! Can you join the meeting?",
      time: "2 min ago",
      unreadCount: 0,
      id: '3',
      image: 'assets/image/jhon.png',
      avatarBgColor: const Color(0xFFFEF9E7),
    ),
    ChatUser(
      name: "Sabila Sayma",
      lastMessage: "How are you today?",
      time: "2 min ago",
      unreadCount: 0,
      id: '4',
      image: 'assets/image/sabila.png',
      avatarBgColor: const Color(0xFFFDEBD0),
    ),
    ChatUser(
      name: "John Borino",
      lastMessage: "Have a good day 🌸",
      time: "2 min ago",
      unreadCount: 0,
      id: '5',
      image: 'assets/image/boribo.png',
      avatarBgColor: const Color(0xFFD5D8DC),
    ),
    ChatUser(
      name: "Angel Dayna",
      lastMessage: "How are you today?",
      time: "2 min ago",
      unreadCount: 0,
      id: '6',
      image: 'assets/image/angle.jpg',
      avatarBgColor: const Color(0xFFFADBD8),
    ),
    ChatUser(
      name: "Sabila Sayma",
      lastMessage: "How are you today?",
      time: "2 min ago",
      unreadCount: 0,
      id: '7',
      image: 'assets/image/sabila.png',
      avatarBgColor: const Color(0xFFD6EAF8),
    ),
  ].obs;

  void deleteChat(int index) => chatList.removeAt(index);
  void archiveChat(int index) => chatList.removeAt(index);

  // Messages per chat
  final Map<String, RxList<ChatMessage>> _chatMessages = {
    '1': <ChatMessage>[
      ChatMessage(message: "Hey! How are you?", isMe: false, time: "09:20 AM"),
      ChatMessage(message: "I'm doing great, thanks!", isMe: true, time: "09:21 AM"),
      ChatMessage(message: "How are you today?", isMe: false, time: "09:25 AM"),
    ].obs,
    '2': <ChatMessage>[
      ChatMessage(message: "Team meeting at 3 PM today.", isMe: false, time: "08:00 AM"),
      ChatMessage(message: "Don't miss to attend the meeting.", isMe: false, time: "08:05 AM"),
      ChatMessage(message: "Got it, I'll be there!", isMe: true, time: "08:10 AM"),
    ].obs,
    '3': <ChatMessage>[
      ChatMessage(message: "Hello! John Abraham", isMe: true, time: "09:25 AM"),
      ChatMessage(message: "Hello! Nazrul How are you?", isMe: false, time: "09:26 AM"),
      ChatMessage(message: "Hey! Can you join the meeting?", isMe: false, time: "09:30 AM"),
    ].obs,
    '4': <ChatMessage>[
      ChatMessage(message: "Hi Sabila!", isMe: true, time: "10:00 AM"),
      ChatMessage(message: "How are you today?", isMe: false, time: "10:05 AM"),
    ].obs,
    '5': <ChatMessage>[
      ChatMessage(message: "Good morning!", isMe: false, time: "08:00 AM"),
      ChatMessage(message: "Have a good day 🌸", isMe: false, time: "08:01 AM"),
      ChatMessage(message: "Thank you!", isMe: true, time: "08:05 AM"),
    ].obs,
    '6': <ChatMessage>[
      ChatMessage(message: "Hey Angel!", isMe: true, time: "11:00 AM"),
      ChatMessage(message: "How are you today?", isMe: false, time: "11:05 AM"),
    ].obs,
    '7': <ChatMessage>[
      ChatMessage(message: "Hey Sabila!", isMe: true, time: "12:00 PM"),
      ChatMessage(message: "How are you today?", isMe: false, time: "12:05 PM"),
    ].obs,
  };

  RxList<ChatMessage> getMessages(String chatId) {
    return _chatMessages[chatId] ?? <ChatMessage>[].obs;
  }

  // Active chat
  var activeChatId = ''.obs;
  var activeChatName = ''.obs;
  var activeChatImage = ''.obs;
  var activeChatBgColor = const Color(0xFFD6EAF8).obs;

  void openChat(ChatUser user) {
    activeChatId.value = user.id;
    activeChatName.value = user.name;
    activeChatImage.value = user.image;
    activeChatBgColor.value = user.avatarBgColor;
    if (!_chatMessages.containsKey(user.id)) {
      _chatMessages[user.id] = <ChatMessage>[].obs;
    }
  }

  // Active messages shortcut
  RxList<ChatMessage> get messages => getMessages(activeChatId.value);

  TextEditingController msgController = TextEditingController();

  void sendMessage() {
    if (msgController.text.trim().isEmpty) return;
    getMessages(activeChatId.value).add(
      ChatMessage(
        message: msgController.text,
        isMe: true,
        time: TimeOfDay.now().format(Get.context!),
      ),
    );
    // Update last message in chat list
    final idx = chatList.indexWhere((c) => c.id == activeChatId.value);
    if (idx != -1) {
      final old = chatList[idx];
      chatList[idx] = ChatUser(
        id: old.id,
        name: old.name,
        image: old.image,
        avatarBgColor: old.avatarBgColor,
        lastMessage: msgController.text,
        time: TimeOfDay.now().format(Get.context!),
        unreadCount: 0,
      );
    }
    msgController.clear();
    messageText.refresh();
  }
  var messageText = ''.obs;

  @override
  void onInit() {
    super.onInit();

    msgController.addListener(() {
      messageText.value = msgController.text; // ✅ triggers Obx
    });
  }
}