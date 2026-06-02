import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Model/social_category_model.dart';

class SocialApiResponse {
  final bool success;
  final dynamic data;
  final String message;
  final int statusCode;

  SocialApiResponse({
    required this.success,
    required this.data,
    required this.message,
    required this.statusCode,
  });
}

class SocialProvider {
  static const String _baseUrl = 'https://api.tapclub.in';

  Future<SocialApiResponse> _handleResponse(http.Response response) async {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = {};
    }
    final bool success = body['success'] ??
        (response.statusCode >= 200 && response.statusCode < 300);
    return SocialApiResponse(
      success: success,
      data: body['data'],
      message: body['message'] ?? '',
      statusCode: response.statusCode,
    );
  }

  Map<String, String> _authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  /// GET /api/social-categories
  Future<List<SocialCategory>> getSocialCategories(String token) async {
    final uri = Uri.parse('$_baseUrl/api/social-categories');
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List<dynamic> list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((e) => SocialCategory.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load categories (${response.statusCode})');
  }

  /// GET /api/v1/socials
  Future<SocialApiResponse> getAllSocials(String token) async {
    final uri = Uri.parse('$_baseUrl/api/v1/socials');
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }

  /// GET /api/v1/socials/:id
  Future<SocialApiResponse> getSocialById(String token, String socialId) async {
    final uri = Uri.parse('$_baseUrl/api/v1/socials/$socialId');
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }

  /// GET /api/v1/socials/nearby/search?lat=&lng=&radius=
  Future<SocialApiResponse> getNearbySocials({
    required String token,
    required double lat,
    required double lng,
    double radius = 5,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/v1/socials/nearby/search?lat=$lat&lng=$lng&radius=$radius',
    );
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }

  /// GET /api/v1/socials/:socialId/photos
  Future<SocialApiResponse> getSocialPhotos(
      String token, String socialId) async {
    final uri = Uri.parse('$_baseUrl/api/v1/socials/$socialId/photos');
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }

  /// POST /api/v1/socials/:socialId/checkin
  Future<SocialApiResponse> checkIn(String token, String socialId) async {
    final uri = Uri.parse('$_baseUrl/api/v1/socials/$socialId/checkin');
    final response = await http
        .post(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }

  /// POST /api/v1/socials/:socialId/checkout
  Future<SocialApiResponse> checkOut(String token, String socialId) async {
    final uri = Uri.parse('$_baseUrl/api/v1/socials/$socialId/checkout');
    final response = await http
        .post(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }

  /// GET /api/v1/socials/checkin/active
  Future<SocialApiResponse> getActiveCheckIn(String token) async {
    final uri = Uri.parse('$_baseUrl/api/v1/socials/checkin/active');
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }

  /// GET /api/v1/socials/:socialId/active-users
  /// Supports optional filters: language, gender, minAge, maxAge, search, habit, vibe
  Future<SocialApiResponse> getActiveUsers(
      String token,
      String socialId, {
        String? language,
        String? gender,
        int? minAge,
        int? maxAge,
        String? search,
        String? habit,
        String? vibe,
      }) async {
    final queryParams = <String, String>{
      if (language != null && language.isNotEmpty) 'language': language,
      if (gender != null && gender.isNotEmpty && gender != 'All')
        'gender': gender.toLowerCase(),
      if (minAge != null) 'minAge': minAge.toString(),
      if (maxAge != null) 'maxAge': maxAge.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (habit != null && habit.isNotEmpty && habit != 'None')
        'habit': habit.toLowerCase(),
      if (vibe != null && vibe.isNotEmpty) 'vibe': vibe.toLowerCase(),
    };

    final uri =
    Uri.parse('$_baseUrl/api/v1/socials/$socialId/active-users').replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }

  /// GET /api/v1/socials/:socialId/checked-in-users?page=1&limit=10
  Future<SocialApiResponse> getCheckedInUsers(
      String token,
      String socialId, {
        int page = 1,
        int limit = 10,
      }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/v1/socials/$socialId/checked-in-users?page=$page&limit=$limit',
    );
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }

  /// GET /api/v1/socials/:socialId/meta
  Future<SocialApiResponse> getSocialMeta(String token, String socialId) async {
    final uri = Uri.parse('$_baseUrl/api/v1/socials/$socialId/meta');
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));

    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = {};
    }

    // ✅ Yeh API root level pe data deta hai, 'data' wrapper nahi hai
    return SocialApiResponse(
      success: response.statusCode >= 200 && response.statusCode < 300,
      data: body,        // ← body['data'] nahi, poora body
      message: '',
      statusCode: response.statusCode,
    );
  }

  /// GET /api/v1/socials?search=&category_id=
  Future<SocialApiResponse> searchSocials({
    required String token,
    String query = '',
    String categoryId = '',
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/v1/socials?search=$query&category_id=$categoryId',
    );
    final response = await http
        .get(uri, headers: _authHeaders(token))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(response);
  }
}