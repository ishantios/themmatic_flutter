import 'package:flutter/material.dart';

class ActiveUserModel {
  final String id;
  final String name;
  final int age;
  final String profession;
  final String photo;
  final String gender;
  final List<String> vibes;
  final String smoke;
  final String drink;
  final String personality;
  final String relationship;
  final List<String> languages;
  final String about;

  ActiveUserModel({
    required this.id,
    required this.name,
    required this.age,
    required this.profession,
    required this.photo,
    required this.gender,
    required this.vibes,
    required this.smoke,
    required this.drink,
    required this.personality,
    required this.relationship,
    required this.languages,
    required this.about,
  });

  factory ActiveUserModel.fromJson(Map<String, dynamic> json) {
    List<String> parseList(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) return raw.map((e) => e.toString()).toList();
      return [];
    }

    // ── Age from dob ───────────────────────────────────────────────
    int parseAge(dynamic dob) {
      if (dob == null) return 0;
      try {
        final birth = DateTime.parse(dob.toString());
        final now = DateTime.now();
        int age = now.year - birth.year;
        if (now.month < birth.month ||
            (now.month == birth.month && now.day < birth.day)) {
          age--;
        }
        return age;
      } catch (_) {
        return 0;
      }
    }

    // ── Photo — API sends photo_url ────────────────────────────────
    String parsePhoto(Map<String, dynamic> json) {
      // API response key is photo_url
      if (json['photo_url'] != null &&
          json['photo_url'].toString().isNotEmpty) {
        return json['photo_url'].toString();
      }
      // fallbacks for other possible keys
      if (json['photo'] != null && json['photo'].toString().isNotEmpty) {
        return json['photo'].toString();
      }
      if (json['profile_photo'] != null) {
        return json['profile_photo'].toString();
      }
      if (json['photos'] is List && (json['photos'] as List).isNotEmpty) {
        final first = (json['photos'] as List).first;
        if (first is Map) return first['photo_url']?.toString() ?? '';
        return first.toString();
      }
      if (json['profile'] is Map) {
        final p = json['profile'] as Map;
        return p['photo']?.toString() ?? p['profile_photo']?.toString() ?? '';
      }
      return '';
    }

    return ActiveUserModel(
      // API sends user_id, not id
      id: json['user_id']?.toString() ?? json['id']?.toString() ?? '',

      // API sends user_name, not name / full_name
      name: json['user_name']?.toString() ??
          json['name']?.toString() ??
          json['full_name']?.toString() ??
          'Unknown',

      // API sends dob, not age — calculate from dob
      age: parseAge(json['dob'] ?? json['age']),

      // API doesn't send profession — graceful fallback
      profession: json['profession']?.toString() ??
          json['job']?.toString() ??
          json['occupation']?.toString() ??
          '',

      photo: parsePhoto(json),

      gender: json['gender']?.toString() ?? '',

      vibes: parseList(json['vibes'] ?? json['vibe']),

      smoke: json['smoke']?.toString() ??
          json['smoking']?.toString() ??
          '',

      drink: json['drink']?.toString() ??
          json['drinking']?.toString() ??
          '',

      personality: json['personality']?.toString() ?? '',

      relationship: json['relationship']?.toString() ??
          json['relationship_status']?.toString() ??
          '',

      languages: parseList(json['languages'] ?? json['language']),

      about: json['about']?.toString() ??
          json['bio']?.toString() ??
          '',
    );
  }
}