import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../../Model/matches.dart';
import '../../../../Model/active_user_model.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/social_provider.dart';
import '../../IntroDetails/controllers/intro_details_controller.dart';
import '../../social/controllers/social_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SWIPE RESULT MODEL
// ─────────────────────────────────────────────────────────────────────────────

class SwipeResult {
  final bool success;
  final bool isMatch;
  final String message;

  const SwipeResult({
    required this.success,
    required this.isMatch,
    required this.message,
  });

  factory SwipeResult.fromJson(Map<String, dynamic> json) {
    return SwipeResult(
      success: (json['success'] as bool?) ?? false,
      isMatch: (json['isMatch'] as bool?) ?? false,
      message: (json['message'] as String?) ?? '',
    );
  }

  factory SwipeResult.error(String msg) =>
      SwipeResult(success: false, isMatch: false, message: msg);
}

// ─────────────────────────────────────────────────────────────────────────────
// SWIPE PROVIDER
// ─────────────────────────────────────────────────────────────────────────────

class _SwipeProvider {
  static const _base = 'https://api.tapclub.in';

  Future<SwipeResult> swipe({
    required String token,
    required String targetUserId,
    required int direction, // 1 = right (like), 0 = left (pass)
  }) async {
    try {
      final uri = Uri.parse('$_base/api/swipe');
      final res = await http
          .post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'userId': targetUserId,
          'swipe': direction,
        }),
      )
          .timeout(const Duration(seconds: 15));

      debugPrint('[SwipeProvider] status: ${res.statusCode}');
      debugPrint('[SwipeProvider] body:   ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        return SwipeResult.fromJson(json);
      }

      return SwipeResult.error('Server error (${res.statusCode})');
    } catch (e) {
      debugPrint('[SwipeProvider] error: $e');
      return SwipeResult.error('Network error. Please try again.');
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DISCOVER CONTROLLER
// ─────────────────────────────────────────────────────────────────────────────

class DiscoverController extends GetxController {
  final List<String> tabs = ["Discover", "Request", "Stories", "Matches"];
  RxInt selectedIndex = 0.obs;

  final SocialProvider _socialProvider = SocialProvider();
  final _SwipeProvider _swipeProvider = _SwipeProvider();

  TextEditingController searchController = TextEditingController();

  // ── Active Users (Discover Tab) ───────────────────────────────────────────
  RxList<ActiveUserModel> activeUsers = <ActiveUserModel>[].obs;
  RxBool isLoadingUsers = false.obs;
  RxString errorMessage = ''.obs;

  // ── Swipe state ───────────────────────────────────────────────────────────
  RxBool isSwipeLoading = false.obs;

  // ── Filter State ──────────────────────────────────────────────────────────
  RxString filterGender   = 'All'.obs;
  RxString filterHabit    = 'None'.obs;
  RxString filterVibe     = ''.obs;
  RxString filterLanguage = ''.obs;
  RxInt    filterMinAge   = 18.obs;
  RxInt    filterMaxAge   = 60.obs;

  // ── Getters ───────────────────────────────────────────────────────────────
  String get _token => AuthService.to.token.value;

  String get _socialId {
    try {
      return Get.find<SocialController>().activeCheckInSocialId.value;
    } catch (_) {
      return '';
    }
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────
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

  // ── Pre-fill filters from IntroDetailsController ──────────────────────────
  void _prefillFiltersFromIntro() {
    try {
      final intro = Get.find<IntroDetailsController>();

      if (intro.selectedLanguages.isNotEmpty) {
        final raw = intro.selectedLanguages.first;
        filterLanguage.value = raw.contains('(')
            ? raw.substring(0, raw.indexOf('(')).trim()
            : raw.trim();
      }

      if (intro.selectedGender.value.isNotEmpty) {
        filterGender.value = _capitalize(intro.selectedGender.value);
      }

      if (intro.selectedSmoke.value.isNotEmpty &&
          intro.selectedSmoke.value.toLowerCase() != 'no' &&
          intro.selectedSmoke.value.toLowerCase() != 'never') {
        filterHabit.value = _capitalize(intro.selectedSmoke.value);
      } else if (intro.selectedDrink.value.isNotEmpty &&
          intro.selectedDrink.value.toLowerCase() != 'no' &&
          intro.selectedDrink.value.toLowerCase() != 'never') {
        filterHabit.value = _capitalize(intro.selectedDrink.value);
      }

      if (intro.selectedVibes.isNotEmpty) {
        filterVibe.value = intro.selectedVibes.first;
      }

      final introAge = intro.ageObs.value;
      if (introAge > 0) {
        filterMinAge.value = (introAge - 5).clamp(18, 60);
        filterMaxAge.value = (introAge + 5).clamp(18, 60);
      }
    } catch (e) {
      debugPrint('DiscoverController._prefillFiltersFromIntro: $e');
    }
  }

  // ── Fetch Active Users ────────────────────────────────────────────────────
  Future<void> fetchActiveUsers() async {
    debugPrint('=== SOCIAL ID: $_socialId ===');
    debugPrint('=== TOKEN: ${_token.isEmpty ? "EMPTY" : "OK"} ===');

    if (_socialId.isEmpty) {
      errorMessage.value = 'Not checked in to any venue.';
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

      if (res.success && res.data is Map) {
        final List raw = (res.data['users'] as List?) ?? [];
        final currentUserId = AuthService.to.userId.value;

        activeUsers.value = raw
            .map((e) => ActiveUserModel.fromJson(e as Map<String, dynamic>))
            .where((u) => u.id != currentUserId) // 👈 apni profile filter out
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

  // ── SWIPE: Right (Knock / Like) ───────────────────────────────────────────
  /// Call this when the card flies right.
  /// Returns true if it was a match so the view can show a dialog.
  Future<bool> swipeRight(ActiveUserModel user) async {
    return _doSwipe(user: user, direction: 1);
  }

  // ── SWIPE: Left (Pass / Nope) ─────────────────────────────────────────────
  /// Call this when the card flies left.
  Future<bool> swipeLeft(ActiveUserModel user) async {
    return _doSwipe(user: user, direction: 0);
  }

  Future<bool> _doSwipe({
    required ActiveUserModel user,
    required int direction,
  }) async {
    if (isSwipeLoading.value) return false;
    if (_token.isEmpty) {
      debugPrint('[DiscoverController] swipe skipped: no token');
      return false;
    }

    isSwipeLoading.value = true;

    try {
      final result = await _swipeProvider.swipe(
        token: _token,
        targetUserId: user.id,
        direction: direction,
      );

      if (!result.success) {
        debugPrint('[DiscoverController] swipe failed: ${result.message}');
        return false;
      }

      debugPrint('[DiscoverController] swipe ok | isMatch=${result.isMatch}');
      return result.isMatch;
    } catch (e) {
      debugPrint('[DiscoverController] swipe exception: $e');
      return false;
    } finally {
      isSwipeLoading.value = false;
    }
  }

  // ── Apply Filters ─────────────────────────────────────────────────────────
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

  // ── Reset Filters ─────────────────────────────────────────────────────────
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

  // ── Tab ───────────────────────────────────────────────────────────────────
  void changeTab(int index) {
    selectedIndex.value = index;
  }

  void likeProfile()    => debugPrint('Liked');
  void dislikeProfile() => debugPrint('Disliked');

  // ── Matches ───────────────────────────────────────────────────────────────
  RxList<MatchModel>  matches         = <MatchModel>[].obs;
  RxList<MatchModel>  filteredMatches = <MatchModel>[].obs;

  void loadMatches() {
    matches.value = [
      MatchModel(name: "Alex Linderson", bio: "Romantic & Calm",   active: "Active 5 min ago",  image: "assets/image/alesx.png"),
      MatchModel(name: "Angel Dayna",    bio: "Spontaneous & Fun", active: "Active 15 min ago", image: "assets/image/angle.jpg"),
      MatchModel(name: "John Abraham",   bio: "Romantic & Fun",    active: "Active 30 min ago", image: "assets/image/jhon.png"),
      MatchModel(name: "Sabila Sayma",   bio: "Romantic & Calm",   active: "Active 16 min ago", image: "assets/image/sabila.png"),
      MatchModel(name: "John Borino",    bio: "Romantic & Calm",   active: "Active 26 min ago", image: "assets/image/boribo.png"),
    ];
  }

  void searchMatches() {
    final query = searchController.text.toLowerCase();
    filteredMatches.value = query.isEmpty
        ? matches
        : matches.where((m) => m.name.toLowerCase().contains(query)).toList();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();
}