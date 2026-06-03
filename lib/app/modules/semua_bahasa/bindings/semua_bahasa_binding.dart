import 'package:get/get.dart';
import '../controllers/semua_bahasa_controller.dart';

class SemuaBahasaBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SemuaBahasaController>(() => SemuaBahasaController());
  }
}
