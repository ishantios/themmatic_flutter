import 'package:shared_preferences/shared_preferences.dart';

class PrefService {
  static const _tokenKey = "token";
  static const _userIdKey = "user_id";
  static const _userNameKey = "user_name";
  static const _imageKey = "user_image";
  static const _userMobileKey = "mobile_number";

  /// SAVE DATA
  static Future<void> saveUser({
    required String token,
    required int userId,
    required String name,
    required String mobile,
    String? image,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userMobileKey, mobile);
    await prefs.setInt(_userIdKey, userId);
    await prefs.setString(_userNameKey, name);


    if (image != null) {
      await prefs.setString(_imageKey, image);
    }
  }

  /// GET TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<String?> getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  static Future<String?> getImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_imageKey);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  static Future<String?> getMobile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userMobileKey);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}