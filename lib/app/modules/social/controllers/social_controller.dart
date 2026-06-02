// lib/app/modules/social/controllers/social_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../Model/checked_in_user_model.dart';
import '../../../../Model/saocial_model.dart';
import '../../../../Model/social_photos_model.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/social_provider.dart';
import '../../../routes/app_pages.dart';

class SocialController extends GetxController with WidgetsBindingObserver {
  final SocialProvider _provider = SocialProvider();

  final RxList<SocialModel> socials = <SocialModel>[].obs;
  final RxList<SocialModel> nearbySocials = <SocialModel>[].obs;
  final Rx<SocialModel?> selectedSocial = Rx<SocialModel?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isNearbyLoading = false.obs;
  final RxBool isCheckingIn = false.obs;

  // Per-venue loader — only the tapped card shows a spinner
  final RxString venueLoadingId = ''.obs;

  final RxString activeCheckInSocialId = ''.obs;
  final Rx<CheckInModel?> activeCheckIn = Rx<CheckInModel?>(null);

  final RxList activeUsers = [].obs;

  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  final RxInt currentTab = 0.obs;

  final RxMap<String, String> socialCoverUrls = <String, String>{}.obs;

  final Rx<SocialPhotosModel?> socialPhotos = Rx<SocialPhotosModel?>(null);
  final RxBool isPhotosLoading = false.obs;

  final Rx<Map<String, dynamic>?> socialMeta = Rx<Map<String, dynamic>?>(null);
  final RxBool isMetaLoading = false.obs;

  final RxMap<String, int> activeUserMap = <String, int>{}.obs;
  final RxMap<String, Map<String, dynamic>> socialMetaMap =
      <String, Map<String, dynamic>>{}.obs;

  // ✅ NEW — demographics computed from /active-users API response
  // Structure: { socialId: { 'gender': {'male': x, 'female': x, 'other': x}, 'age': {'18-24': x, ...} } }
  final RxMap<String, Map<String, dynamic>> activeUserDemographics =
      <String, Map<String, dynamic>>{}.obs;

  final RxList<Marker> mapMarkers = <Marker>[].obs;
  GoogleMapController? mapController;

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void initMapMarker(SocialModel social) {
    if (social.latitude == 0 && social.longitude == 0) {
      mapMarkers.clear();
      return;
    }
    mapMarkers.value = [
      Marker(
        markerId: MarkerId(social.id),
        position: LatLng(social.latitude, social.longitude),
        infoWindow: InfoWindow(title: social.name),
      ),
    ];
  }

  static const String _kCheckInSocialId = 'active_checkin_social_id';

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

  bool isVenueLoading(String socialId) => venueLoadingId.value == socialId;

  // ✅ Expose currently checked-in social id (null if none)
  String? get currentCheckedInId =>
      activeCheckInSocialId.value.isEmpty ? null : activeCheckInSocialId.value;

