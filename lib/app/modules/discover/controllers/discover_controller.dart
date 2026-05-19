import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../Model/matches.dart';
import '../../../../Model/active_user_model.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/social_provider.dart';
import '../../IntroDetails/controllers/intro_details_controller.dart';
import '../../social/controllers/social_controller.dart';

class DiscoverController extends GetxController {
  final List<String> tabs = ["Discover", "Request", "Stories", "Matches"];
  RxInt selectedIndex = 0.obs;

  final SocialProvider _socialProvider = SocialProvider();

  TextEditingController searchController = TextEditingController();

  // ── Active Users (Discover Tab) ───────────────────────────────────
  RxList<ActiveUserModel> activeUsers = <ActiveUserModel>[].obs;
  RxBool isLoadingUsers = false.obs;
  RxString errorMessage = ''.obs;

  // ── Filter State (synced with bottom sheet) ───────────────────────
  RxString filterGender   = 'All'.obs;
  RxString filterHabit    = 'None'.obs;
  RxString filterVibe     = ''.obs;
  RxString filterLanguage = ''.obs;
  RxInt    filterMinAge   = 18.obs;
  RxInt    filterMaxAge   = 60.obs;

  // ── Getters ───────────────────────────────────────────────────────
  String get _token => AuthService.to.token.value;

  String get _socialId {
    try {
      return Get.find<SocialController>().activeCheckInSocialId.value;
    } catch (_) {
      return '';
    }
  }

  // ── Lifecycle ─────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _prefillFiltersFromIntro();
    loadMatches();
    filteredMatches.assignAll(matches);
    searchController.addListener(searchMatches);
    fetchActiveUsers();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // ── Pre-fill filters from IntroDetailsController ──────────────────
  void _prefillFiltersFromIntro() {
    try {
      final intro = Get.find<IntroDetailsController>();

      // Language — take first selected language (strip flag/extra)
      if (intro.selectedLanguages.isNotEmpty) {
        final raw = intro.selectedLanguages.first;
        // "English (US)" → "English"
        filterLanguage.value = raw.contains('(')
            ? raw.substring(0, raw.indexOf('(')).trim()
            : raw.trim();
      }

      // Gender — from intro
      if (intro.selectedGender.value.isNotEmpty) {
        filterGender.value = _capitalize(intro.selectedGender.value);
      }

      // Habit — prefer smoke, fallback to drink
      if (intro.selectedSmoke.value.isNotEmpty &&
          intro.selectedSmoke.value.toLowerCase() != 'no' &&
          intro.selectedSmoke.value.toLowerCase() != 'never') {
        filterHabit.value = _capitalize(intro.selectedSmoke.value);
      } else if (intro.selectedDrink.value.isNotEmpty &&
          intro.selectedDrink.value.toLowerCase() != 'no' &&
          intro.selectedDrink.value.toLowerCase() != 'never') {
        filterHabit.value = _capitalize(intro.selectedDrink.value);
      }

      // Vibe — take first selected vibe
      if (intro.selectedVibes.isNotEmpty) {
        filterVibe.value = intro.selectedVibes.first;
      }

      // Age — derive from intro year ± 5 years
      final introAge = intro.ageObs.value;
      if (introAge > 0) {
        filterMinAge.value = (introAge - 5).clamp(18, 60);
        filterMaxAge.value = (introAge + 5).clamp(18, 60);
      }
    } catch (e) {
      debugPrint('DiscoverController._prefillFiltersFromIntro: $e');
      // IntroDetailsController not found — use defaults, no crash
    }
  }

  // ── Fetch Active Users ────────────────────────────────────────────
  Future<void> fetchActiveUsers() async {
    debugPrint('=== SOCIAL ID: $_socialId ===');
    debugPrint('=== TOKEN: ${_token.isEmpty ? "EMPTY" : "OK"}  ===');

    if (_socialId.isEmpty) {
      errorMessage.value = 'Not checked in to any venue.';
      debugPrint('=== STOPPED: socialId empty ===');
      return;
    }

    isLoadingUsers.value = true;
    errorMessage.value = '';

    try {
      final res = await _socialProvider.getActiveUsers(
        _token, _socialId,
        language: filterLanguage.value.isNotEmpty ? filterLanguage.value : null,
        gender:   filterGender.value != 'All'     ? filterGender.value   : null,
        minAge:   filterMinAge.value,
        maxAge:   filterMaxAge.value,
        habit:    filterHabit.value != 'None'     ? filterHabit.value    : null,
        vibe:     filterVibe.value.isNotEmpty      ? filterVibe.value     : null,
      );

      debugPrint('=== success: ${res.success} ===');
      debugPrint('=== message: ${res.message} ===');
      debugPrint('=== data: ${res.data} ===');

      if (res.success && res.data is Map) {
        final List raw = (res.data['users'] as List?) ?? [];
        activeUsers.value = raw
            .map((e) => ActiveUserModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        errorMessage.value = res.message.isNotEmpty
            ? res.message
            : 'Failed to load users.';
      }
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
      debugPrint('fetchActiveUsers error: $e');
    } finally {
      isLoadingUsers.value = false;
    }
  }

  // ── Apply Filters (called from bottom sheet) ──────────────────────
  void applyFilters({
    required String gender,
    required String habit,
    required String vibe,
    required String language,
    required int minAge,
    required int maxAge,
  }) {
    filterGender.value   = gender;
    filterHabit.value    = habit;
    filterVibe.value     = vibe;
    filterLanguage.value = language;
    filterMinAge.value   = minAge;
    filterMaxAge.value   = maxAge;
    fetchActiveUsers();
  }

  // ── Reset Filters ─────────────────────────────────────────────────
  void resetFilters() {
    filterGender.value   = 'All';
    filterHabit.value    = 'None';
    filterVibe.value     = '';
    filterLanguage.value = '';
    filterMinAge.value   = 18;
    filterMaxAge.value   = 60;
    _prefillFiltersFromIntro();
    fetchActiveUsers();
  }

  // ── Tab ───────────────────────────────────────────────────────────
  void changeTab(int index) {
    selectedIndex.value = index;
  }

  void likeProfile() => debugPrint('Liked');
  void dislikeProfile() => debugPrint('Disliked');

  // ── Matches ───────────────────────────────────────────────────────
  RxList<MatchModel> matches        = <MatchModel>[].obs;
  RxList<MatchModel> filteredMatches = <MatchModel>[].obs;

  void loadMatches() {
    matches.value = [
      MatchModel(name: "Alex Linderson", bio: "Romantic & Calm",     active: "Active 5 min ago",  image: "assets/image/alesx.png"),
      MatchModel(name: "Angel Dayna",    bio: "Spontaneous & Fun",   active: "Active 15 min ago", image: "assets/image/angle.jpg"),
      MatchModel(name: "John Abraham",   bio: "Romantic & Fun",      active: "Active 30 min ago", image: "assets/image/jhon.png"),
      MatchModel(name: "Sabila Sayma",   bio: "Romantic & Calm",     active: "Active 16 min ago", image: "assets/image/sabila.png"),
      MatchModel(name: "John Borino",    bio: "Romantic & Calm",     active: "Active 26 min ago", image: "assets/image/boribo.png"),
    ];
  }

  void searchMatches() {
    final query = searchController.text.toLowerCase();
    filteredMatches.value = query.isEmpty
        ? matches
        : matches.where((m) => m.name.toLowerCase().contains(query)).toList();
  }

  // ── Helpers ───────────────────────────────────────────────────────
  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();
}