import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiResponse {
  final int statusCode;
  final bool success;
  final dynamic data;
  final String message;

  ApiResponse({
    required this.statusCode,
    required this.success,
    required this.data,
    required this.message,
  });
}

class AuthProvider {
  static const String _baseUrl = 'https://api.tapclub.in';

  // ── Auth ───────────────────────────────────────────────────────────
  Future<ApiResponse> sendOtp(String phone) async {
    final uri = Uri.parse('$_baseUrl/api/v1/auth/authentication');
    final httpResponse = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone}),
    ).timeout(const Duration(seconds: 30));
    return _handleResponse(httpResponse);
  }

  Future<ApiResponse> verifyOtp({
    required String phone,
    required String otp,
    required String deviceId,
    required String deviceType,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/v1/auth/login/phone-otp/verify');
    final httpResponse = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phone':       phone,
        'otp':         otp,
        'device_id':   deviceId,
        'device_type': deviceType,
      }),
    ).timeout(const Duration(seconds: 30));
    return _handleResponse(httpResponse);
  }

  Future<ApiResponse> resendOtp(String phone) async {
    final uri = Uri.parse('$_baseUrl/api/v1/auth/phone/resend-otp');
    final httpResponse = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone}),
    ).timeout(const Duration(seconds: 30));
    return _handleResponse(httpResponse);
  }

  // ── Profile ────────────────────────────────────────────────────────

  /// GET /api/v1/profile
  Future<ApiResponse> getProfile(String token) async {
    final uri = Uri.parse('$_baseUrl/api/v1/profile');
    final httpResponse = await http.get(
      uri,
      headers: {
        'Content-Type':  'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 30));
    return _handleResponse(httpResponse);
  }

  /// PUT /api/v1/profile
  Future<ApiResponse> updateProfile(
      String token,
      Map<String, dynamic> data,
      ) async {
    final uri = Uri.parse('$_baseUrl/api/v1/profile');
    final httpResponse = await http.put(
      uri,
      headers: {
        'Content-Type':  'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 30));

    print('📡 URL: $uri');
    print('🔑 Token: $token');
    print('📦 Body: $data');
    print('📨 Response: ${httpResponse.statusCode} ${httpResponse.body}');

    return _handleResponse(httpResponse);
  }

  /// Alias kept for backward-compat
  Future<ApiResponse> submitOnboarding(
      String token,
      Map<String, dynamic> data,
      ) => updateProfile(token, data);

  /// POST /api/v1/profile/photo
  Future<ApiResponse> uploadProfilePhoto(String token, File photo) async {
    final uri     = Uri.parse('$_baseUrl/api/v1/profile/photo');
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';

    final fileName = photo.path.split('/').last;

    // ✅ Compress image before upload to avoid 413
    final compressedBytes = await _compressImage(photo);

    if (compressedBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'photo',
        compressedBytes,
        filename: '${fileName.split('.').first}.jpg',
        contentType: MediaType('image', 'jpeg'),
      ));
    } else {
      // fallback to original file if compression fails
      request.files.add(await http.MultipartFile.fromPath(
        'photo',
        photo.path,
        filename: fileName,
        contentType: MediaType('image', 'jpeg'),
      ));
    }

    final streamedResponse = await request.send()
        .timeout(const Duration(seconds: 60));
    final httpResponse = await http.Response.fromStream(streamedResponse);

    print('📡 Upload URL: $uri');
    print('📨 Upload Response: ${httpResponse.statusCode} ${httpResponse.body}');

    return _handleResponse(httpResponse);
  }

  // ✅ Compress image using flutter_image_compress
  Future<Uint8List?> _compressImage(File file) async {
    try {
      final result = await FlutterImageCompress.compressWithFile(
        file.absolute.path,
        minWidth:  800,
        minHeight: 800,
        quality:   85,
        format:    CompressFormat.jpeg,
      );
      return result;
    } catch (e) {
      debugPrint('Image compression error: $e');
      return null;
    }
  }
  Future<ApiResponse> submitPhotoVerification(String token) async {
    final uri = Uri.parse('$_baseUrl/api/v1/profile/photo-verification');
    final httpResponse = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'photo_verified': true}), // ✅ correct body
    ).timeout(const Duration(seconds: 30));

    print('📡 photo-verification URL: $uri');
    print('🔑 Token: $token');
    print('📨 Status: ${httpResponse.statusCode}');
    print('📨 Body: ${httpResponse.body}');

    return _handleResponse(httpResponse);
  }

  /// POST /api/v1/auth/logout
  Future<ApiResponse> logout(String token) async {
    final uri = Uri.parse('$_baseUrl/api/v1/auth/logout');
    final httpResponse = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 30));
    return _handleResponse(httpResponse);
  }


  // ── Internal ───────────────────────────────────────────────────────
  ApiResponse _handleResponse(http.Response response) {
    final int statusCode = response.statusCode;
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = {};
    }

    final bool success =
        body['success'] ?? (statusCode >= 200 && statusCode < 300);
    final dynamic data    = body['data'];
    final String message  = body['message'] ?? _defaultMessage(statusCode);

    return ApiResponse(
      statusCode: statusCode,
      success:    success,
      data:       data,
      message:    message,
    );
  }

  String _defaultMessage(int statusCode) {
    switch (statusCode) {
      case 200: return 'Success';
      case 201: return 'Created Successfully';
      case 400: return 'Invalid request.';
      case 401: return 'Unauthorized. Please login again.';
      case 404: return 'Endpoint not found. Please check API path.';
      case 500: return 'Server error.';
      default:  return 'Unexpected error ($statusCode).';
    }
  }
}