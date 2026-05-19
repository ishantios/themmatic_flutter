import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tap/app/routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';

class IntroDetailsController extends GetxController {
  var selectedType = ''.obs;

  void selectType(String value) {
    selectedType.value = value;
  }

  // ── Text Controllers ──────────────────────────────────────────────
  final TextEditingController nameController  = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final GlobalKey<FormState> emailFormKey     = GlobalKey<FormState>();

  // ── Step ──────────────────────────────────────────────────────────
  var currentStep = 1.obs;
  final int totalSteps = 9;

  void nextStep() {
    if (currentStep.value < totalSteps) {
      currentStep.value++;
    } else {
      _saveToProfile();
      _submitToApi();
      _uploadPhotos();
      Get.offAllNamed(Routes.allow);
    }
  }

  void previousStep() {
    if (currentStep.value > 1) currentStep.value--;
  }

  // ── Copy intro data → ProfileController ──────────────────────────
  void _saveToProfile() {
    final profile = Get.find<ProfileController>();

    profile.name.value         = nameController.text.trim();
    profile.profession.value   = selectedProfession.value;
    profile.gender.value       = selectedGender.value;
    profile.relationship.value = selectedRelation.value;
    profile.personality.value  = selectedPersonal.value;
    profile.smoke.value        = selectedSmoke.value;
    profile.drink.value        = selectedDrink.value;

    final month = _fullMonthName(selectedMonth.value);
    final day   = selectedDay.value.toString().padLeft(2, '0');
    profile.selectedDate.value = "$month $day, ${selectedYear.value}";

    profile.ageObs.value = DateTime.now().year - selectedYear.value;

    profile.language.assignAll(selectedLanguages);
    profile.vibes.assignAll(selectedVibes);

    for (int i = 0; i < photos.length; i++) {
      profile.photos[i] = photos[i];
    }
    profile.photos.refresh();

    profile.profilePhoto.value = photos.firstWhereOrNull((p) => p != null);
  }

  // ── Fire PUT /api/v1/profile (non-blocking) ───────────────────────
  Future<void> _submitToApi() async {
    try {
      await Get.find<ProfileController>().saveToApi();
    } catch (e) {
      debugPrint('IntroDetailsController._submitToApi error: $e');
    }
  }

  // ── Upload slot 0 photo → POST /api/v1/profile/photo ─────────────
  Future<void> _uploadPhotos() async {
    try {
      if (photos[0] != null) {
        await Get.find<ProfileController>().uploadProfilePhoto();
      }
    } catch (e) {
      debugPrint('IntroDetailsController._uploadPhotos error: $e');
    }
  }

  String _fullMonthName(int m) => [
    'January',  'February', 'March',    'April',
    'May',      'June',     'July',     'August',
    'September','October',  'November', 'December',
  ][m - 1];

  // ── Step 1: Name & Profession ─────────────────────────────────────
  var name = ''.obs;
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
  var selectedProfession = ''.obs;

  // ── Step 1: Date of Birth ─────────────────────────────────────────
  var selectedDay   = 1.obs;
  var selectedMonth = 1.obs;
  var selectedYear  = 2008.obs;

  final List<String> months = const [
    'Jan', 'Feb', 'March', 'April', 'May',  'June',
    'July','Aug', 'Sep',   'Oct',   'Nov',  'Dec',
  ];

  List<int> get days {
    final max = DateUtils.getDaysInMonth(selectedYear.value, selectedMonth.value);
    return List.generate(max, (i) => i + 1);
  }

  int get _maxBirthYear => DateTime.now().year - 18;
  List<int> get years => List.generate(_maxBirthYear - 1950 + 1, (i) => 1950 + i);

  final RxInt ageObs = 0.obs;
  void _updateAge() => ageObs.value = DateTime.now().year - selectedYear.value;

  late FixedExtentScrollController monthCtrl;
  late FixedExtentScrollController dayCtrl;
  late FixedExtentScrollController yearCtrl;

  void updateMonth(int month) {
    selectedMonth.value = month;
    final max = DateUtils.getDaysInMonth(selectedYear.value, month);
    if (selectedDay.value > max) {
      selectedDay.value = max;
      dayCtrl.jumpToItem(max - 1);
    }
  }

  void updateYear(int year) {
    final clampedYear = year.clamp(1950, _maxBirthYear);
    selectedYear.value = clampedYear;
    _updateAge();
    final max = DateUtils.getDaysInMonth(clampedYear, selectedMonth.value);
    if (selectedDay.value > max) {
      selectedDay.value = max;
      dayCtrl.jumpToItem(max - 1);
    }
  }

