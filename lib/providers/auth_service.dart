// lib/app/services/auth_service.dart
import 'package:get/get.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find();

  RxString token  = ''.obs;
  RxString userId = ''.obs;

  void setToken(String t) => token.value = t;
  void setUserId(String id) => userId.value = id;

  bool get isLoggedIn => token.value.isNotEmpty;
}