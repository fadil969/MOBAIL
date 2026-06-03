import 'package:get/get.dart';

import '../controllers/setelah_kuis_controller.dart';

class SetelahKuisBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SetelahKuisController>(
      () => SetelahKuisController(),
    );
  }
}