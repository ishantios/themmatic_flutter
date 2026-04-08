import 'package:get/get.dart';
import '../../editProfile/controllers/edit_profile_controller.dart';

class UpdateLanguageController extends GetxController {
  var selectedLanguages = <int>[].obs;
  var searchText = ''.obs;

  var languages = [
    {"name": "English (US)",       "flag": "assets/image/us.png"},
    {"name": "Español (Spanish)",  "flag": "assets/image/spain.png"},
    {"name": "Français (French)",  "flag": "assets/image/france.png"},
    {"name": "Deutsch (German)",   "flag": "assets/image/German.png"},
    {"name": "Italiano (Italian)", "flag": "assets/image/italian.png"},
    {"name": "हिंदी (Hindi)",       "flag": "assets/image/hindi.png"},
    {"name": "தமிழ் (Tamil)",      "flag": "assets/image/tamil.png"},
    {"name": "తెలుగు (Telugu)",    "flag": "assets/image/telguu.png"},
    {"name": "বাংলা (Bengali)",    "flag": "assets/image/bangali.png"},
  ];

  @override
  void onInit() {
    super.onInit();
    // ✅ language is RxList<String> — no .split needed
    final currentList = Get.find<EditProfileController>().language;
    for (int i = 0; i < languages.length; i++) {
      if (currentList.contains(languages[i]['name'])) {
        selectedLanguages.add(i);
      }
    }
  }

  void toggleLanguage(int index) {
    if (selectedLanguages.contains(index)) {
      selectedLanguages.remove(index);
    } else {
      selectedLanguages.add(index);
    }
  }

  void updateLanguage() {
    if (selectedLanguages.isEmpty) {
      Get.snackbar(
        "Select Language",
        "Please select at least one language before updating.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    // ✅ Save as list, not joined string
    final selected = selectedLanguages
        .map((i) => languages[i]['name']!)
        .toList();
    Get.find<EditProfileController>().language.assignAll(selected);
    Get.back();
  }

  List<Map<String, String>> get filteredLanguages {
    if (searchText.value.isEmpty) return languages;
    return languages
        .where((lang) => lang['name']!
        .toLowerCase()
        .contains(searchText.value.toLowerCase()))
        .toList();
  }
}