  // ── Lifecycle ─────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
    _initSequential();
  }

  Future<void> _initSequential() async {
    await restoreActiveCheckIn();
    fetchAllSocials();
    fetchNearbySocials();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    searchController.dispose();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      restoreActiveCheckIn();
    }
  }

  Future<void> _saveCheckInLocally(String socialId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCheckInSocialId, socialId);
  }

  Future<void> _clearCheckInLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCheckInSocialId);
  }

  // ── Defensive restore: handles any server response shape ──────────
  Future<void> restoreActiveCheckIn() async {
    try {
      final res = await _provider.getActiveCheckIn(_token);

      debugPrint('=== restoreActiveCheckIn ===');
      debugPrint('  success   : ${res.success}');
      debugPrint('  statusCode: ${res.statusCode}');
      debugPrint('  message   : ${res.message}');
      debugPrint('  data      : ${res.data}');
      debugPrint('  data type : ${res.data.runtimeType}');

      if (res.data is Map) {
        final raw = Map<String, dynamic>.from(res.data as Map);
        debugPrint('  data keys : ${raw.keys.toList()}');

        Map<String, dynamic>? checkInMap;
        if (raw.containsKey('id') || raw.containsKey('social_id')) {
          checkInMap = raw;
        } else if (raw['checkin'] is Map) {
          checkInMap = Map<String, dynamic>.from(raw['checkin'] as Map);
        } else if (raw['check_in'] is Map) {
          checkInMap = Map<String, dynamic>.from(raw['check_in'] as Map);
        } else if (raw['data'] is Map) {
          checkInMap = Map<String, dynamic>.from(raw['data'] as Map);
        }

        debugPrint('  resolved checkInMap: $checkInMap');

        if (checkInMap != null) {
          final String? socialId =
          (checkInMap['social_id'] ??
              checkInMap['socialId'] ??
              checkInMap['venue_id'] ??
              checkInMap['venueId'])
              ?.toString();

          final String status =
          (checkInMap['status'] ?? '').toString().toLowerCase();

          final bool hasNoCheckout = checkInMap['check_out_time'] == null &&
              checkInMap['checkout_time'] == null;

          final bool isActive = status == 'active' ||
              status == '1' ||
              status == 'true' ||
              (status.isEmpty && hasNoCheckout);

          debugPrint('  socialId : $socialId');
          debugPrint('  status   : $status');
          debugPrint('  isActive : $isActive');

          if (isActive && socialId != null && socialId.isNotEmpty) {
            activeCheckIn.value = CheckInModel.fromJson(checkInMap);
            activeCheckInSocialId.value = socialId;
            await _saveCheckInLocally(socialId);
            debugPrint('✅ Restored check-in for venue: $socialId');
            return;
          }
        }
      }

      activeCheckIn.value = null;
      activeCheckInSocialId.value = '';
      await _clearCheckInLocally();
      debugPrint('✅ No active check-in, state cleared.');
    } catch (e, st) {
      debugPrint('⚠️ restoreActiveCheckIn error: $e\n$st');
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString(_kCheckInSocialId) ?? '';
      if (savedId.isNotEmpty) {
        activeCheckInSocialId.value = savedId;
        debugPrint('✅ Restored from local: $savedId');
      }
    }
  }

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

  Future<void> fetchAllCoverPhotos(List<SocialModel> list) async {
    for (final social in list) {
      if (socialCoverUrls.containsKey(social.id)) continue;
      try {
        final res = await _provider.getSocialPhotos(_token, social.id);
        if (res.success && res.data is Map) {
          final photos =
          SocialPhotosModel.fromJson(res.data as Map<String, dynamic>);
          final url = photos.cover?.photoUrl ?? '';
          socialCoverUrls[social.id] = url;
        }
      } catch (e) {
        debugPrint('Cover fetch error for ${social.id}: $e');
        socialCoverUrls[social.id] = '';
      }
    }
  }

  Future<void> fetchSocialMeta(String socialId) async {
    isMetaLoading.value = true;
    socialMeta.value = null;
    try {
      final res = await _provider.getSocialMeta(_token, socialId);
      if (res.success && res.data is Map) {
        final meta =
        Map<String, dynamic>.from(res.data as Map<String, dynamic>);
        socialMeta.value = meta;
        socialMetaMap[socialId] = meta;
      }
    } catch (e) {
      debugPrint('Meta error: $e');
    } finally {
      isMetaLoading.value = false;
    }
  }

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

  // ✅ UPDATED — now computes gender + age demographics from user list
  Future<void> fetchActiveUsers(String socialId) async {
    try {
      final res = await _provider.getActiveUsers(_token, socialId);
      if (res.success && res.data is Map) {
        final List<dynamic> users =
            (res.data['users'] as List?) ?? [];

        activeUsers.value = users;
        activeUserMap[socialId] = users.length;

        // ── Compute demographics client-side ──────────────────────
        int male = 0, female = 0, other = 0;
        int age1824 = 0, age2534 = 0, age3544 = 0, age45p = 0;
        final now = DateTime.now();

        for (final u in users) {
          // Gender
          final gender =
          (u['gender'] as String? ?? '').toLowerCase().trim();
          if (gender == 'male') {
            male++;
          } else if (gender == 'female') {
            female++;
          } else {
            other++;
          }

          // Age from dob
          final dobStr = u['dob'] as String?;
          if (dobStr != null && dobStr.isNotEmpty) {
            final dob = DateTime.tryParse(dobStr);
            if (dob != null) {
              int age = now.year - dob.year;
              if (now.month < dob.month ||
                  (now.month == dob.month && now.day < dob.day)) {
                age--;
              }
              if (age >= 18 && age <= 24) {
                age1824++;
              } else if (age >= 25 && age <= 34) {
                age2534++;
              } else if (age >= 35 && age <= 44) {
                age3544++;
              } else if (age >= 45) {
                age45p++;
              }
            }
          }
        }

        // Store in map — live_crowd.dart will use this as fallback
        activeUserDemographics[socialId] = {
          'gender': {
            'male': male.toDouble(),
            'female': female.toDouble(),
            'other': other.toDouble(),
          },
          'age': {
            '18-24': age1824,
            '25-34': age2534,
            '35-44': age3544,
            '45+': age45p,
          },
        };

        debugPrint('✅ fetchActiveUsers [$socialId]'
            ' → users:${users.length}'
            ' male:$male female:$female other:$other'
            ' 18-24:$age1824 25-34:$age2534 35-44:$age3544 45+:$age45p');
      }
    } catch (e) {
      debugPrint('Active users error: $e');
    }
  }

  // ── Check-In / Check-Out ──────────────────────────────────────────

  Future<bool> handleCheckIn(String socialId) async {
    if (venueLoadingId.value.isNotEmpty) return false;

    // Already checked in here — do nothing
    if (activeCheckInSocialId.value == socialId) return false;

    // Checked in elsewhere — silent checkout first, then check in here
    if (activeCheckInSocialId.value.isNotEmpty) {
      await doCheckOut(activeCheckInSocialId.value);
    }

    return await doCheckIn(socialId);
  }

  Future<bool> doCheckIn(String socialId) async {
    venueLoadingId.value = socialId;
    isCheckingIn.value = true;
    try {
      final res = await _provider.checkIn(_token, socialId);

      debugPrint('=== doCheckIn ===');
      debugPrint('  success : ${res.success}');
      debugPrint('  message : ${res.message}');
      debugPrint('  data    : ${res.data}');

      if (res.success && res.data is Map) {
        activeCheckIn.value =
            CheckInModel.fromJson(res.data as Map<String, dynamic>);
        activeCheckInSocialId.value = socialId;
        await _saveCheckInLocally(socialId);
        fetchActiveUsers(socialId);
        fetchSocialMeta(socialId);
        return true;
      } else {
        final msg = res.message.toLowerCase();
        debugPrint('  failed msg: $msg');

        if (msg.contains('already') ||
            msg.contains('check out') ||
            msg.contains('checkout') ||
            msg.contains('another')) {
          await restoreActiveCheckIn();

          if (activeCheckInSocialId.value == socialId) return false;

          if (activeCheckInSocialId.value.isNotEmpty) {
            await doCheckOut(activeCheckInSocialId.value);
          }

          final retry = await _provider.checkIn(_token, socialId);
          debugPrint('=== doCheckIn retry ===');
          debugPrint('  success : ${retry.success}');
          debugPrint('  message : ${retry.message}');
          debugPrint('  data    : ${retry.data}');

          if (retry.success && retry.data is Map) {
            activeCheckIn.value =
                CheckInModel.fromJson(retry.data as Map<String, dynamic>);
            activeCheckInSocialId.value = socialId;
            await _saveCheckInLocally(socialId);
            fetchActiveUsers(socialId);
            fetchSocialMeta(socialId);
            return true;
          } else {
            _showError(retry.message.isNotEmpty
                ? retry.message
                : 'Check-in failed. Please try again.');
          }
        } else {
          _showError(
              res.message.isNotEmpty ? res.message : 'Check-in failed');
        }
        return false;
      }
    } catch (e) {
      _showError('Check-in error: $e');
      return false;
    } finally {
      venueLoadingId.value = '';
      isCheckingIn.value = false;
    }
  }

  Future<void> doCheckOut(String socialId) async {
    venueLoadingId.value = socialId;
    isCheckingIn.value = true;
    try {
      final res = await _provider.checkOut(_token, socialId);

      debugPrint('=== doCheckOut ===');
      debugPrint('  socialId: $socialId');
      debugPrint('  success : ${res.success}');
      debugPrint('  message : ${res.message}');
      debugPrint('  data    : ${res.data}');

      if (res.success) {
        activeCheckIn.value = null;
        activeCheckInSocialId.value = '';
        await _clearCheckInLocally();
        fetchSocialMeta(socialId);

        Get.snackbar(
          'Checked Out',
          'See you next time!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFE07A5F),
          colorText: const Color(0xffffffff),
          duration: const Duration(seconds: 2),
        );
      } else {
        final msg = res.message.toLowerCase();
        debugPrint('  checkout failed msg: $msg');
        activeCheckIn.value = null;
        activeCheckInSocialId.value = '';
        await _clearCheckInLocally();
      }
    } catch (e) {
      _showError('Check-out error: $e');
    } finally {
      venueLoadingId.value = '';
      isCheckingIn.value = false;
    }
  }

  bool isCheckedInTo(String socialId) =>
      activeCheckInSocialId.value == socialId;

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
      final res =
      await _provider.getCheckedInUsers(_token, socialId, page: 1);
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

  void switchTab(int index) => currentTab.value = index;
}