// lib/app/modules/edit_profile/controllers/edit_profile_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../profile/controllers/profile_controller.dart';

class EditProfileController extends GetxController {

  late TextEditingController nameController;
  late TextEditingController aboutController;

  var name         = ''.obs;
  var gender       = ''.obs;
  var relationship = ''.obs;
  var personality  = ''.obs;
  var smoke        = ''.obs;
  var drink        = ''.obs;
  var selectedDate = ''.obs;

  RxList<String> selectedVibesList = <String>[].obs;
  RxList<String> language          = <String>[].obs;

  var isOpen       = false.obs;
  var selectedVibe = ''.obs;

  var selectedProfession = ''.obs;
  var searchQuery        = ''.obs;

  final List<Map<String, String>> allProfessions = [
    {'icon': '🎓', 'name': 'Student'},
    {'icon': '💻', 'name': 'Software Developer'},
    {'icon': '🎨', 'name': 'Designer'},
    {'icon': '🩺', 'name': 'Doctor'},
    {'icon': '⚙️', 'name': 'Engineer'},
    {'icon': '👩‍🏫', 'name': 'Teacher'},
    {'icon': '📊', 'name': 'Business Analyst'},
    {'icon': '🎤', 'name': 'Content Creator'},
    {'icon': '📸', 'name': 'Photographer'},
    {'icon': '🍳', 'name': 'Chef'},
    {'icon': '⚖️', 'name': 'Lawyer'},
    {'icon': '🏋️', 'name': 'Fitness Trainer'},
  ];

  List<Map<String, String>> get filteredProfessions {
    if (searchQuery.value.isEmpty) return allProfessions;
    return allProfessions
        .where((p) => p['name']!
        .toLowerCase()
        .contains(searchQuery.value.toLowerCase()))
        .toList();
  }

  RxList<File?> photos = <File?>[null, null, null, null].obs;
  final ImagePicker _picker = ImagePicker();

  Future<void> pickFromGallery(int index) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final firstEmpty = photos.indexWhere((p) => p == null);
      if (firstEmpty != -1) {
        photos[firstEmpty] = File(image.path);
      } else {
        photos[index] = File(image.path);
      }
      photos.refresh();
    }
  }

  void removePhoto(int index) {
    photos[index] = null;
    photos.refresh();
  }

  RxList<Map<String, String>> socialList = <Map<String, String>>[
    {'image': 'assets/image/FacebookIcon.png', 'url': 'https://www.facebook.com/user...'},
    {'image': 'assets/image/insta.png',        'url': 'https://www.instagram.com/use...'},
    {'image': 'assets/image/in.png',           'url': 'https://www.LinkedIn.com/usern...'},
    {'image': 'assets/image/X.png',            'url': 'https://www.twitter.com/userns...'},
  ].obs;

  Future<void> openLink(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  // ── Save all edits to ProfileController + API ─────────────────────
  Future<void> saveProfile() async {
    final profileController = Get.find<ProfileController>();

    // Copy local edits → ProfileController
    profileController.name.value         = nameController.text.trim();
    profileController.profession.value   = selectedProfession.value;
    profileController.about.value        = aboutController.text.trim();
    profileController.gender.value       = gender.value;
    profileController.relationship.value = relationship.value;
    profileController.personality.value  = personality.value;
    profileController.smoke.value        = smoke.value;
    profileController.drink.value        = drink.value;
    profileController.selectedDate.value = selectedDate.value;
    profileController.vibes.assignAll(selectedVibesList);
    profileController.language.assignAll(language);

    // Push to API
    final ok = await profileController.saveToApi();
    if (ok) Get.back();
  }

  @override
  void onInit() {
    super.onInit();
    final profile = Get.find<ProfileController>();

    nameController  = TextEditingController(text: profile.name.value);
    aboutController = TextEditingController(text: profile.about.value);

    name.value               = profile.name.value;
    selectedProfession.value = profile.profession.value;
    gender.value             = profile.gender.value;
    relationship.value       = profile.relationship.value;
    personality.value        = profile.personality.value;
    smoke.value              = profile.smoke.value;
    drink.value              = profile.drink.value;
    selectedDate.value       = profile.selectedDate.value;
    selectedVibe.value       = profile.vibes.isNotEmpty ? profile.vibes.first : '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      language.assignAll(profile.language);
      selectedVibesList.assignAll(profile.vibes);
    });
  }

  @override
  void onClose() {
    nameController.dispose();
    aboutController.dispose();
    super.onClose();
  }
}