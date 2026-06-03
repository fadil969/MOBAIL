import 'package:get/get.dart';
import '../controllers/tersimpan_controller.dart';

class TersimpanBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<TersimpanController>()) {
      Get.find<TersimpanController>().loadTersimpan();
    } else {
      Get.put<TersimpanController>(TersimpanController(), permanent: true);
    }
  }
}
