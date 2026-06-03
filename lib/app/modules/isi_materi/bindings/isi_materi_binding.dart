import 'package:get/get.dart';
import '../controllers/isi_materi_controller.dart';

class IsiMateriBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IsiMateriController>(
      () => IsiMateriController(),
      fenix: true,
    );
  }
}