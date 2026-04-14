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
  RxString about        = ''.obs;   // maps to meta.onboarding.what_brings_you_here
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

  // ── Cloudinary URL ─────────────────────────────────────────────────
  RxString photoUrl = ''.obs;

  // ── Social links map — keys match API: instagram/linkedin/twitter/facebook
  RxMap<String, String> socialLinks = <String, String>{
    'facebook':  '',
    'instagram': '',
    'linkedin':  '',
    'twitter':   '',
  }.obs;

  @override
  void onInit() {
    super.onInit();
    loadFromApi();
  }

  // ── Reset ──────────────────────────────────────────────────────────
  void _resetFields() {
    name.value         = '';
    profession.value   = '';
    about.value        = '';
    gender.value       = '';
    relationship.value = '';
    personality.value  = '';
    smoke.value        = '';
    drink.value        = '';
    selectedDate.value = '';
    photoUrl.value     = '';
    ageObs.value       = 0;
    vibes.clear();
    language.clear();
    photos.assignAll([null, null, null, null]);
    profilePhoto.value = null;
    socialLinks.assignAll({
      'facebook':  '',
      'instagram': '',
      'linkedin':  '',
      'twitter':   '',
    });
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
        _resetFields();
        mapFromJson(res.data as Map<String, dynamic>);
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
  // API shape:
  // {
  //   name, gender, dob, relationship_status, photo_url,
  //   meta: {
  //     profession,
  //     habits: { drink, smoke },   ← may be null
  //     socials: { instagram, linkedin, twitter, facebook },
  //     onboarding: {
  //       what_brings_you_here, languages, vibes,
  //       personality, habit: { drink, smoke }
  //     }
  //   }
  // }
  void mapFromJson(Map<String, dynamic> d) {
    name.value         = d['name'] ?? '';
    gender.value       = _genderFromApi(d['gender'] ?? '');
    relationship.value = _relationshipFromApi(d['relationship_status'] ?? '');

    if (d['dob'] != null) {
      final dob = DateTime.tryParse(d['dob']);
      if (dob != null) {
        final month = _monthName(dob.month);
        final day   = dob.day.toString().padLeft(2, '0');
        selectedDate.value = '$month $day, ${dob.year}';
        ageObs.value = DateTime.now().year - dob.year;
      }
    }

    if (d['photo_url'] != null && (d['photo_url'] as String).isNotEmpty) {
      photoUrl.value = d['photo_url'];
    }

    // ── meta ──────────────────────────────────────────────────────────
    final meta = (d['meta'] as Map<String, dynamic>?) ?? {};
    profession.value = (meta['profession'] ?? '').toString();

    // ── meta.socials (NOT top-level social_links) ─────────────────────
    final socials = (meta['socials'] as Map<String, dynamic>?) ?? {};
    socialLinks.assignAll({
      'facebook':  (socials['facebook']  ?? '').toString(),
      'instagram': (socials['instagram'] ?? '').toString(),
      'linkedin':  (socials['linkedin']  ?? '').toString(),
      'twitter':   (socials['twitter']   ?? '').toString(),
    });

    // ── meta.onboarding ───────────────────────────────────────────────
    final onb = (meta['onboarding'] as Map<String, dynamic>?) ?? {};

    // about / bio — stored as what_brings_you_here
    about.value = (onb['what_brings_you_here'] ?? '').toString();

    personality.value = _capitalise(onb['personality'] ?? '');

    final langs = onb['languages'];
    if (langs is List) {
      language.assignAll(langs.map((e) => e.toString()));
    }

    final vibesList = onb['vibes'];
    if (vibesList is List) {
      vibes.assignAll(vibesList.map((e) => _capitalise(e.toString())));
    }

    // habits: prefer meta.habits, fallback to onboarding.habit
    final metaHabits = (meta['habits'] as Map<String, dynamic>?) ?? {};
    final onbHabit   = (onb['habit']  as Map<String, dynamic>?) ?? {};

    final drinkVal = metaHabits['drink'] ?? onbHabit['drink'] ?? '';
    final smokeVal = metaHabits['smoke'] ?? onbHabit['smoke'] ?? '';

    drink.value = _capitalise(drinkVal.toString());
    smoke.value = _capitalise(smokeVal.toString());
  }

  // ── POST /api/v1/profile/photo ─────────────────────────────────────
  Future<bool> uploadProfilePhoto() async {
    final token = AuthService.to.token.value;
    if (token.isEmpty) return false;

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
          profilePhoto.value = file;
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
      debugPrint('>>> BODY SENT TO API: $body');
      final res = await _api.updateProfile(token, body);
      if (res.success) {
        // snapshot values that might not be returned by server
        final savedDrink   = drink.value;
        final savedSmoke   = smoke.value;
        final savedAbout   = about.value;
        final savedSocials = Map<String, String>.from(socialLinks);

        if (res.data != null) {
          mapFromJson(res.data as Map<String, dynamic>);
        }

        // restore if server didn't echo them back
        if (drink.value.isEmpty && savedDrink.isNotEmpty) drink.value = savedDrink;
        if (smoke.value.isEmpty && savedSmoke.isNotEmpty) smoke.value = savedSmoke;
        if (about.value.isEmpty && savedAbout.isNotEmpty) about.value = savedAbout;

        savedSocials.forEach((key, val) {
          if (val.isNotEmpty && (socialLinks[key]?.isEmpty ?? true)) {
            socialLinks[key] = val;
          }
        });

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

  // ── Build PUT body — matches the POST shape the API accepts ───────
  // {
  //   name, gender, dob, relationship_status,
  //   meta: {
  //     profession,
  //     socials: { ... },          ← NOT social_links at root
  //     onboarding: {
  //       what_brings_you_here,   ← about / bio
  //       languages, vibes, personality,
  //       step, completed,
  //       habit: { drink, smoke }
  //     }
  //   }
  // }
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

    final habitMap = {
      'drink': drink.value.toLowerCase(),
      'smoke': smoke.value.toLowerCase(),
    };

    return {
      'name':                name.value.trim(),
      'gender':              _genderToApi(gender.value),
      'dob':                 dobStr,
      'relationship_status': _relationshipToApi(relationship.value),
      'meta': {
        'profession': profession.value,
        // socials lives inside meta — matches API shape
        'socials': {
          'facebook':  socialLinks['facebook']  ?? '',
          'instagram': socialLinks['instagram'] ?? '',
          'linkedin':  socialLinks['linkedin']  ?? '',
          'twitter':   socialLinks['twitter']   ?? '',
        },
        'onboarding': {
          'what_brings_you_here': about.value.trim(), // about / bio
          'languages':   language.toList(),
          'vibes':       vibes.map((v) => v.toLowerCase()).toList(),
          'personality': personality.value.toLowerCase(),
          'step':        9,
          'completed':   true,
          'habit':       habitMap,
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
      case 'male':        return 'Man';
      case 'female':      return 'Woman';
      case 'other':
      case 'nonbinary':
      case 'non_binary':
      case 'non binary':  return 'Non Binary';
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

// ── Helper Widgets ─────────────────────────────────────────────────────────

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