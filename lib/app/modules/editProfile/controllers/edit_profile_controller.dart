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

  // ✅ Local photos list — pre-filled from ProfileController on init
  RxList<File?> photos = <File?>[null, null, null, null].obs;
  final ImagePicker _picker = ImagePicker();

  Future<void> pickFromGallery(int index) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final firstEmpty  = photos.indexWhere((p) => p == null);
      final targetIndex = firstEmpty != -1 ? firstEmpty : index;
      final imageFile   = File(image.path);

      photos[targetIndex] = imageFile;
      photos.refresh();

      // ✅ Sync back to ProfileController so avatar + profile view update
      _syncPhotosToProfile();
    }
  }

  void removePhoto(int index) {
    photos[index] = null;
    photos.refresh();

    // ✅ Sync back to ProfileController
    _syncPhotosToProfile();
  }

  // ── Sync local photos → ProfileController ────────────────────────
  void _syncPhotosToProfile() {
    final profile = Get.find<ProfileController>();
    for (int i = 0; i < photos.length; i++) {
      profile.photos[i] = photos[i];
    }
    profile.photos.refresh();
    profile.profilePhoto.value = photos.firstWhereOrNull((p) => p != null);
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
    final profile = Get.find<ProfileController>();

    profile.name.value         = nameController.text.trim();
    profile.profession.value   = selectedProfession.value;
    profile.about.value        = aboutController.text.trim();
    profile.gender.value       = gender.value;
    profile.relationship.value = relationship.value;
    profile.personality.value  = personality.value;
    profile.smoke.value        = smoke.value;
    profile.drink.value        = drink.value;
    profile.selectedDate.value = selectedDate.value;
    profile.vibes.assignAll(selectedVibesList);
    profile.language.assignAll(language);

    // ✅ Final photo sync before saving
    _syncPhotosToProfile();

    // ✅ Upload slot 0 if it's a local file (changed by user)
    if (photos[0] != null) {
      await profile.uploadProfilePhoto();
    }

    final ok = await profile.saveToApi();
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

    // ✅ Pre-fill photo grid from ProfileController
    for (int i = 0; i < profile.photos.length; i++) {
      photos[i] = profile.photos[i];
    }
    photos.refresh();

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