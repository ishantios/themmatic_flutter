// lib/app/modules/social/controllers/social_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../Model/checked_in_user_model.dart';
import '../../../../Model/saocial_model.dart';
import '../../../../Model/social_photos_model.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/social_provider.dart';


class SocialController extends GetxController {
  final SocialProvider _provider = SocialProvider();

  // ── Observable State ──────────────────────────────────────────────
  final RxList<SocialModel> socials = <SocialModel>[].obs;
  final RxList<SocialModel> nearbySocials = <SocialModel>[].obs;
  final Rx<SocialModel?> selectedSocial = Rx<SocialModel?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isNearbyLoading = false.obs;
  final RxBool isCheckingIn = false.obs;

  // Tracks which social the user is currently checked into (null = none)
  final RxString activeCheckInSocialId = ''.obs;
  final Rx<CheckInModel?> activeCheckIn = Rx<CheckInModel?>(null);

  // Active users at a venue
  final RxList activeUsers = [].obs;

  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  // Current tab (0 = All, 1 = Nearby)
  final RxInt currentTab = 0.obs;

  // ── Computed ──────────────────────────────────────────────────────
  List<SocialModel> get filteredSocials {
    final list = currentTab.value == 0 ? socials : nearbySocials;
    if (searchQuery.value.isEmpty) return list;
    return list
        .where((s) =>
    s.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
        s.description.toLowerCase().contains(searchQuery.value.toLowerCase()))
        .toList();
  }

  String get _token => AuthService.to.token.value;

  // ── Lifecycle ─────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    fetchAllSocials();
    fetchNearbySocials();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // Add this observable near the top of the class:
  final Rx<SocialPhotosModel?> socialPhotos = Rx<SocialPhotosModel?>(null);
  final RxBool isPhotosLoading = false.obs;

