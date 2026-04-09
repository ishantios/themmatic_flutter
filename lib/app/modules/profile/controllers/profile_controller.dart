// lib/app/modules/profile/controllers/profile_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constant/styles.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/auth_service.dart';

class ProfileController extends GetxController {
  final _api = AuthProvider();

  var isVerified = false.obs;
  var isLoading  = false.obs;

  final RxInt ageObs = 0.obs;

  // ── Static lists ───────────────────────────────────────────────────
  final List<Map<String, dynamic>> relationshipList = [
    {'title': 'Single',       'image': 'assets/image/single.png'},
    {'title': 'Relationship', 'image': 'assets/image/relationship.png'},
    {'title': 'Engaged',      'image': 'assets/image/engaged.png'},
    {'title': 'Married',      'image': 'assets/image/married.png'},
    {'title': 'Divorced',     'image': 'assets/image/broken.png'},
    {'title': 'Widowed',      'image': 'assets/image/widowed.png'},
  ];

  final List<Map<String, dynamic>> genderList = [
    {'title': 'Man',        'image': 'assets/image/Male.png'},
    {'title': 'Woman',      'image': 'assets/image/Female.png'},
    {'title': 'Non Binary', 'image': 'assets/image/Non.png'},
  ];

  // ── Observables ────────────────────────────────────────────────────
  RxString name         = ''.obs;
  RxString profession   = ''.obs;
  RxString about        = ''.obs;
  RxString gender       = ''.obs;
  RxString relationship = ''.obs;
  RxString personality  = ''.obs;
  RxString smoke        = ''.obs;
  RxString drink        = ''.obs;
  RxString selectedDate = ''.obs;
  RxList<String> vibes    = <String>[].obs;
  RxList<String> language = <String>[].obs;

  // ── Photo observables ──────────────────────────────────────────────
  final Rx<File?>     profilePhoto = Rx<File?>(null);
  final RxList<File?> photos       = <File?>[null, null, null, null].obs;