  // ── Step 2: Gender ────────────────────────────────────────────────
  var selectedGender = ''.obs;
  void selectGender(String g) => selectedGender.value = g;

  // ── Step 3: Email ─────────────────────────────────────────────────
  var email = ''.obs;
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final reg = RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!reg.hasMatch(value.trim())) return 'Enter a valid email';
    return null;
  }

  // ── Step 4: Relationship ──────────────────────────────────────────
  var selectedRelation = ''.obs;
  void selectRelation(String r) => selectedRelation.value = r;

  final List<Map<String, dynamic>> relationshipList = [
    {'title': 'Single',       'image': 'assets/image/bachelor (1).svg'},
    {'title': 'Relationship', 'image': 'assets/image/love (1).svg'},
    {'title': 'Engaged',      'image': 'assets/image/diamond-ring.svg'},
    {'title': 'Married',      'image': 'assets/image/wedding-rings (3).svg'},
    {'title': 'Divorced',     'image': 'assets/image/broken-heart (1).svg'},
    {'title': 'Widowed',      'image': 'assets/image/elder (1).svg'},
  ];

  // ── Step 5: Language ──────────────────────────────────────────────
  RxList<String> selectedLanguages = <String>[].obs;
  final List<Map<String, String>> allLanguages = const [
    {'name': 'English (US)',           'flag': '🇺🇸'},
    {'name': 'Español (Spanish)',       'flag': '🇪🇸'},
    {'name': 'Français (French)',       'flag': '🇫🇷'},
    {'name': 'Deutsch (German)',        'flag': '🇩🇪'},
    {'name': 'Italiano (Italian)',      'flag': '🇮🇹'},
    {'name': 'हिन्दी (Hindi)',            'flag': '🇮🇳'},
    {'name': 'தமிழ் (Tamil)',            'flag': '🇮🇳'},
    {'name': 'తెలుగు (Telugu)',          'flag': '🇮🇳'},
    {'name': 'বাংলা (Bengali)',          'flag': '🇧🇩'},
    {'name': 'Português (Portuguese)',  'flag': '🇧🇷'},
    {'name': '日本語 (Japanese)',        'flag': '🇯🇵'},
    {'name': '한국어 (Korean)',          'flag': '🇰🇷'},
  ];

  // ── Step 6: Personality ───────────────────────────────────────────
  var selectedPersonal = ''.obs;
  void selectPersonal(String p) => selectedPersonal.value = p;

  // ── Step 7: Habits ────────────────────────────────────────────────
  var selectedDrink = ''.obs;
  var selectedSmoke = ''.obs;

  // ── Step 8: Vibes ─────────────────────────────────────────────────
  var selectedVibeTab = 'Calm'.obs;
  RxList<String> selectedVibes = <String>[].obs;

  final Map<String, List<String>> vibeCategories = {
    'Calm':      ['Calm', 'Peaceful', 'Cozy', 'Nature'],
    'Social':    ['Party', 'Dance', 'Loud Music', 'Fun', 'Outgoing', 'Goofy'],
    'Romantic':  ['Romantic', 'Deep Talks'],
    'Adventure': ['Spontaneous', 'Adrenaline Junkie', 'Travel Buff'],
    'Growth':    ['Ambitious', 'Mindful', 'Reader', 'Creative'],
  };

  void toggleVibe(String vibe) {
    if (selectedVibes.contains(vibe)) {
      selectedVibes.remove(vibe);
    } else {
      if (selectedVibes.length >= 5) {
        Get.snackbar(
          'Limit Reached',
          'You can select maximum 5 vibes',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFE07A5F),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        return;
      }
      selectedVibes.add(vibe);
    }
  }

  // ── Step 9: Photos ────────────────────────────────────────────────
  RxList<File?> photos = <File?>[null, null, null, null].obs;
  final ImagePicker _picker = ImagePicker();

  // ── Loading state for face detection ─────────────────────────────
  final RxBool isProcessingPhoto = false.obs;

  // ── Sync all 4 slots + avatar to ProfileController ────────────────
  void _syncPhotosToProfile() {
    try {
      final profile = Get.find<ProfileController>();
      for (int i = 0; i < photos.length; i++) {
        profile.photos[i] = photos[i];
      }
      profile.photos.refresh();
      profile.profilePhoto.value = photos.firstWhereOrNull((p) => p != null);
    } catch (e) {
      debugPrint('IntroDetailsController._syncPhotosToProfile error: $e');
    }
  }

  // ── Pick → Crop → Face check → Save ──────────────────────────────
  Future<void> pickImage(int index, ImageSource source) async {
    // Save form state before camera launch (Android kills state on camera)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("name",        nameController.text);
    await prefs.setString("profession",  selectedProfession.value);
    await prefs.setString("gender",      selectedGender.value);
    await prefs.setString("relation",    selectedRelation.value);
    await prefs.setString("email",       emailController.text);
    await prefs.setString("personality", selectedPersonal.value);
    await prefs.setString("drink",       selectedDrink.value);
    await prefs.setString("smoke",       selectedSmoke.value);

    // Request camera permission if needed
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        Get.snackbar('Permission Denied', 'Camera permission is required');
        return;
      }
    }

    // Pick image
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 90,
    );
    if (picked == null) return;

    // Restore form data after camera closes
    await _restoreDataFromPrefs();

    // ── Step 1: Crop ──────────────────────────────────────────────
    final CroppedFile? cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 90,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Adjust Photo',
          toolbarColor: const Color(0xFF2A9D8F),
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: const Color(0xFF2A9D8F),
          backgroundColor: Colors.black,
          cropFrameColor: Colors.white,
          cropGridColor: Colors.white30,
          lockAspectRatio: true,
          hideBottomControls: false,
          showCropGrid: true,
          initAspectRatio: CropAspectRatioPreset.square,
        ),
      ],
    );

    if (cropped == null) return; // user cancelled crop

    // ── Step 2: Face detection (show loader) ──────────────────────
    isProcessingPhoto.value = true;

    try {
      final bool hasHuman = await _containsHumanFace(cropped.path);

      if (!hasHuman) {
        Get.snackbar(
          'No Person Detected',
          'Please upload a photo that clearly shows a human face.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFE07A5F),
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
          borderRadius: 12,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.face_retouching_off, color: Colors.white),
        );
        return;
      }

      // ── Step 3: Save to slot ────────────────────────────────────
      final int firstEmpty  = photos.indexWhere((p) => p == null);
      final int targetIndex = firstEmpty != -1 ? firstEmpty : index;

      photos[targetIndex] = File(cropped.path);
      photos.refresh();

      _syncPhotosToProfile();

    } finally {
      isProcessingPhoto.value = false;
    }
  }

  // ── On-device face detection ──────────────────────────────────────
  Future<bool> _containsHumanFace(String imagePath) async {
    final FaceDetector detector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableClassification: false,
        enableLandmarks: false,
        enableTracking: false,
        minFaceSize: 0.10, // detect faces that are ≥10% of image size
      ),
    );

    try {
      final InputImage inputImage = InputImage.fromFilePath(imagePath);
      final List<Face> faces = await detector.processImage(inputImage);
      return faces.isNotEmpty;
    } catch (e) {
      debugPrint('Face detection error: $e');
      return true; // fail-open: detection error should not block the user
    } finally {
      detector.close();
    }
  }

  void removePhoto(int index) {
    photos[index] = null;
    photos.refresh();
    _syncPhotosToProfile();
  }

  bool validatePhotos() {
    if (photos.where((p) => p != null).isEmpty) {
      Get.snackbar('Error', 'Please add at least 1 photo');
      return false;
    }
    return true;
  }

  // ── Lifecycle ─────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    selectedYear.value = DateTime.now().year - 18;
    selectedMonth.value = 1;
    selectedDay.value   = 1;
    _updateAge();
    monthCtrl = FixedExtentScrollController(initialItem: selectedMonth.value - 1);
    dayCtrl   = FixedExtentScrollController(initialItem: selectedDay.value - 1);
    yearCtrl  = FixedExtentScrollController(initialItem: years.indexOf(selectedYear.value));
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    monthCtrl.dispose();
    dayCtrl.dispose();
    yearCtrl.dispose();
    super.onClose();
  }

  // ── Restore data from SharedPreferences ──────────────────────────
  Future<void> _restoreDataFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    nameController.text      = prefs.getString("name")        ?? '';
    name.value               = nameController.text;
    selectedProfession.value = prefs.getString("profession")  ?? '';
    selectedGender.value     = prefs.getString("gender")      ?? '';
    selectedRelation.value   = prefs.getString("relation")    ?? '';
    emailController.text     = prefs.getString("email")       ?? '';
    email.value              = emailController.text;
    selectedPersonal.value   = prefs.getString("personality") ?? '';
    selectedDrink.value      = prefs.getString("drink")       ?? '';
    selectedSmoke.value      = prefs.getString("smoke")       ?? '';
  }
}