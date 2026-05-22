import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../../../../providers/auth_service.dart';
import '../../../../Model/saocial_model.dart';
import '../../../routes/app_pages.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MODELS
// ─────────────────────────────────────────────────────────────────────────────

class RadarPhoto {
  final String url;
  final bool isCover;

  const RadarPhoto({required this.url, required this.isCover});

  factory RadarPhoto.fromJson(Map<String, dynamic> json) {
    return RadarPhoto(
      url: (json['url'] as String?) ?? '',
      isCover: (json['is_cover'] as int?) == 1,
    );
  }
}

class RadarSocialModel {
  final String id;
  final String name;
  final String description;
  final List<String> vibes;
  final String? openTime;
  final String? closeTime;
  final List<String> amenities;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final int activePeopleCount;
  final List<RadarPhoto> photos;

  const RadarSocialModel({
    required this.id,
    required this.name,
    required this.description,
    required this.vibes,
    this.openTime,
    this.closeTime,
    required this.amenities,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    required this.activePeopleCount,
    required this.photos,
  });

  static List<String> _parseStringList(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    try {
      final s = raw.toString().trim();
      if (s.startsWith('[') && s.endsWith(']')) {
        return s
            .substring(1, s.length - 1)
            .split(',')
            .map((e) => e.trim().replaceAll('"', ''))
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  factory RadarSocialModel.fromJson(Map<String, dynamic> json) {
    final photoList = (json['photos'] as List<dynamic>? ?? [])
        .map((e) => RadarPhoto.fromJson(e as Map<String, dynamic>))
        .toList();

    return RadarSocialModel(
      id: (json['social_id'] as String?) ?? '',
      name: (json['social_name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      vibes: _parseStringList(json['vibe']),
      openTime: json['open_time'] as String?,
      closeTime: json['close_time'] as String?,
      amenities: _parseStringList(json['amenities']),
      latitude: double.tryParse(json['latitude']?.toString() ?? '') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '') ?? 0.0,
      distanceKm: (json['distance_from_user'] as num?)?.toDouble() ?? 0.0,
      activePeopleCount: (json['active_people_count'] as int?) ?? 0,
      photos: photoList,
    );
  }

  String get coverUrl {
    final cover = photos.where((p) => p.isCover).firstOrNull;
    if (cover != null && cover.url.isNotEmpty) return cover.url;
    if (photos.isNotEmpty) return photos.first.url;
    return '';
  }

  String get formattedDistance {
    if (distanceKm < 1) return '${(distanceKm * 1000).round()} m';
    return '${distanceKm.toStringAsFixed(2)} km';
  }

  String get timings {
    String fmt(String? t) {
      if (t == null || t.isEmpty) return '—';
      try {
        final parts = t.split(':');
        int h = int.parse(parts[0]);
        final m = parts[1];
        final period = h >= 12 ? 'PM' : 'AM';
        if (h == 0) h = 12;
        if (h > 12) h -= 12;
        return '$h:$m $period';
      } catch (_) {
        return t;
      }
    }

    if (openTime == null && closeTime == null) return 'Hours not set';
    return '${fmt(openTime)} – ${fmt(closeTime)}';
  }
}

class RadarFriendModel {
  final String id;
  final String name;
  final String username;
  final String photoUrl;
  final double latitude;
  final double longitude;
  final double distanceKm;

  const RadarFriendModel({
    required this.id,
    required this.name,
    required this.username,
    required this.photoUrl,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
  });

  factory RadarFriendModel.fromJson(Map<String, dynamic> json) {
    return RadarFriendModel(
      id: (json['user_id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      username: (json['username'] as String?) ?? '',
      photoUrl: (json['photo_url'] as String?) ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? '') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '') ?? 0.0,
      distanceKm: (json['distance_from_user'] as num?)?.toDouble() ?? 0.0,
    );
  }

  String get formattedDistance {
    if (distanceKm < 1) return '${(distanceKm * 1000).round()} m';
    return '${distanceKm.toStringAsFixed(2)} km';
  }

  String get displayName => name.isNotEmpty ? name : username;
}

// ─────────────────────────────────────────────────────────────────────────────
// PROVIDER
// ─────────────────────────────────────────────────────────────────────────────

class _MapRadarProvider {
  static const _base = 'https://api.tapclub.in';

  Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<List<RadarSocialModel>> getNearbySocials({
    required String token,
    required double lat,
    required double lng,
    double radius = 10,
    int page = 1,
    int limit = 20,
  }) async {
    final uri = Uri.parse('$_base/api/explore/radar').replace(
      queryParameters: {
        'lat': lat.toString(),
        'lng': lng.toString(),
        'radius': radius.toString(),
        'type': 'social',
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );

    final res = await http
        .get(uri, headers: _headers(token))
        .timeout(const Duration(seconds: 15));

    if (res.statusCode != 200) return [];

    final raw =
        (jsonDecode(res.body) as Map<String, dynamic>)['data'] as List<dynamic>? ?? [];

    return raw.map((e) => RadarSocialModel.fromJson(e)).toList();
  }

  Future<List<RadarFriendModel>> getNearbyFriends({
    required String token,
    required double lat,
    required double lng,
    double radius = 10,
    int page = 1,
    int limit = 20,
  }) async {
    final uri = Uri.parse('$_base/api/explore/radar').replace(
      queryParameters: {
        'lat': lat.toString(),
        'lng': lng.toString(),
        'radius': radius.toString(),
        'type': 'friends',
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );

    final res = await http
        .get(uri, headers: _headers(token))
        .timeout(const Duration(seconds: 15));

    if (res.statusCode != 200) return [];

    final raw =
        (jsonDecode(res.body) as Map<String, dynamic>)['data'] as List<dynamic>? ?? [];

    return raw.map((e) => RadarFriendModel.fromJson(e)).toList();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CONTROLLER
// ─────────────────────────────────────────────────────────────────────────────

class MapController extends GetxController {
  // ── OBSERVABLES ───────────────────────────────────────────────────────────

  var markers           = <Marker>{}.obs;
  var currentPosition   = const LatLng(0, 0).obs;
  var selectedFilter    = 'All'.obs;
  var mapStyle          = ''.obs;
  var isLoading         = true.obs;
  var isVenueLoading    = false.obs;
  var isFriendLoading   = false.obs;
  var isFollowingUser   = true.obs;

  final nearbySocials = RxList<RadarSocialModel>([]);
  final nearbyFriends = RxList<RadarFriendModel>([]);

  // ── TAP STATE ─────────────────────────────────────────────────────────────
  final Rxn<RadarSocialModel> selectedSocial = Rxn<RadarSocialModel>();

  // ── INTERNAL ──────────────────────────────────────────────────────────────

  final _provider = _MapRadarProvider();

  final Map<String, Marker> _venueMarkers  = {};
  final Map<String, Marker> _friendMarkers = {};

  Marker? _currentLocationMarker;

  final filters = ['All', 'By Friend', 'By Venue'];

  GoogleMapController? mapController;

  StreamSubscription<Position>? _positionStream;

  bool isCameraMovingByGesture = false;

  // Tap tracking per marker id
  final Map<String, int> _tapCount = {};
  Timer? _tapTimer;

  // ── Cache staleness: refresh data only after 2 minutes ───────────────────
  DateTime? _venueLastFetch;
  DateTime? _friendLastFetch;
  static const _cacheDuration = Duration(minutes: 2);

  bool get _venuesCacheStale =>
      _venueLastFetch == null ||
          DateTime.now().difference(_venueLastFetch!) > _cacheDuration;

  bool get _friendsCacheStale =>
      _friendLastFetch == null ||
          DateTime.now().difference(_friendLastFetch!) > _cacheDuration;

  // ── LIFECYCLE ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _initAll();

    // Filter change: ONLY updates markers from cached data — zero network call.
    ever(selectedFilter, (_) => _applyFilterInstant());
  }

  @override
  void onClose() {
    _positionStream?.cancel();
    _tapTimer?.cancel();
    super.onClose();
  }

  Future<void> _initAll() async {
    isLoading.value = true;

    await Future.wait([_loadMapStyle(), _initLocation()]);

    // Fetch both in parallel on first load
    await Future.wait([
      _fetchAndBuildVenueMarkers(),
      _fetchAndBuildFriendMarkers(),
    ]);

    _applyFilterInstant();
    isLoading.value = false;
  }

  // ── MAP STYLE ─────────────────────────────────────────────────────────────

  Future<void> _loadMapStyle() async {
    try {
      final style = await rootBundle.loadString('assets/map_style.json');
      mapStyle.value = style;
      // Apply immediately if map controller is already attached
      mapController?.setMapStyle(style);
    } catch (_) {}
  }

  // Called from the view once GoogleMapController is available
  void onMapControllerReady(GoogleMapController ctrl) {
    mapController = ctrl;
    // Apply style once here — never pass style as a reactive prop
    if (mapStyle.value.isNotEmpty) {
      ctrl.setMapStyle(mapStyle.value);
    }
  }

  // ── LOCATION ──────────────────────────────────────────────────────────────

  Future<void> _initLocation() async {
    await getCurrentLocation();
    await _buildCurrentLocationMarker();
  }

  Future<void> getCurrentLocation() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );

      currentPosition.value = LatLng(pos.latitude, pos.longitude);

      if (_currentLocationMarker != null) {
        _currentLocationMarker = _currentLocationMarker!.copyWith(
          positionParam: currentPosition.value,
        );
      }

      _applyFilterInstant();

      mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: currentPosition.value, zoom: 16, tilt: 45),
        ),
      );

      _startLiveLocation();
    } catch (e) {
      debugPrint('[MapController] GPS error: $e');
    }
  }

  void startFollowingUser() {
    isFollowingUser.value = true;
    final pos = currentPosition.value;
    mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: pos, zoom: 16, tilt: 45),
      ),
    );
  }

  void stopFollowingUser() {
    isFollowingUser.value = false;
  }

  void _startLiveLocation() {
    _positionStream?.cancel();

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 3,
      ),
    ).listen((Position pos) async {
      final newLatLng = LatLng(pos.latitude, pos.longitude);
      currentPosition.value = newLatLng;

      if (_currentLocationMarker != null) {
        _currentLocationMarker = _currentLocationMarker!.copyWith(
          positionParam: newLatLng,
        );
      }

      _applyFilterInstant();

      if (isFollowingUser.value && !isCameraMovingByGesture) {
        try {
          mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: newLatLng,
                zoom: 16,
                tilt: 45,
                bearing: pos.heading,
              ),
            ),
          );
        } catch (e) {
          debugPrint('[MapController] map disposed, stopping location stream');
          _positionStream?.cancel();
          _positionStream = null;
        }
      }
    });
  }

  Future<void> _buildCurrentLocationMarker() async {
    try {
      final icon = await _resizeMarker('assets/image/pin.png', 100);
      _currentLocationMarker = Marker(
        markerId: const MarkerId('current_location'),
        position: currentPosition.value,
        icon: icon,
        anchor: const Offset(0.5, 1.0),
        zIndex: 999,
      );
    } catch (e) {
      debugPrint('[MapController] current location marker error: $e');
    }
  }

  // ── VENUE MARKER TAP ──────────────────────────────────────────────────────

  void onVenueMarkerTap(RadarSocialModel social) {
    isFollowingUser.value = false;
    _tapTimer?.cancel();

    final prev = _tapCount[social.id] ?? 0;
    _tapCount[social.id] = prev + 1;

    if (_tapCount[social.id]! >= 2) {
      _tapCount[social.id] = 0;
      selectedSocial.value = null;
      final socialModel = SocialModel(
        id: social.id,
        name: social.name,
        description: social.description,
        vibe: social.vibes,
        openTime: social.openTime,
        closeTime: social.closeTime,
        amenities: social.amenities,
        latitude: social.latitude,
        longitude: social.longitude,
        categoryId: '',
        hubId: '',
        isTop: 0,
        distanceKm: social.distanceKm,
      );
      Get.toNamed(Routes.social, arguments: socialModel);
    } else {
      selectedSocial.value = social;
      try {
        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(social.latitude, social.longitude),
              zoom: 16,
            ),
          ),
        );
      } catch (_) {}

      _tapTimer = Timer(const Duration(milliseconds: 600), () {
        _tapCount[social.id] = 0;
      });
    }
  }

  void dismissSelectedSocial() {
    selectedSocial.value = null;
    _tapCount.clear();
    _tapTimer?.cancel();
  }

  // ── FETCH VENUES ──────────────────────────────────────────────────────────

  Future<void> _fetchAndBuildVenueMarkers({double radius = 10}) async {
    try {
      isVenueLoading.value = true;
      _venueMarkers.clear();

      final token = Get.find<AuthService>().token.value;
      final pos   = currentPosition.value;

      final items = await _provider.getNearbySocials(
        token: token,
        lat: pos.latitude,
        lng: pos.longitude,
        radius: radius,
      );

      nearbySocials.value = items;
      _venueLastFetch = DateTime.now();

      // Build all markers in parallel
      final entries = await Future.wait(
        items.map((social) async {
          final icon = social.coverUrl.isNotEmpty
              ? await _createCircularMarkerFromUrl(
            social.coverUrl,
            label: social.name,
          )
              : await _createPlaceholderVenueMarker(label: social.name);

          return MapEntry(
            social.id,
            Marker(
              markerId: MarkerId(social.id),
              position: LatLng(social.latitude, social.longitude),
              icon: icon,
              anchor: const Offset(0.5, 0.5),
              onTap: () => onVenueMarkerTap(social),
            ),
          );
        }),
      );

      _venueMarkers.addEntries(entries);
    } catch (e) {
      debugPrint('[MapController] venue fetch error: $e');
    } finally {
      isVenueLoading.value = false;
    }
  }

  // ── FETCH FRIENDS ─────────────────────────────────────────────────────────

  Future<void> _fetchAndBuildFriendMarkers({double radius = 10}) async {
    try {
      isFriendLoading.value = true;
      _friendMarkers.clear();

      final token = Get.find<AuthService>().token.value;
      final pos   = currentPosition.value;

      final items = await _provider.getNearbyFriends(
        token: token,
        lat: pos.latitude,
        lng: pos.longitude,
        radius: radius,
      );

      nearbyFriends.value = items;
      _friendLastFetch = DateTime.now();

      final entries = await Future.wait(
        items.map((friend) async {
          final icon = friend.photoUrl.isNotEmpty
              ? await _createCircularMarkerFromUrl(friend.photoUrl)
              : await _createPlaceholderFriendMarker(label: friend.displayName);

          return MapEntry(
            friend.id,
            Marker(
              markerId: MarkerId(friend.id),
              position: LatLng(friend.latitude, friend.longitude),
              icon: icon,
              anchor: const Offset(0.5, 0.5),
              infoWindow: InfoWindow(
                title: friend.displayName,
                snippet: friend.formattedDistance,
              ),
            ),
          );
        }),
      );

      _friendMarkers.addEntries(entries);
    } catch (e) {
      debugPrint('[MapController] friend fetch error: $e');
    } finally {
      isFriendLoading.value = false;
    }
  }

  // ── REFRESH (manual / pull-to-refresh) ───────────────────────────────────

  Future<void> refreshVenues() async {
    await _fetchAndBuildVenueMarkers();
    _applyFilterInstant();
  }

  Future<void> refreshFriends() async {
    await _fetchAndBuildFriendMarkers();
    _applyFilterInstant();
  }

  Future<void> refreshAll() async {
    await Future.wait([
      _fetchAndBuildVenueMarkers(),
      _fetchAndBuildFriendMarkers(),
    ]);
    _applyFilterInstant();
  }

  // refreshIfStale — only hits API if cache is older than 2 minutes.
  Future<void> refreshIfStale() async {
    final List<Future> tasks = [];

    switch (selectedFilter.value) {
      case 'By Venue':
        if (_venuesCacheStale) tasks.add(_fetchAndBuildVenueMarkers());
        break;
      case 'By Friend':
        if (_friendsCacheStale) tasks.add(_fetchAndBuildFriendMarkers());
        break;
      default:
        if (_venuesCacheStale)  tasks.add(_fetchAndBuildVenueMarkers());
        if (_friendsCacheStale) tasks.add(_fetchAndBuildFriendMarkers());
    }

    if (tasks.isNotEmpty) {
      await Future.wait(tasks);
      _applyFilterInstant();
    }
  }

  // ── FILTER — instant from cache, zero network ─────────────────────────────

  /// Reads from already-built in-memory marker maps.
  /// No API call, purely synchronous set swap → instant UI update.
  void _applyFilterInstant() {
    final Set<Marker> next = {};

    if (_currentLocationMarker != null) next.add(_currentLocationMarker!);

    switch (selectedFilter.value) {
      case 'By Friend':
        next.addAll(_friendMarkers.values);
        break;
      case 'By Venue':
        next.addAll(_venueMarkers.values);
        break;
      default:
        next.addAll(_friendMarkers.values);
        next.addAll(_venueMarkers.values);
    }

    markers.value = next;
  }

  List<dynamic> activeList() {
    switch (selectedFilter.value) {
      case 'By Friend':
        return nearbyFriends.toList();
      case 'By Venue':
        return nearbySocials.toList();
      default:
        return [...nearbyFriends, ...nearbySocials];
    }
  }

  String panelLabel() {
    switch (selectedFilter.value) {
      case 'By Friend':
        return 'Nearby Friends';
      case 'By Venue':
        return 'Nearby Venues';
      default:
        return 'Friends & Venues';
    }
  }

  // ── MARKER HELPERS ────────────────────────────────────────────────────────

  Future<BitmapDescriptor> _createPlaceholderVenueMarker({String label = ''}) {
    return _drawPlaceholderMarker(
      label: label,
      bgColor: const ui.Color(0xFFDDDDDD),
      iconCode: Icons.storefront.codePoint,
      iconFamily: Icons.storefront.fontFamily,
      iconColor: const Color(0xFF757575),
    );
  }

  Future<BitmapDescriptor> _createPlaceholderFriendMarker({String label = ''}) {
    return _drawPlaceholderMarker(
      label: label,
      bgColor: const ui.Color(0xFF6C63FF),
      iconCode: Icons.person.codePoint,
      iconFamily: Icons.person.fontFamily,
      iconColor: Colors.white,
    );
  }

  Future<BitmapDescriptor> _drawPlaceholderMarker({
    required String label,
    required ui.Color bgColor,
    required int iconCode,
    required String? iconFamily,
    required Color iconColor,
  }) async {
    const double size = 120;
    const double r    = 60;

    final rec = ui.PictureRecorder();
    final can = Canvas(rec);

    can.drawCircle(const Offset(r, r), r, Paint()..color = bgColor);

    final ip = TextPainter(textDirection: ui.TextDirection.ltr)
      ..text = TextSpan(
        text: String.fromCharCode(iconCode),
        style: TextStyle(
          fontSize: 56,
          fontFamily: iconFamily,
          color: iconColor,
        ),
      )
      ..layout();

    ip.paint(can, Offset(r - ip.width / 2, r - ip.height / 2));

    final img = await rec.endRecording().toImage(size.toInt(), size.toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  }

  Future<BitmapDescriptor> _createCircularMarkerFromUrl(
      String url, {
        String label = '',
      }) async {
    try {
      final res =
      await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        return _bytesToCircularMarker(res.bodyBytes, label: label);
      }
    } catch (_) {}

    return label.isNotEmpty
        ? _createPlaceholderVenueMarker(label: label)
        : _createPlaceholderFriendMarker();
  }

  Future<BitmapDescriptor> _bytesToCircularMarker(
      Uint8List bytes, {
        String label = '',
      }) async {
    const double size     = 120;
    const double bw       = 4;
    const double r        = 60;
    const double gap      = 6;
    const double padH     = 10;
    const double padV     = 4;
    const double fontSize = 22;

    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 120,
      targetHeight: 120,
    );
    final image = (await codec.getNextFrame()).image;

    TextPainter? lp;
    if (label.isNotEmpty) {
      lp = TextPainter(textDirection: ui.TextDirection.ltr)
        ..text = TextSpan(
          text: label.length > 12 ? '${label.substring(0, 11)}…' : label,
          style: const TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A2E),
          ),
        )
        ..layout(maxWidth: 200);
    }

    final double pillW   = lp != null ? lp.width  + padH * 2 : 0;
    final double pillH   = lp != null ? lp.height + padV * 2 : 0;
    final double canvasW = pillW > size ? pillW : size;
    final double totalH  = size + (lp != null ? gap + pillH : 0);
    final double cox     = (canvasW - size) / 2;

    final rec = ui.PictureRecorder();
    final can = Canvas(rec);

    can.drawCircle(
      Offset(cox + r, r),
      r,
      Paint()..color = const ui.Color(0xFFFFFFFF),
    );

    can.save();
    can.clipPath(
      Path()..addOval(
        Rect.fromCircle(center: Offset(cox + r, r), radius: r - bw),
      ),
    );
    paintImage(
      canvas: can,
      rect:  Rect.fromLTWH(cox + bw, bw, size - bw * 2, size - bw * 2),
      image: image,
      fit:   BoxFit.cover,
    );
    can.restore();

    if (lp != null) {
      final double pillX = (canvasW - pillW) / 2;
      final double pillY = size + gap;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(pillX, pillY, pillW, pillH),
        const Radius.circular(20),
      );
      can.drawRRect(
        rrect.shift(const Offset(0, 1)),
        Paint()
          ..color      = const ui.Color(0x22000000)
          ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3),
      );
      can.drawRRect(rrect, Paint()..color = const ui.Color(0xFFFFFFFF));
      lp.paint(can, Offset(pillX + padH, pillY + padV));
    }

    final img = await rec.endRecording().toImage(canvasW.toInt(), totalH.toInt());
    final b2  = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(b2!.buffer.asUint8List());
  }

  Future<BitmapDescriptor> _resizeMarker(String path, int width) async {
    final data  = await rootBundle.load(path);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: width,
    );
    final fi  = await codec.getNextFrame();
    final out = (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
    return BitmapDescriptor.fromBytes(out);
  }
}