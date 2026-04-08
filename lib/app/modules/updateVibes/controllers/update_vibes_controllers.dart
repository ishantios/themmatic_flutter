import 'package:get/get.dart';
import '../../editProfile/controllers/edit_profile_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class UpdateVibesController extends GetxController {
  var selectedVibes = <String>[].obs;

  final Map<String, List<String>> vibeCategories = {
    'Calm': ['Calm', 'Peaceful', 'Cozy', 'Nature'],
    'Social': ['Party', 'Dance', 'Loud Music', 'fun', 'Outgoing'],
    'Romantic': ['Romantic', 'deep Talks'],
    'Adventure': ['Spontaneous', 'Adrenaline Junkie', 'Travel Buff', 'Creative'],
  };

  @override
  void onInit() {
    super.onInit();
    // ✅ renamed from vibes to selectedVibesList
    final current = Get.find<EditProfileController>().selectedVibesList;
    if (current.isNotEmpty) selectedVibes.assignAll(current);
  }

  void toggleVibe(String vibe) {
    if (selectedVibes.contains(vibe)) {
      selectedVibes.remove(vibe);
    } else {
      selectedVibes.add(vibe);
    }
  }

  void updateVibes() {
    if (selectedVibes.isEmpty) {
      Get.snackbar(
        "Select Vibe",
        "Please select at least one vibe before updating.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    // ✅ renamed from vibes to selectedVibesList
    Get.find<EditProfileController>().selectedVibesList.assignAll(selectedVibes);
    Get.find<ProfileController>().vibes.assignAll(selectedVibes);
    Get.back();
  }
}