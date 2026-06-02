import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SocialCategory {
  final String id;
  final String name;
  final String icon;
  final bool isActive;

  const SocialCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.isActive,
  });

  factory SocialCategory.fromJson(Map<String, dynamic> json) {
    return SocialCategory(
      id:       json['id']?.toString() ?? '',
      name:     json['name']?.toString() ?? '',
      icon:     json['icon']?.toString() ?? '',
      isActive: (json['is_active'] == 1 || json['is_active'] == true),
    );
  }

  /// Full URL to the SVG icon — update the base path if your server differs
  String get iconUrl => icon;
}

class CategoryApiResponse {
  final bool success;
  final List<SocialCategory> data;
  final String message;
  final int statusCode;

  const CategoryApiResponse({
    required this.success,
    required this.data,
    required this.message,
    required this.statusCode,
  });
}

class CategoriesProvider {
  static const String _baseUrl = 'https://api.tapclub.in';

  Map<String, String> _headers(String token) => {
    'Content-Type':  'application/json',
    'Authorization': 'Bearer $token',
  };

  /// GET /api/social-categories
  Future<CategoryApiResponse> getAllCategories(String token) async {
    try {
      final uri      = Uri.parse('$_baseUrl/api/social-categories');
      final response = await http
          .get(uri, headers: _headers(token))
          .timeout(const Duration(seconds: 30));

      debugPrint('=== getAllCategories ===');
      debugPrint('  status : ${response.statusCode}');
      debugPrint('  body   : ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(response.body);

        // API returns a plain list OR a wrapped { data: [...] } object
        List<dynamic> list;
        if (decoded is List) {
          list = decoded;
        } else if (decoded is Map && decoded['data'] is List) {
          list = decoded['data'] as List;
        } else {
          list = [];
        }

        final categories = list
            .map((e) => SocialCategory.fromJson(e as Map<String, dynamic>))
            .toList();

        return CategoryApiResponse(
          success:    true,
          data:       categories,
          message:    'Success',
          statusCode: response.statusCode,
        );
      }

      return CategoryApiResponse(
        success:    false,
        data:       [],
        message:    'Failed (${response.statusCode})',
        statusCode: response.statusCode,
      );
    } catch (e, st) {
      debugPrint('CategoriesProvider error: $e\n$st');
      return CategoryApiResponse(
        success:    false,
        data:       [],
        message:    'Error: $e',
        statusCode: 0,
      );
    }
  }

  /// GET /api/social-categories/:id
  Future<SocialCategory?> getCategoryById(String token, String id) async {
    try {
      final uri      = Uri.parse('$_baseUrl/api/social-categories/$id');
      final response = await http
          .get(uri, headers: _headers(token))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(response.body);
        final Map<String, dynamic> json =
        decoded is Map ? Map<String, dynamic>.from(decoded) : {};
        return SocialCategory.fromJson(json);
      }
      return null;
    } catch (e) {
      debugPrint('getCategoryById error: $e');
      return null;
    }
  }
}