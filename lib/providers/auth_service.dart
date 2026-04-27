// lib/app/services/auth_service.dart
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find();

  RxString token  = ''.obs;
  RxString userId = ''.obs;

  // ✅ SET TOKEN + SAVE
  Future<void> setToken(String t) async {
    token.value = t;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', t);
  }

  // ✅ LOAD TOKEN (app start pe)
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
  }

  void setUserId(String id) => userId.value = id;

  bool get isLoggedIn => token.value.isNotEmpty;

  // ✅ LOGOUT
  Future<void> logout() async {
    token.value = '';
    userId.value = '';

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}