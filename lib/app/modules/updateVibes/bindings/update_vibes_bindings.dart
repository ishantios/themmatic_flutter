import 'package:get/get.dart';
import '../controllers/update_vibes_controllers.dart';

class UpdateVibesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UpdateVibesController>(() => UpdateVibesController());
  }
}