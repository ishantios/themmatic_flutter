import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_style.dart';


class ThematicExpertScreen extends StatefulWidget {
  const ThematicExpertScreen({super.key});

  @override
  State<ThematicExpertScreen> createState() => _ThematicExpertScreenState();
}

class _ThematicExpertScreenState extends State<ThematicExpertScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  int _activeTab = 0;

  final List<String> _tabs = [
    'Venue',
    'Budget',
    'Theme',
    'Vendor',
  ];

  final List<Map<String, dynamic>> _messages = [
    {
      'text': 'Hi! I’m your thematic expert 👋',
      'isUser': false,
    },
    {
      'text': 'We want a garden wedding 🌿',
      'isUser': true,
    },
  ];

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'text': text, 'isUser': true});
      _messageController.clear();
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
      body: SafeArea(
        child: Column(
          children: [

            /// 🔝 HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios,
                        color: dark ? Colors.white : AppStyle.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'Thematic Expert',
                    style: GoogleFonts.cormorant(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: dark ? Colors.white : AppStyle.black,
                    ),
                  ),
                ],
              ),
            ),

            /// 👤 INTRO CARD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: dark
                      ? const Color(0xFF1E1E1E)
                      : AppStyle.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: dark
                        ? Colors.grey.shade700
                        : const Color(0xFFE0E0E0),
                  ),
                ),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/Expert.jpg',
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Hi! I’m your thematic expert.\nHow can I help you?',
                        style: GoogleFonts.cormorant(
                          fontSize: 16,
                          color: dark
                              ? Colors.white
                              : AppStyle.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            /// 🧭 TABS
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  final active = _activeTab == index;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _activeTab = index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: active
                              ? AppStyle.primaryGradient
                              : null,
                          border: active
                              ? null
                              : Border.all(
                              color: const Color(0xFFE0E0E0)),
                        ),
                        child: Text(
                          _tabs[index],
                          style: GoogleFonts.cormorant(
                            fontSize: 14,
                            color: active
                                ? Colors.white
                                : (dark
                                ? Colors.white
                                : AppStyle.black),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 10),

            /// 💬 CHAT
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['isUser'];

                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin:
                      const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(
                        maxWidth:
                        MediaQuery.of(context).size.width *
                            0.7,
                      ),
                      decoration: BoxDecoration(
                        color: isUser
                            ? AppStyle.primary
                            : (dark
                            ? const Color(0xFF1E1E1E)
                            : AppStyle.white),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        msg['text'],
                        style: GoogleFonts.cormorant(
                          color: isUser
                              ? Colors.white
                              : (dark
                              ? Colors.white
                              : AppStyle.black),
                          fontSize: 15,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            /// ✍️ INPUT
            /// ✍️ INPUT
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [

                  /// INPUT BOX
                  Expanded(
                    child: Container(
                      height: 50, // ✅ FIXED HEIGHT
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: dark
                            ? const Color(0xFF1E1E1E)
                            : AppStyle.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: dark
                              ? Colors.grey.shade700
                              : const Color(0xFFE0E0E0),
                        ),
                      ),
                      child: Row(
                        children: [

                          /// 🎤 MIC
                          Icon(
                            Icons.mic,
                            size: 22,
                            color: Colors.grey.shade500,
                          ),

                          const SizedBox(width: 10),

                          /// ✏️ TEXT FIELD
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              cursorColor: AppStyle.primary,
                              style: GoogleFonts.cormorant(
                                fontSize: 16,
                                color: dark
                                    ? Colors.white
                                    : AppStyle.black,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Type message...',
                                hintStyle: GoogleFonts.cormorant(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),

                                /// ❌ REMOVE ALL BORDERS
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,

                                isDense: true,
                                contentPadding: EdgeInsets.zero, // ✅ CENTER ALIGN
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  /// 🚀 SEND BUTTON
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: AppStyle.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}