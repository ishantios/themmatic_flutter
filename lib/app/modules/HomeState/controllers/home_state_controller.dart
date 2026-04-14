import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tap/app/routes/app_pages.dart';
import '../../../../core/constant/appcolors.dart';

class HomeStateController extends GetxController {
  // ── Text Controllers ──────────────────────────────────────────────
  final TextEditingController nameController   = TextEditingController();
  final TextEditingController emailController  = TextEditingController();
  final TextEditingController reviewController = TextEditingController(); // ✅ ADDED
  final GlobalKey<FormState> emailFormKey = GlobalKey<FormState>();

  // ── Step ──────────────────────────────────────────────────────────
  var currentStep = 1.obs;
  final int totalSteps = 10;

  void nextStep() {
    if (currentStep.value < totalSteps) {
      currentStep.value++;
    } else {
      Get.offAllNamed(Routes.allow);
    }
  }

  void previousStep() {
    if (currentStep.value > 1) currentStep.value--;
  }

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
    'Jan','Feb','March','April','May','June',
    'July','Aug','Sep','Oct','Nov','Dec',
  ];

  List<int> get days {
    final max = DateUtils.getDaysInMonth(selectedYear.value, selectedMonth.value);
    return List.generate(max, (i) => i + 1);
  }

  List<int> get years => List.generate(2026 - 1950 + 1, (i) => 1950 + i);

  final RxInt ageObs = 0.obs;

  void _updateAge() {
    ageObs.value = DateTime.now().year - selectedYear.value;
  }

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
    selectedYear.value = year;
    _updateAge();
    final max = DateUtils.getDaysInMonth(year, selectedMonth.value);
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

  void showEmailConfirmPopup() {
    Get.dialog(
      Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Want to keep up to date with all things Tap?",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                Obx(() => Text(
                  "We need to make sure that\n${email.value} is your email.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 15, color: Colors.grey, height: 1.4),
                )),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () { Get.back(); nextStep(); },
                      child: Text("Yes",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.colorGLColor)),
                    ),
                    GestureDetector(
                      onTap: () { Get.back(); nextStep(); },
                      child: Text("Maybe later",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.colorGLColor)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  // ── Type ──────────────────────────────────────────────────────────
  var selectedType = ''.obs;
  void selectType(String t) => selectedType.value = t;

  // ── Photos ────────────────────────────────────────────────────────
  RxList<File?> photos = List<File?>.filled(4, null, growable: false).obs;
  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage(int index, ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) photos[index] = File(image.path);
  }

  void removePhoto(int index) => photos[index] = null;

  bool validatePhotos() {
    final count = photos.where((p) => p != null).length;
    if (count < 1) {
      Get.snackbar('Error', 'Please add at least 1 photo');
      return false;
    }
    return true;
  }

  // ── Relationship ──────────────────────────────────────────────────
  var selectedRelation = ''.obs;
  void selectRelation(String r) => selectedRelation.value = r;

  final List<Map<String, String>> relationshipList = [
    {'title': 'Single',       'svg': 'bachelor'},
    {'title': 'Relationship', 'svg': 'love'},
    {'title': 'Engaged',      'svg': 'ring'},
    {'title': 'Married',      'svg': 'wedding'},
    {'title': 'Divorced',     'svg': 'broken-heart'},
    {'title': 'Widowed',      'svg': 'elder'},
  ];

  // ── Language ──────────────────────────────────────────────────────
  RxList<String> selectedLanguages = <String>[].obs;
  final List<Map<String, String>> allLanguages = const [
    {'name': 'English (US)',          'flag': '🇺🇸'},
    {'name': 'Español (Spanish)',      'flag': '🇪🇸'},
    {'name': 'Français (French)',      'flag': '🇫🇷'},
    {'name': 'Deutsch (German)',       'flag': '🇩🇪'},
    {'name': 'Italiano (Italian)',     'flag': '🇮🇹'},
    {'name': 'हिन्दी (Hindi)',           'flag': '🇮🇳'},
    {'name': 'தமிழ் (Tamil)',           'flag': '🇮🇳'},
    {'name': 'తెలుగు (Telugu)',         'flag': '🇮🇳'},
    {'name': 'বাংলা (Bengali)',         'flag': '🇧🇩'},
    {'name': 'Português (Portuguese)', 'flag': '🇧🇷'},
    {'name': '日本語 (Japanese)',       'flag': '🇯🇵'},
    {'name': '한국어 (Korean)',         'flag': '🇰🇷'},
  ];

  // ── Personality ───────────────────────────────────────────────────
  var selectedPersonal = ''.obs;
  void selectPersonal(String p) => selectedPersonal.value = p;

  // ── Habits ────────────────────────────────────────────────────────
  var selectedDrink = ''.obs;
  var selectedSmoke = ''.obs;

  // ── Vibes ─────────────────────────────────────────────────────────
  var selectedVibeTab = 'Calm'.obs;
  RxList<String> selectedVibes = <String>[].obs;
  final List<String> vibeTabs = ['Calm', 'Social', 'Romantic', 'Adventure', 'Growth'];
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
      selectedVibes.add(vibe);
    }
  }

  // ── Vibe Indicator Categories (for CategoryChips widget) ──────────
  var selectedIndex = 0.obs;
  final List<String> categories = [
    'Chill', 'Party', 'Music', 'Lounge'
  ];
  void selectCategory(int index) => selectedIndex.value = index;

  // ── Live Crowd Stats (for homeState widget) ───────────────────────
  var activeUsers = 0.obs;
  var male        = 0.0.obs;
  var female      = 0.0.obs;
  var other       = 0.0.obs;
  var age18_24    = 0.0.obs;
  var age25_30    = 0.0.obs;
  var age31_40    = 0.0.obs;

  void _loadMockStats() {
    activeUsers.value = 142;
    male.value        = 54;
    female.value      = 38;
    other.value       = 8;
    age18_24.value    = 0.45;
    age25_30.value    = 0.35;
    age31_40.value    = 0.20;
  }

  // ── Google Map ────────────────────────────────────────────────────
  final initialPosition = const LatLng(22.7196, 75.8577); // Indore
  RxList<Marker> markers = <Marker>[].obs;

  void onMapCreated(GoogleMapController mapController) {
    markers.add(
      Marker(
        markerId: const MarkerId('venue'),
        position: initialPosition,
        infoWindow: const InfoWindow(title: 'Event Venue'),
      ),
    );
  }

  // ── Lifecycle ─────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    selectedYear.value  = 2008;
    selectedMonth.value = 1;
    selectedDay.value   = 1;
    _updateAge();
    monthCtrl = FixedExtentScrollController(initialItem: selectedMonth.value - 1);
    dayCtrl   = FixedExtentScrollController(initialItem: selectedDay.value - 1);
    yearCtrl  = FixedExtentScrollController(initialItem: years.indexOf(selectedYear.value));
    _loadMockStats();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    reviewController.dispose(); // ✅ ADDED
    monthCtrl.dispose();
    dayCtrl.dispose();
    yearCtrl.dispose();
    super.onClose();
  }
}