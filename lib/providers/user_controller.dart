import 'package:get/get.dart';

class UserController extends GetxController {
  static UserController get to => Get.find();

  RxMap user = {}.obs;

  void setUser(dynamic data) {
    user.value = data ?? {};
  }

  void clearUser() {
    user.value = {};
  }
}