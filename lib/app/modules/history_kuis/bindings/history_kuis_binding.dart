import 'package:get/get.dart';
import '../controllers/history_kuis_controller.dart';

class HistoryKuisBinding extends Bindings {
  @override
  void dependencies() {
    // permanent: true agar data history tidak hilang saat berpindah halaman
    if (Get.isRegistered<HistoryKuisController>()) {
      Get.find<HistoryKuisController>().loadHistory();
    } else {
      Get.put<HistoryKuisController>(HistoryKuisController(), permanent: true);
    }
  }
}
