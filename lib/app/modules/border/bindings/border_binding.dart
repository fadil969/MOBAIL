import 'package:get/get.dart';

import '../controllers/border_controller.dart';

class BorderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BorderController>(
      () => BorderController(),
    );
  }
}
