// lib/app/modules/edit_profile/controllers/edit_profile_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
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

  // ── Photos ─────────────────────────────────────────────────────────
  RxList<File?> photos = <File?>[null, null, null, null].obs;
  final ImagePicker _picker = ImagePicker();

  /// Supports both Camera and Gallery
  Future<void> pickPhoto(int index, ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        Get.snackbar('Permission Denied', 'Camera permission is required');
        return;
      }
    }

    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      final firstEmpty  = photos.indexWhere((p) => p == null);
      final targetIndex = firstEmpty != -1 ? firstEmpty : index;
      photos[targetIndex] = File(image.path);
      photos.refresh();
      _syncPhotosToProfile();
    }
  }

  Future<void> pickFromGallery(int index) =>
      pickPhoto(index, ImageSource.gallery);

  void removePhoto(int index) {
    photos[index] = null;
    photos.refresh();
    _syncPhotosToProfile();
  }

  void _syncPhotosToProfile() {
    final profile = Get.find<ProfileController>();
    for (int i = 0; i < photos.length; i++) {
      profile.photos[i] = photos[i];
    }
    profile.photos.refresh();
    profile.profilePhoto.value = photos.firstWhereOrNull((p) => p != null);
  }

  // ── DOB ────────────────────────────────────────────────────────────
  void updateDobFromDate(DateTime date) {
    final month = _monthName(date.month);
    selectedDate.value = '$month ${date.day}, ${date.year}';
    final profile = Get.find<ProfileController>();
    profile.selectedDate.value = selectedDate.value;
    profile.updateAge();
  }

  String _monthName(int m) => [
    'January', 'February', 'March',    'April',
    'May',     'June',     'July',     'August',
    'September','October', 'November', 'December',
  ][m - 1];

  // ── Social Media ───────────────────────────────────────────────────
  RxList<Map<String, String>> socialList = <Map<String, String>>[
    {'image': 'assets/image/FacebookIcon.png', 'key': 'facebook',  'url': ''},
    {'image': 'assets/image/insta.png',        'key': 'instagram', 'url': ''},
    {'image': 'assets/image/in.png',           'key': 'linkedin',  'url': ''},
    {'image': 'assets/image/X.png',            'key': 'twitter',   'url': ''},
  ].obs;

  void updateSocialLink(int index, String url) {
    final updated = Map<String, String>.from(socialList[index]);
    updated['url'] = url.trim();
    socialList[index] = updated;
    socialList.refresh();
  }

  Future<void> openLink(String url) async {
    if (url.trim().isEmpty) return;
    String finalUrl = url.trim();
    if (!finalUrl.startsWith('http://') && !finalUrl.startsWith('https://')) {
      finalUrl = 'https://$finalUrl';
    }
    final uri = Uri.parse(finalUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Could not open link');
    }
  }

  // ── Save Profile ───────────────────────────────────────────────────
  Future<void> saveProfile() async {
    final profile = Get.find<ProfileController>();

    profile.name.value         = nameController.text.trim();
    profile.profession.value   = selectedProfession.value;
    profile.about.value        = aboutController.text.trim();
    profile.gender.value       = gender.value;
    profile.relationship.value = relationship.value;
    profile.personality.value  = personality.value;
    if (smoke.value.isNotEmpty) profile.smoke.value = smoke.value;
    if (drink.value.isNotEmpty) profile.drink.value = drink.value;
    profile.selectedDate.value = selectedDate.value;
    profile.vibes.assignAll(selectedVibesList);
    profile.language.assignAll(language);

    final Map<String, String> links = {};
    for (final item in socialList) {
      links[item['key']!] = item['url'] ?? '';
    }
    profile.socialLinks.assignAll(links);

    profile.updateAge();
    _syncPhotosToProfile();

    if (photos[0] != null) {
      final uploadOk = await profile.uploadProfilePhoto();
      if (!uploadOk) return;
    }

    final ok = await profile.saveToApi();
    if (ok) Get.back();
  }

  // ── Init ───────────────────────────────────────────────────────────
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

    for (int i = 0; i < profile.photos.length; i++) {
      photos[i] = profile.photos[i];
    }
    photos.refresh();

    final savedSocials = profile.socialLinks;
    for (int i = 0; i < socialList.length; i++) {
      final key = socialList[i]['key']!;
      if (savedSocials.containsKey(key)) {
        final updated = Map<String, String>.from(socialList[i]);
        updated['url'] = savedSocials[key] ?? '';
        socialList[i] = updated;
      }
    }
    socialList.refresh();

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