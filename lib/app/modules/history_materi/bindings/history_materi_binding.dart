import 'package:get/get.dart';

import '../controllers/history_materi_controller.dart';

class HistoryMateriBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HistoryMateriController>(
      () => HistoryMateriController(),
    );
  }
}
