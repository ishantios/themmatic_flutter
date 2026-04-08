import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/modules/IntroDetails/controllers/intro_details_controller.dart';
import '../app/modules/updatePersonality/controllers/update_personality_controller.dart';
import '../core/constant/styles.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constant/styles.dart';

class UpdatePersonalityController extends GetxController {
  var selectedPersonal = ''.obs;

  void selectPersonal(String personal) {
    selectedPersonal.value = personal;
  }
}

class UpdatePersonalityView extends StatelessWidget {
  final UpdatePersonalityController controller =
  Get.put(UpdatePersonalityController());

  UpdatePersonalityView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            Text("Update Your Personality", style: PopSemiBol),

            const SizedBox(height: 10),

            Text(
              "You can change this later. It’ll show on\nyour profile.",
              style: PopRe,
            ),

            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Personality(
                  title: "Introvert",
                  image: "assets/image/introvert.png",
                  controller: controller,
                ),
                const SizedBox(width: 20),
                Personality(
                  title: "Extrovert",
                  image: "assets/image/extrovert.png",
                  controller: controller,
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding:
          const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0XFFE07A5F),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Text("Update", style: PopMediu)),
          ),
        ),
      ),
    );
  }
}

class Personality extends StatelessWidget {
  final String title;
  final String image;
  final UpdatePersonalityController controller;

  const Personality({
    super.key,
    required this.title,
    required this.image,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected =
          controller.selectedPersonal.value == title;

      return GestureDetector(
        onTap: () => controller.selectPersonal(title),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 150,
          height: 140,
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white
                : const Color(0xFFF1F1F3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF2F5D62)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                image,
                width: 28,
                height: 28,
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: PopSemiBol.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      );
    });
  }
}
