import 'package:get/get.dart';
import '../../editProfile/controllers/edit_profile_controller.dart';

class UpdateRelationController extends GetxController {
  RxString selectedRelation = "".obs;

  @override
  void onInit() {
    super.onInit();
    selectedRelation.value = Get.find<EditProfileController>().relationship.value;
  }

  void selectRelation(String relation) {
    selectedRelation.value = relation;
  }

  void updateRelation() {
    if (selectedRelation.value.isEmpty) {
      Get.snackbar(
        "Select Status",
        "Please select a relationship status before updating.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    Get.find<EditProfileController>().relationship.value = selectedRelation.value;
    Get.back();
  }

  final List<Map<String, dynamic>> relationshipList = [
    {'title': 'Single',       'image': 'assets/image/bachelor (1).svg'},
    {'title': 'Relationship', 'image': 'assets/image/love (1).svg'},
    {'title': 'Engaged',      'image': 'assets/image/diamond-ring.svg'},
    {'title': 'Married',      'image': 'assets/image/wedding-rings (3).svg'},
    {'title': 'Divorced',     'image': 'assets/image/broken-heart (1).svg'},
    {'title': 'Widowed',      'image': 'assets/image/elder (1).svg'},
  ];
}