import 'package:get/get.dart';
import '../../editProfile/controllers/edit_profile_controller.dart';

class UpdatePersonalityController extends GetxController {
  var selectedPersonal = ''.obs;

  @override
  void onInit() {
    super.onInit();
    selectedPersonal.value = Get.find<EditProfileController>().personality.value;
  }

  void selectPersonal(String personal) {
    selectedPersonal.value = personal;
  }

  void updatePersonality() {
    if (selectedPersonal.value.isEmpty) {
      Get.snackbar(
        "Select Personality",
        "Please select a personality before updating.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    Get.find<EditProfileController>().personality.value = selectedPersonal.value;
    Get.back();
  }
}