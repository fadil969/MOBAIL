import 'package:get/get.dart';

import '../controllers/pilihan_kuis_controller.dart';

class PilihanKuisBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PilihanKuisController>(
      () => PilihanKuisController(),
    );
  }
}
