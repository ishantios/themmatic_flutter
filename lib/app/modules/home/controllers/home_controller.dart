import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../../../../Model/event_model.dart';

class HomeController extends GetxController {
  TextEditingController searchController = TextEditingController();

  var currentIndex = 2.obs;
  var currentPage = 1.obs;

  late PageController pageController;

  void changeIndex(int index) {
    currentIndex.value = index;
  }

  List<EventModel> events = [
    EventModel(
      image: "assets/image/arjit.jpg",
      title: "Arijit Singh – I Am Home India Tour 2025–26 | Indore",
      date: "Sat, 22 Nov, 7:00PM",
      location: "India",
      rating: 4.1,
    ),
    EventModel(
      image: "assets/image/smash.png",
      title: "Live Concert Night | Bhopal",
      date: "Sun, 10 Dec, 6:00PM",
      location: "India",
      rating: 4.3,
    ),
    EventModel(
      image: "assets/image/person_pic.jpg",
      title: "Music Fest 2026 | Delhi",
      date: "Mon, 5 Jan, 8:00PM",
      location: "India",
      rating: 4.5,
    ),
  ];

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  // ── Live Crowd ────────────────────────────────────────────────
  var activeUsers = 100.obs;

  var male   = 47.obs;
  var female = 45.obs;
  var other  = 8.obs;

  var age18_24 = 35.0.obs;
  var age25_30 = 45.0.obs;
  var age31_40 = 20.0.obs;

  Timer? timer;
  final random = Random();

  // ── Location ──────────────────────────────────────────────────
  var cityName = 'Allow location'.obs;

  // Recent locations list — dynamic, updated when user selects a city
  final List<Map<String, String>> recentLocations = [];

  /// Add a location to recent list (avoids duplicates, max 5)
  void addRecentLocation(String city, String state) {
    recentLocations.removeWhere((e) => e["city"] == city);
    recentLocations.insert(0, {"city": city, "state": state});
    if (recentLocations.length > 5) {
      recentLocations.removeLast();
    }
  }

  Future<void> detectLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        cityName.value = 'Turn on location';
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          cityName.value = 'Permission Denied';
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        cityName.value = 'Permission Denied';
        return;
      }

      // Try last known position first (instant)
      Position? pos = await Geolocator.getLastKnownPosition();

      // Fall back to current position with timeout
      pos ??= await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Location timeout'),
      );

      final placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );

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

  void changeLocationManually(String city) {
    cityName.value = city;
  }
  // ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();

    // ✅ Initialize here so initialPage works correctly
    pageController = PageController(
      viewportFraction: 0.88,
      initialPage: 1,
    );

    currentPage.value = 1;

    startLiveUpdates();
    detectLocation(); // ✅ Auto-detect city on launch
  }

  void startLiveUpdates() {
    timer = Timer.periodic(const Duration(seconds: 3), (_) {
      activeUsers.value = 80 + random.nextInt(50);

      int m = 40 + random.nextInt(20);
      int f = 40 + random.nextInt(20);
      int o = 100 - (m + f);
      male.value   = m;
      female.value = f;
      other.value  = o;

      int a1 = 20 + random.nextInt(40);
      int a2 = 20 + random.nextInt(40);
      int a3 = 100 - (a1 + a2);
      age18_24.value = a1.toDouble();
      age25_30.value = a2.toDouble();
      age31_40.value = a3.toDouble();
    });
  }

  @override
  void onClose() {
    timer?.cancel();
    pageController.dispose();
    super.onClose();
  }

  // ── Categories ────────────────────────────────────────────────
  var categories = [
    {"name": "Cafe",    "icon": "assets/image/cafe.png"},
    {"name": "Bars",    "icon": "assets/image/bars.png"},
    {"name": "Lounges", "icon": "assets/image/Lounges.png"},
    {"name": "Artists", "icon": "assets/image/artists.png"},
    {"name": "Events",  "icon": "assets/image/event.png"},
  ].obs;

  var selectedIndex = 0.obs;

  void selectCategory(int index) {
    selectedIndex.value = index;
  }
}