import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapController extends GetxController {
  var markers = <Marker>{}.obs;
  GoogleMapController? mapController;
  var currentPosition = LatLng(22.7196, 75.8577).obs;
  var selectedFilter = 'All'.obs;

  final filters = ['All', 'By User', 'By Friend', 'By Venue'];

  // ── Users ────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> mapUsers = [
    {'id': 'user_1', 'image': 'assets/image/profile_login.jpg', 'lat': 22.7250, 'lng': 75.8600},
    {'id': 'user_2', 'image': 'assets/image/angle.jpg',         'lat': 22.7180, 'lng': 75.8650},
    {'id': 'user_3', 'image': 'assets/image/sabila.png',        'lat': 22.7150, 'lng': 75.8500},
  ];

  // ── Friends ──────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> mapFriends = [
    {'id': 'friend_1', 'image': 'assets/image/Arjun_Singh.png',  'lat': 22.7220, 'lng': 75.8480},
    {'id': 'friend_2', 'image': 'assets/image/Neha_Gupta.png',   'lat': 22.7260, 'lng': 75.8530},
    {'id': 'friend_3', 'image': 'assets/image/Priya_Verma.png',  'lat': 22.7190, 'lng': 75.8700},
  ];

  // ── Venues ───────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> mapVenues = [
    {'id': 'venue_1', 'image': 'assets/image/event1.jpg',  'lat': 22.7100, 'lng': 75.8600},
    {'id': 'venue_2', 'image': 'assets/image/event2.jpg',  'lat': 22.7300, 'lng': 75.8400},
    {'id': 'venue_3', 'image': 'assets/image/event3.jpg',  'lat': 22.7050, 'lng': 75.8750},
    {'id': 'venue_4', 'image': 'assets/image/venue_2.jpg', 'lat': 22.7350, 'lng': 75.8650},
    {'id': 'venue_5', 'image': 'assets/image/venue_3.jpg', 'lat': 22.7080, 'lng': 75.8450},
    {'id': 'venue_6', 'image': 'assets/image/venue_4.jpg', 'lat': 22.7400, 'lng': 75.8550},
  ];

  @override
  void onInit() {
    super.onInit();
    getCurrentLocation();

    // ── Reactively reload markers whenever filter changes ─────────────────
    ever(selectedFilter, (_) => _applyFilter());
  }

  Future<void> getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.bestForNavigation,
    );
    currentPosition.value = LatLng(position.latitude, position.longitude);
    mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: currentPosition.value,
          zoom: 16, // 👈 closer zoom for accuracy
        ),
      ),
    );
    await _applyFilter();
  }

  // ── Apply filter — clears markers and loads correct set ──────────────────
  Future<void> _applyFilter() async {
    markers.clear();

    await _addCurrentLocationMarker();

    switch (selectedFilter.value) {
      case 'By User':
        await _loadMarkersFromList(mapUsers);
        break;

      case 'By Friend':
        await _loadMarkersFromList(mapFriends);
        break;

      case 'By Venue':
        await _loadMarkersFromList(mapVenues);
        break;

      case 'All':
      default:
        await _loadMarkersFromList(mapUsers);
        await _loadMarkersFromList(mapFriends);
        await _loadMarkersFromList(mapVenues);
        break;
    }
  }

  // ── Generic loader — works for any list ──────────────────────────────────
  Future<void> _loadMarkersFromList(
      List<Map<String, dynamic>> list) async {
    for (final item in list) {
      final BitmapDescriptor icon =
      await _createCircularMarker(item['image']);
      final marker = Marker(
        markerId: MarkerId(item['id']),
        position: LatLng(item['lat'], item['lng']),
        icon: icon,
        anchor: const Offset(0.5, 0.5),
      );
      markers.add(marker);
    }
  }

  // ── Creates a circular avatar bitmap for map marker ───────────────────────
  Future<BitmapDescriptor> _createCircularMarker(String assetPath) async {
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();
    final ui.Codec codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 120,
      targetHeight: 120,
    );
    final ui.FrameInfo fi = await codec.getNextFrame();
    final ui.Image image = fi.image;

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    const double size = 120;
    const double borderWidth = 4;
    const double radius = size / 2;

    // White border circle
    final Paint borderPaint = Paint()..color = ui.Color(0xFFFFFFFF);
    canvas.drawCircle(Offset(radius, radius), radius, borderPaint);

    // Clip to circle
    final Path clipPath = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(radius, radius),
        radius: radius - borderWidth,
      ));
    canvas.clipPath(clipPath);

    // Draw image
    paintImage(
      canvas: canvas,
      rect: Rect.fromLTWH(
        borderWidth,
        borderWidth,
        size - borderWidth * 2,
        size - borderWidth * 2,
      ),
      image: image,
      fit: BoxFit.cover,
    );

    final ui.Image markerImage = await recorder
        .endRecording()
        .toImage(size.toInt(), size.toInt());
    final ByteData? byteData =
    await markerImage.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  void addMarker(LatLng position, String id, String title) {
    final newMarker = Marker(
      markerId: MarkerId(id),
      position: position,
      infoWindow: InfoWindow(title: title),
    );
    markers.add(newMarker);
  }

  Future<BitmapDescriptor> _resizeMarker(String path, int width) async {
    final ByteData data = await rootBundle.load(path);
    final Uint8List bytes = data.buffer.asUint8List();

    final ui.Codec codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: width, // 👈 control size here
    );

    final ui.FrameInfo fi = await codec.getNextFrame();
    final Uint8List resizedBytes = (await fi.image.toByteData(
      format: ui.ImageByteFormat.png,
    ))!
        .buffer
        .asUint8List();

    return BitmapDescriptor.fromBytes(resizedBytes);
  }
  Future<void> _addCurrentLocationMarker() async {
    final BitmapDescriptor icon =
    await _resizeMarker("assets/image/current_location.png", 60);

    final marker = Marker(
      markerId: const MarkerId("current_location"),
      position: LatLng(
        currentPosition.value.latitude,
        currentPosition.value.longitude,
      ), // 👈 ensure fresh value
      icon: icon,
      anchor: const Offset(0.5, 1.0), // 👈 FIXED
    );

    markers.add(marker);
  }
}