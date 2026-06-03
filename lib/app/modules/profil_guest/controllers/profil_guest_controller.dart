import 'package:get/get.dart';

class ProfileGuestController extends GetxController {
  // Data profil guest
  final RxString userName = 'Pengguna Tamu'.obs;

  // Statistik (semua 0 untuk guest)
  final RxString statBermain = '0'.obs;
  final RxString statPrestasi = '0'.obs;
  final RxString statSkor = '0'.obs;

  // Navigasi ke halaman settings
  void goToSettings() {
    Get.toNamed('/setting');
  }

  // Navigasi ke halaman login
  // Tombol ini yang menjadi pintu masuk ke halaman login
  void goToLogin() {
    Get.toNamed('/login');
  }
}