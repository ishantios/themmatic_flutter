import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../editProfile/controllers/edit_profile_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class UpdateGenderController extends GetxController {
  var selectedGender = "".obs;

  @override
  void onInit() {
    super.onInit();
    selectedGender.value = Get.find<EditProfileController>().gender.value;
  }

  void selectGender(String gender) {
    selectedGender.value = gender;
  }

  void updateGender() {
    if (selectedGender.value.isEmpty) {
      Get.snackbar(
        "Select Gender",
        "Please select a gender before updating.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    Get.find<EditProfileController>().gender.value = selectedGender.value;
    Get.find<ProfileController>().gender.value     = selectedGender.value;
    Get.back();
  }
}