  // Add this method:
  Future<void> fetchSocialPhotos(String socialId) async {
    isPhotosLoading.value = true;
    socialPhotos.value = null;
    try {
      final res = await _provider.getSocialPhotos(_token, socialId);
      if (res.success && res.data is Map) {
        socialPhotos.value =
            SocialPhotosModel.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('Photos error: $e');
    } finally {
      isPhotosLoading.value = false;
    }
  }
  // ── API Calls ─────────────────────────────────────────────────────

  Future<void> fetchAllSocials() async {
    isLoading.value = true;
    try {
      final res = await _provider.getAllSocials(_token);
      if (res.success && res.data is List) {
        socials.value = (res.data as List)
            .map((e) => SocialModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        _showError('Failed to load socials');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchNearbySocials({double radius = 5}) async {
    isNearbyLoading.value = true;
    try {
      final position = await _getCurrentPosition();
      if (position == null) {
        isNearbyLoading.value = false;
        return;
      }
      final res = await _provider.getNearbySocials(
        token: _token,
        lat: position.latitude,
        lng: position.longitude,
        radius: radius,
      );
      if (res.success && res.data is List) {
        nearbySocials.value = (res.data as List)
            .map((e) => SocialModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('Nearby socials error: $e');
    } finally {
      isNearbyLoading.value = false;
    }
  }

  Future<void> fetchSocialById(String socialId) async {
    try {
      final res = await _provider.getSocialById(_token, socialId);
      if (res.success && res.data is Map) {
        selectedSocial.value =
            SocialModel.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      _showError('Error loading venue: $e');
    }
  }

  Future<void> fetchActiveUsers(String socialId) async {
    try {
      final res = await _provider.getActiveUsers(_token, socialId);
      if (res.success && res.data is Map) {
        activeUsers.value = (res.data['users'] as List?) ?? [];
      }
    } catch (e) {
      debugPrint('Active users error: $e');
    }
  }

  // ── Check-In / Check-Out ──────────────────────────────────────────

  Future<void> handleCheckIn(String socialId) async {
    // If already checked in to this venue, do checkout instead
    if (activeCheckInSocialId.value == socialId) {
      await doCheckOut(socialId);
      return;
    }
    // If checked in to a different venue, checkout first
    if (activeCheckInSocialId.value.isNotEmpty) {
      await doCheckOut(activeCheckInSocialId.value);
    }
    await doCheckIn(socialId);
  }

  Future<void> doCheckIn(String socialId) async {
    isCheckingIn.value = true;
    try {
      final res = await _provider.checkIn(_token, socialId);
      if (res.success && res.data is Map) {
        activeCheckIn.value =
            CheckInModel.fromJson(res.data as Map<String, dynamic>);
        activeCheckInSocialId.value = socialId;
        Get.snackbar(
          'Checked In! 🎉',
          'You\'re now checked into this venue',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Get.theme.colorScheme.onPrimary,
          duration: const Duration(seconds: 2),
        );
        fetchActiveUsers(socialId);
      } else {
        _showError(res.message.isNotEmpty ? res.message : 'Check-in failed');
      }
    } catch (e) {
      _showError('Check-in error: $e');
    } finally {
      isCheckingIn.value = false;
    }
  }

  Future<void> doCheckOut(String socialId) async {
    isCheckingIn.value = true;
    try {
      final res = await _provider.checkOut(_token, socialId);
      if (res.success) {
        activeCheckIn.value = null;
        activeCheckInSocialId.value = '';
        Get.snackbar(
          'Checked Out',
          'See you next time!',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      } else {
        _showError(res.message.isNotEmpty ? res.message : 'Check-out failed');
      }
    } catch (e) {
      _showError('Check-out error: $e');
    } finally {
      isCheckingIn.value = false;
    }
  }

  bool isCheckedInTo(String socialId) =>
      activeCheckInSocialId.value == socialId;

  // ── Location ──────────────────────────────────────────────────────

  Future<Position?> _getCurrentPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showError('Location services are disabled.');
        return null;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showError('Location permission denied.');
          return null;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _showError('Location permission permanently denied.');
        return null;
      }
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      debugPrint('Location error: $e');
      return null;
    }
  }

  void _showError(String msg) {
    Get.snackbar('Error', msg,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3));
  }
  // ── Checked-In Users State ────────────────────────────────────────
  final RxList<CheckedInUser> checkedInUsers = <CheckedInUser>[].obs;
  final RxBool isCheckedInUsersLoading = false.obs;
  final RxBool isLoadingMoreUsers = false.obs;

  // Pagination state
  int _checkedInPage = 1;
  bool _hasNextPage = false;
  String _currentSocialIdForUsers = '';

  /// Fetch first page (resets list). Call when detail screen opens.
  Future<void> fetchCheckedInUsers(String socialId) async {
    _checkedInPage = 1;
    _currentSocialIdForUsers = socialId;
    checkedInUsers.clear();
    isCheckedInUsersLoading.value = true;

    try {
      final res = await _provider.getCheckedInUsers(_token, socialId, page: 1);
      if (res.success && res.data is List) {
        checkedInUsers.value = (res.data as List)
            .map((e) => CheckedInUser.fromJson(e as Map<String, dynamic>))
            .toList();

        // Parse pagination from full body
        // NOTE: pagination is at root level, not inside data —
        // so we need to handle it in the provider response.
        // Use the extended version below (see social_provider_checkedin_addition.dart)
      }
    } catch (e) {
      debugPrint('Checked-in users error: $e');
    } finally {
      isCheckedInUsersLoading.value = false;
    }
  }

  /// Load next page (append). Call on scroll-to-end.
  Future<void> fetchMoreCheckedInUsers() async {
    if (!_hasNextPage || isLoadingMoreUsers.value) return;
    isLoadingMoreUsers.value = true;
    _checkedInPage++;

    try {
      final res = await _provider.getCheckedInUsers(
        _token,
        _currentSocialIdForUsers,
        page: _checkedInPage,
      );
      if (res.success && res.data is List) {
        final more = (res.data as List)
            .map((e) => CheckedInUser.fromJson(e as Map<String, dynamic>))
            .toList();
        checkedInUsers.addAll(more);
      }
    } catch (e) {
      debugPrint('Load more users error: $e');
      _checkedInPage--; // revert on failure
    } finally {
      isLoadingMoreUsers.value = false;
    }
  }

  // ── Tab ───────────────────────────────────────────────────────────
  void switchTab(int index) => currentTab.value = index;
}