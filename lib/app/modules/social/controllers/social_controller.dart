// lib/app/modules/social/controllers/social_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../Model/checked_in_user_model.dart';
import '../../../../Model/saocial_model.dart';
import '../../../../Model/social_photos_model.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/social_provider.dart';

class SocialController extends GetxController with WidgetsBindingObserver {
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

  // Cover photo URLs map: socialId -> coverUrl
  final RxMap<String, String> socialCoverUrls = <String, String>{}.obs;

  // Photos
  final Rx<SocialPhotosModel?> socialPhotos = Rx<SocialPhotosModel?>(null);
  final RxBool isPhotosLoading = false.obs;

  // SharedPreferences key
  static const String _kCheckInSocialId = 'active_checkin_social_id';

  // ── Computed ──────────────────────────────────────────────────────
  List<SocialModel> get filteredSocials {
    final list = currentTab.value == 0 ? socials : nearbySocials;
    if (searchQuery.value.isEmpty) return list;
    return list
        .where((s) =>
    s.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
        s.description
            .toLowerCase()
            .contains(searchQuery.value.toLowerCase()))
        .toList();
  }

  String get _token => AuthService.to.token.value;

  // ── Lifecycle ─────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this); // for app resume detection
    restoreActiveCheckIn(); // restore check-in state on start
    fetchAllSocials();
    fetchNearbySocials();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    searchController.dispose();
    super.onClose();
  }

  /// Re-sync when app comes back to foreground
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      restoreActiveCheckIn();
    }
  }

  // ── Persist Check-In Locally ──────────────────────────────────────

  Future<void> _saveCheckInLocally(String socialId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCheckInSocialId, socialId);
  }

  Future<void> _clearCheckInLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCheckInSocialId);
  }

  /// On app start / resume:
  /// 1. Try server endpoint (if available)
  /// 2. Fallback to SharedPreferences
  Future<void> restoreActiveCheckIn() async {
    try {
      final res = await _provider.getActiveCheckIn(_token);
      if (res.success && res.data is Map && res.data != null) {
        final checkIn =
        CheckInModel.fromJson(res.data as Map<String, dynamic>);
        if (checkIn.isActive) {
          activeCheckIn.value = checkIn;
          activeCheckInSocialId.value = checkIn.socialId;
          await _saveCheckInLocally(checkIn.socialId);
          debugPrint('Check-in restored from server: ${checkIn.socialId}');
          return;
        }
      }
      // Server says not active — clear everything
      activeCheckIn.value = null;
      activeCheckInSocialId.value = '';
      await _clearCheckInLocally();
    } catch (e) {
      // Server endpoint not available yet — use local fallback
      debugPrint('Server restore failed, using local fallback: $e');
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString(_kCheckInSocialId) ?? '';
      if (savedId.isNotEmpty) {
        activeCheckInSocialId.value = savedId;
        debugPrint('Check-in restored from local: $savedId');
      }
    }
  }

  // ── Photos ────────────────────────────────────────────────────────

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

  // ── Cover Photos for List ─────────────────────────────────────────

  Future<void> fetchAllCoverPhotos(List<SocialModel> list) async {
    for (final social in list) {
      if (socialCoverUrls.containsKey(social.id)) continue;
      try {
        final res = await _provider.getSocialPhotos(_token, social.id);
        if (res.success && res.data is Map) {
          final photos =
          SocialPhotosModel.fromJson(res.data as Map<String, dynamic>);
          final url = photos.cover?.photoUrl ?? '';
          socialCoverUrls[social.id] = url; // empty string = no cover (cached)
        }
      } catch (e) {
        debugPrint('Cover fetch error for ${social.id}: $e');
        socialCoverUrls[social.id] = '';
      }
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
        fetchAllCoverPhotos(socials);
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
        fetchAllCoverPhotos(nearbySocials);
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
    // Already checked in to this venue → checkout
    if (activeCheckInSocialId.value == socialId) {
      await doCheckOut(socialId);
      return;
    }
    // Checked in to a different venue → checkout first, then check in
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
        await _saveCheckInLocally(socialId);
        Get.snackbar(
          'Checked In! 🎉',
          'You\'re now checked into this venue',
          snackPosition: SnackPosition.TOP,
          backgroundColor:  Color(0xFFE07A5F),
          colorText: Color(0xffffffff),
          duration: const Duration(seconds: 2),
        );
        fetchActiveUsers(socialId);
      } else {
        final msg = res.message.toLowerCase();
        if (msg.contains('already checked') || msg.contains('check out first')) {
          // Server says already checked in — sync state from server/local
          await restoreActiveCheckIn();
          _showError('Already checked in somewhere. Check out first.');
        } else {
          _showError(res.message.isNotEmpty ? res.message : 'Check-in failed');
        }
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
        await _clearCheckInLocally(); // ← clear locally
        Get.snackbar(
          'Checked Out',
          'See you next time!',
          snackPosition: SnackPosition.TOP,
          backgroundColor:  Color(0xFFE07A5F),
          colorText: Color(0xffffffff),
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

  int _checkedInPage = 1;
  bool _hasNextPage = false;
  String _currentSocialIdForUsers = '';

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
      }
    } catch (e) {
      debugPrint('Checked-in users error: $e');
    } finally {
      isCheckedInUsersLoading.value = false;
    }
  }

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
      _checkedInPage--;
    } finally {
      isLoadingMoreUsers.value = false;
    }
  }

  // ── Tab ───────────────────────────────────────────────────────────
  void switchTab(int index) => currentTab.value = index;
}