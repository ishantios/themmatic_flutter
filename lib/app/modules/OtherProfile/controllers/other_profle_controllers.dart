import 'package:get/get.dart';
import '../../../../Model/active_user_model.dart';

class OtherProfileController extends GetxController {

  late ActiveUserModel person;

  @override
  void onInit() {
    super.onInit();
    // Receive ActiveUserModel passed via Get.arguments from DiscoverTab
    final args = Get.arguments;

    if (args is ActiveUserModel) {
      person = args;
    } else {
      // Fallback empty model — won't crash if args is missing
      person = ActiveUserModel(
        id:           '',
        name:         'Unknown',
        age:          0,
        profession:   '',
        photo:        '',
        gender:       '',
        vibes:        [],
        smoke:        '',
        drink:        '',
        personality:  '',
        relationship: '',
        languages:    [],
        about:        '',
      );
    }
  }
}