  // ── Cloudinary URL returned from POST /api/v1/profile/photo ───────
  RxString photoUrl = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadFromApi();
  }

  // ── Age helper ─────────────────────────────────────────────────────
  void updateAge() {
    if (selectedDate.value.isEmpty) return;
    try {
      final parts = selectedDate.value.split(' ');
      final year = int.parse(parts[2].replaceAll(',', ''));
      ageObs.value = DateTime.now().year - year;
    } catch (_) {
      ageObs.value = 0;
    }
  }

  // ── GET /api/v1/profile ────────────────────────────────────────────
  Future<void> loadFromApi() async {
    final token = AuthService.to.token.value;
    if (token.isEmpty) return;

    isLoading.value = true;
    try {
      final res = await _api.getProfile(token);
      if (res.success && res.data != null) {
        _mapFromJson(res.data as Map<String, dynamic>);
      } else {
        debugPrint('loadFromApi failed: ${res.message}');
      }
    } catch (e) {
      debugPrint('ProfileController.loadFromApi error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Map API response → observables ────────────────────────────────
  void _mapFromJson(Map<String, dynamic> d) {
    name.value         = d['name'] ?? '';
    gender.value       = _genderFromApi(d['gender'] ?? '');
    relationship.value = _relationshipFromApi(d['relationship_status'] ?? '');

    // "1993-04-04T00:00:00.000Z" → "April 04, 1993"
    if (d['dob'] != null) {
      final dob = DateTime.tryParse(d['dob']);
      if (dob != null) {
        final month = _monthName(dob.month);
        final day   = dob.day.toString().padLeft(2, '0');
        selectedDate.value = '$month $day, ${dob.year}';
        ageObs.value = DateTime.now().year - dob.year;
      }
    }

    // ✅ Load photo_url from API response into photoUrl observable
    if (d['photo_url'] != null && (d['photo_url'] as String).isNotEmpty) {
      photoUrl.value = d['photo_url'];
    }

    final meta = (d['meta'] as Map<String, dynamic>?) ?? {};
    profession.value = (meta['profession'] ?? '').toString();

    final onb = (meta['onboarding'] as Map<String, dynamic>?) ?? {};
    personality.value = _capitalise(onb['personality'] ?? '');

    final langs = onb['languages'];
    if (langs is List) {
      language.assignAll(langs.map((e) => e.toString()));
    }

    final vibesList = onb['vibes'];
    if (vibesList is List) {
      vibes.assignAll(vibesList.map((e) => _capitalise(e.toString())));
    }

    final habit = (onb['habit'] as Map<String, dynamic>?) ?? {};
    drink.value = _capitalise(habit['drink'] ?? '');
    smoke.value = _capitalise(habit['smoke'] ?? '');
  }

  // ── POST /api/v1/profile/photo ─────────────────────────────────────
  Future<bool> uploadProfilePhoto() async {
    final token = AuthService.to.token.value;
    if (token.isEmpty) return false;

    // slot 0 must have a file
    final file = photos[0];
    if (file == null) return false;

    isLoading.value = true;
    try {
      final res = await _api.uploadProfilePhoto(token, file);
      if (res.success && res.data != null) {
        final data = res.data as Map<String, dynamic>;
        final url  = data['photo_url'] ?? '';
        if (url.isNotEmpty) {
          photoUrl.value     = url;
          profilePhoto.value = file;   // keep local File reference
        }
        return true;
      } else {
        Get.snackbar('Error', res.message);
        return false;
      }
    } catch (e) {
      debugPrint('ProfileController.uploadProfilePhoto error: $e');
      Get.snackbar('Error', 'Photo upload failed');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── PUT /api/v1/profile ────────────────────────────────────────────
  Future<bool> saveToApi() async {
    final token = AuthService.to.token.value;
    if (token.isEmpty) {
      Get.snackbar('Error', 'Not logged in');
      return false;
    }

    isLoading.value = true;
    try {
      final body = _buildBody();
      final res  = await _api.updateProfile(token, body);
      if (res.success) {
        Get.snackbar(
          'Success', 'Profile updated!',
          backgroundColor: const Color(0xFF2F5D62),
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        return true;
      } else {
        Get.snackbar('Error', res.message);
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong');
      debugPrint('ProfileController.saveToApi error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── Build PUT body ─────────────────────────────────────────────────
  Map<String, dynamic> _buildBody() {
    String dobStr = '';
    if (selectedDate.value.isNotEmpty) {
      try {
        final parts = selectedDate.value.split(' ');
        final month = _monthIndex(parts[0]).toString().padLeft(2, '0');
        final day   = parts[1].replaceAll(',', '').padLeft(2, '0');
        final year  = parts[2];
        dobStr = '$year-$month-$day';
      } catch (_) {}
    }

    return {
      'name':                name.value.trim(),
      'gender':              _genderToApi(gender.value),
      'dob':                 dobStr,
      'relationship_status': _relationshipToApi(relationship.value),
      'meta': {
        'profession': profession.value,
        'onboarding': {
          'languages':   language.toList(),
          'vibes':       vibes.map((v) => v.toLowerCase()).toList(),
          'personality': personality.value.toLowerCase(),
          'step':        9,
          'completed':   true,
          'habit': {
            'drink': drink.value.toLowerCase(),
            'smoke': smoke.value.toLowerCase(),
          },
        },
      },
    };
  }

  // ── Gender: UI → API ───────────────────────────────────────────────
  String _genderToApi(String uiValue) {
    switch (uiValue.toLowerCase()) {
      case 'man':        return 'male';
      case 'woman':      return 'female';
      case 'non binary': return 'other';
      default:           return uiValue.toLowerCase();
    }
  }

  // ── Gender: API → UI ───────────────────────────────────────────────
  String _genderFromApi(String apiValue) {
    switch (apiValue.toLowerCase()) {
      case 'male':                       return 'Man';
      case 'female':                     return 'Woman';
      case 'other':
      case 'nonbinary':
      case 'non_binary':
      case 'non binary':                 return 'Non Binary';
      default:
        for (final g in genderList) {
          if ((g['title'] as String).toLowerCase() == apiValue.toLowerCase()) {
            return g['title'] as String;
          }
        }
        return _capitalise(apiValue);
    }
  }

  // ── Relationship: UI → API ─────────────────────────────────────────
  String _relationshipToApi(String uiValue) {
    switch (uiValue.toLowerCase()) {
      case 'single':       return 'single';
      case 'relationship': return 'in_a_relationship';
      case 'engaged':      return 'its_complicated';
      case 'married':      return 'married';
      case 'divorced':     return 'divorced';
      case 'widowed':      return 'widowed';
      default:             return uiValue.toLowerCase();
    }
  }

  // ── Relationship: API → UI ─────────────────────────────────────────
  String _relationshipFromApi(String apiValue) {
    switch (apiValue.toLowerCase()) {
      case 'single':            return 'Single';
      case 'in_a_relationship': return 'Relationship';
      case 'its_complicated':   return 'Engaged';
      case 'married':           return 'Married';
      case 'divorced':          return 'Divorced';
      case 'separated':         return 'Divorced';
      case 'widowed':           return 'Widowed';
      case 'prefer_not_say':    return 'Single';
      default:
        for (final r in relationshipList) {
          if ((r['title'] as String).toLowerCase() == apiValue.toLowerCase()) {
            return r['title'] as String;
          }
        }
        return _capitalise(apiValue);
    }
  }

  // ── Util ───────────────────────────────────────────────────────────
  String _capitalise(String s) =>
      s.isEmpty ? '' : s[0].toUpperCase() + s.substring(1).toLowerCase();

  String _monthName(int m) => [
    'January', 'February', 'March',     'April',
    'May',     'June',     'July',      'August',
    'September','October', 'November',  'December',
  ][m - 1];

  int _monthIndex(String name) {
    const months = [
      'january', 'february', 'march',    'april',
      'may',     'june',     'july',     'august',
      'september','october', 'november', 'december',
    ];
    final idx = months.indexOf(name.toLowerCase());
    return idx == -1 ? 1 : idx + 1;
  }
}

// ── Helper Widgets ──────────────────────────────────────────────────────────

class GenderProfile extends StatelessWidget {
  final String title;
  final IconData icon;
  const GenderProfile({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.65, color: Colors.black),
        const SizedBox(width: 5),
        Text(title),
      ],
    );
  }
}

Widget vibeChip(String text) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  decoration: BoxDecoration(
    color: const Color(0xFFE6F3F4),
    borderRadius: BorderRadius.circular(12),
  ),
  child: Text(text),
);

Widget languageChip(String text) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  decoration: BoxDecoration(
    color: const Color(0xFFE6F3F4),
    borderRadius: BorderRadius.circular(12),
  ),
  child: Text(text),
);