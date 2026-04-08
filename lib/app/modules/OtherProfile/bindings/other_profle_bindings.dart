import 'package:get/get.dart';
import '../controllers/other_profle_controllers.dart';

class OtherProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OtherProfileController>(() => OtherProfileController());
  }
}