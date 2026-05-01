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
    Get.put(HomeController(), permanent: true);
    Get.put(ChatController(), permanent: true);
    Get.put(SocialController(), permanent: true);
    Get.put(VibesController(), permanent: true);
    Get.put(MapController(), permanent: true);
  }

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
      body: Obx(
            () => Padding(
          padding: EdgeInsets.only(
            bottom: kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom,
          ),
          child: pageBuilders[controller.currentIndex.value](),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: CustomBottomNav(),
      ),
    );
  }
}