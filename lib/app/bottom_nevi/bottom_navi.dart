import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../modules/chat/controllers/chat_controller.dart';
import '../modules/chat/views/chat_view.dart';
import '../modules/map/views/map_view.dart';
import '../modules/social/controllers/social_controller.dart';
import '../modules/social/views/social_view.dart';
import '../modules/vibes/controllers/vibes_controller.dart';
import '../modules/vibes/views/vibes_view.dart';
import '../modules/home/controllers/home_controller.dart';
import 'custom_bottom.dart';
import '../modules/home/views/home_view.dart';
import '../modules/map/controllers/map_controller.dart';

class BottomNavView extends StatelessWidget {
  BottomNavView({super.key}) {
    // Register all tab controllers up front
    Get.put(HomeController());
    Get.put(ChatController());
    Get.put(SocialController());
    Get.put(VibesController());
    Get.put(MapController());
  }

  // Use builders (lazy) so views aren't created until actually shown
  final List<Widget Function()> pageBuilders = [
        () => SocialView(),
        () => const ChatView(),
        () => HomeView(),
        () => const VibesView(),
        () => MapView(),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Obx(() => pageBuilders[controller.currentIndex.value]()),
          Align(
            alignment: Alignment.bottomCenter,
            child: CustomBottomNav(),
          ),
        ],
      ),
    );
  }
}