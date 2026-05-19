import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find();

  RxString token  = ''.obs;
  RxString userId = ''.obs;

  Future<void> setToken(String t) async {
    token.value = t;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', t);
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    token.value = prefs.getString('token') ?? '';
    userId.value = prefs.getString('userId') ?? ''; // ✅ ADD THIS
  }

  // ✅ setUserId mein bhi save karo SharedPreferences mein
  Future<void> setUserId(String id) async {
    userId.value = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', id); // ✅ ADD THIS
  }

  bool get isLoggedIn => token.value.isNotEmpty;

  Future<void> logout() async {
    token.value = '';
    userId.value = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userId'); // ✅ ADD THIS
  }
}