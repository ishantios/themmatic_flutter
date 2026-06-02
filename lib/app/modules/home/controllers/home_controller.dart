import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../Model/event_model.dart';
import '../../../../Model/saocial_model.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/categories_provider.dart';
import '../../social/controllers/social_controller.dart';

class HomeController extends GetxController {
  final CategoriesProvider _categoriesProvider = CategoriesProvider();

  TextEditingController searchController = TextEditingController();

  var currentIndex = 2.obs;
  var currentPage  = 1.obs;

  late PageController pageController;

  void changeIndex(int index) => currentIndex.value = index;
  void onPageChanged(int index) => currentPage.value = index;

  // ── Live Crowd (mock) ─────────────────────────────────────────────
  var activeUsers = 100.obs;
  var male        = 47.obs;
  var female      = 45.obs;
  var other       = 8.obs;
  var age18_24    = 35.0.obs;
  var age25_30    = 45.0.obs;
  var age31_40    = 20.0.obs;

  Timer? timer;
  final random = Random();

  // ── Location ──────────────────────────────────────────────────────
  var cityName = 'Allow location'.obs;

  final List<Map<String, String>> recentLocations = [];

  void addRecentLocation(String city, String state) {
    recentLocations.removeWhere((e) => e["city"] == city);
    recentLocations.insert(0, {"city": city, "state": state});
    if (recentLocations.length > 5) recentLocations.removeLast();
  }

  Future<void> detectLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) { cityName.value = 'Turn on location'; return; }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          cityName.value = 'Permission Denied'; return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        cityName.value = 'Permission Denied'; return;
      }

      Position? pos = await Geolocator.getLastKnownPosition();
      pos ??= await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      ).timeout(const Duration(seconds: 10),
          onTimeout: () => throw Exception('Location timeout'));

      final placemarks = await placemarkFromCoordinates(
          pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final place   = placemarks.first;
        final city    = place.locality ?? place.subAdministrativeArea ?? '';
        final country = place.country ?? '';
        cityName.value = city.isNotEmpty ? '$city, $country' : country;
        addRecentLocation(
          city.isNotEmpty ? city : country,
          '${place.administrativeArea ?? ''}, $country',
        );
      } else {
        cityName.value = 'Unknown Location';
      }
    } catch (e) {
      cityName.value = 'Unknown Location';
      debugPrint('Location error: $e');
    }
  }

  void changeLocationManually(String city) => cityName.value = city;

  // ── Categories (from API) ─────────────────────────────────────────
  final RxList<SocialCategory> apiCategories   = <SocialCategory>[].obs;
  final RxBool isCategoriesLoading             = false.obs;
  final RxString selectedCategoryId            = ''.obs;

  Future<void> fetchCategories() async {
    isCategoriesLoading.value = true;
    try {
      final token = AuthService.to.token.value;
      final res   = await _categoriesProvider.getAllCategories(token);
      if (res.success) {
        apiCategories.value = res.data;
      } else {
        debugPrint('fetchCategories failed: ${res.message}');
      }
    } catch (e) {
      debugPrint('fetchCategories error: $e');
    } finally {
      isCategoriesLoading.value = false;
    }
  }

  void selectApiCategory(String categoryId) {
    if (selectedCategoryId.value == categoryId) {
      selectedCategoryId.value = '';
    } else {
      selectedCategoryId.value = categoryId;
    }
  }

  // ── Map ───────────────────────────────────────────────────────────
  final RxList<Marker> markers  = <Marker>[].obs;
  late LatLng initialPosition;
  GoogleMapController? mapController;

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  // ── Social (from arguments) ───────────────────────────────────────
  late SocialModel social;
  late String socialId;

  // ── Lifecycle ─────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    pageController = PageController(viewportFraction: 0.88, initialPage: 1);
    currentPage.value = 1;
    startLiveUpdates();
    detectLocation();
    fetchCategories();

    // ✅ Arguments se SocialModel lo aur API call karo
    if (Get.arguments != null && Get.arguments is SocialModel) {
      social   = Get.arguments as SocialModel;
      socialId = social.id;

      // Map position set karo
      initialPosition = (social.latitude != 0 && social.longitude != 0)
          ? LatLng(social.latitude, social.longitude)
          : const LatLng(22.7196, 75.8577);

      // Marker set karo
      if (social.latitude != 0 && social.longitude != 0) {
        markers.value = [
          Marker(
            markerId: MarkerId(social.id),
            position: LatLng(social.latitude, social.longitude),
            infoWindow: InfoWindow(title: social.name),
          ),
        ];
      }

      // ✅ API call karo
      final sc = Get.find<SocialController>();
      debugPrint('🏠 HomeStateController fetching for socialId: $socialId');
      sc.fetchSocialMeta(socialId);
      sc.fetchActiveUsers(socialId);
    } else {
      initialPosition = const LatLng(22.7196, 75.8577);
      debugPrint('⚠️ HomeStateController: No SocialModel in arguments');
    }
  }

  void startLiveUpdates() {
    timer = Timer.periodic(const Duration(seconds: 3), (_) {
      activeUsers.value = 80 + random.nextInt(50);

      int m = 40 + random.nextInt(20);
      int f = 40 + random.nextInt(20);
      male.value   = m;
      female.value = f;
      other.value  = 100 - (m + f);

      int a1 = 20 + random.nextInt(40);
      int a2 = 20 + random.nextInt(40);
      age18_24.value = a1.toDouble();
      age25_30.value = a2.toDouble();
      age31_40.value = (100 - a1 - a2).toDouble();
    });
  }

  @override
  void onClose() {
    timer?.cancel();
    pageController.dispose();
    super.onClose();
  }

  // ── Legacy static categories ──────────────────────────────────────
  var categories = [
    {"name": "Cafe",    "icon": "assets/image/cafe.png"},
    {"name": "Bars",    "icon": "assets/image/bars.png"},
    {"name": "Lounges", "icon": "assets/image/Lounges.png"},
    {"name": "Artists", "icon": "assets/image/artists.png"},
    {"name": "Events",  "icon": "assets/image/event.png"},
  ].obs;

  var selectedIndex = 0.obs;
  void selectCategory(int index) => selectedIndex.value = index;
}