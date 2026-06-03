import 'package:get/get.dart';

import '../controllers/isi_kuis_controller.dart';

class IsiKuisBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IsiKuisController>(
      () => IsiKuisController(),
    );
  }
}
