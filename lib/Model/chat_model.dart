import 'package:flutter/material.dart';

class ChatUser {
  String id;
  String name;
  String lastMessage;
  String time;
  int unreadCount;
  String image;
  late Color avatarBgColor;

  ChatUser({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
    required this.image,
    Color? avatarBgColor,
  }) {
    this.avatarBgColor = avatarBgColor ?? const Color(0xFFD6EAF8);
  }
}