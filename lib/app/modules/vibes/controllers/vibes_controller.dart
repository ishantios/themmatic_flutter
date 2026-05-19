import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../../core/constant/app_constants.dart';
import '../../../../providers/auth_service.dart';
import '../../home/controllers/home_controller.dart';

class ApiStory {
  final int storyId;
  final String mediaUrl;
  final String mediaType; // 'image' | 'video'
  final String? caption;
  final String createdAt;
  final String expiresAt;

  const ApiStory({
    required this.storyId,
    required this.mediaUrl,
    required this.mediaType,
    this.caption,
    required this.createdAt,
    required this.expiresAt,
  });

  factory ApiStory.fromJson(Map<String, dynamic> json) => ApiStory(
    storyId: json['story_id'],
    mediaUrl: json['media_url'],
    mediaType: json['media_type'],
    caption: json['caption'],
    createdAt: json['created_at'],
    expiresAt: json['expires_at'],
  );

  bool get isExpired => DateTime.now().isAfter(DateTime.parse(expiresAt));
}

class ApiUserStories {
  final String userId;
  final String name;
  final String? profilePic;
  final List<ApiStory> stories;

  const ApiUserStories({
    required this.userId,
    required this.name,
    this.profilePic,
    required this.stories,
  });

  factory ApiUserStories.fromJson(Map<String, dynamic> json) {
    final allStories = (json['stories'] as List)
        .map((s) => ApiStory.fromJson(s))
        .where((s) => !s.isExpired) // client-side 24hr safety filter
        .toList();

    return ApiUserStories(
      userId: json['user_id'],
      name: json['name'] ?? 'Unknown',
      profilePic: json['profile_pic'],
      stories: allStories,
    );
  }
}

class VibesController extends GetxController with WidgetsBindingObserver {
  final RxList<ApiUserStories> usersWithStories = <ApiUserStories>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMsg = ''.obs;
  final Rx<ApiUserStories?> myStories = Rx<ApiUserStories?>(null);

  // Vibes tab ka index BottomNavView mein (0=Social,1=Chat,2=Home,3=Vibes,4=Map)
  static const int _vibesTabIndex = 3;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    fetchStories();
    fetchMyStories();

    // ── Tab switch listener — Vibes tab pe aate hi refresh ──────
    ever(
      Get.find<HomeController>().currentIndex,
          (int index) {
        if (index == _vibesTabIndex) refresh();
      },
    );
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  // ── App background se foreground aane par bhi refresh ────────
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final currentIndex = Get.find<HomeController>().currentIndex.value;
      if (currentIndex == _vibesTabIndex) refresh();
    }
  }

  String get _token => AuthService.to.token.value;

  // ── Logged-in user ki ID ─────────────────────────────────────
  String get currentUserId => AuthService.to.userId.value;

  Future<void> fetchStories() async {
    try {
      isLoading.value = true;
      errorMsg.value = '';

      final response = await http.get(
        Uri.parse('https://api.tapclub.in/api/stories?page=1&limit=20'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true) {
          final data = json['data'] as List;
          usersWithStories.value = data
              .map((u) => ApiUserStories.fromJson(u))
              .where((u) => u.stories.isNotEmpty)
              .toList();
        }
      } else {
        errorMsg.value = 'Failed to load stories';
      }
    } catch (e) {
      errorMsg.value = 'Something went wrong';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMyStories() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.tapclub.in/api/stories/me'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true) {
          myStories.value = ApiUserStories.fromJson(json['data']);
        }
      }
    } catch (_) {}
  }

  Future<void> deleteStory(int storyId) async {
    try {
      final response = await http.delete(
        Uri.parse('https://api.tapclub.in/api/stories/$storyId'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        await refresh();
        Get.snackbar('Deleted', 'Story removed successfully',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (_) {
      Get.snackbar('Error', 'Could not delete story',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> refresh() async {
    await fetchStories();
    await fetchMyStories();
  }
}