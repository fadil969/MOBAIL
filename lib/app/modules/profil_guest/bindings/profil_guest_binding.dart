import 'package:get/get.dart';
import '../controllers/profil_guest_controller.dart';

class ProfilGuestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileGuestController>(
      () => ProfileGuestController(),
    );
  }
}
