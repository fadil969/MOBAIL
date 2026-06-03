import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../materi/controllers/materi_controller.dart';
import '../../leaderboard/controllers/leaderboard_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../profil_guest/controllers/profil_guest_controller.dart';
import '../../tersimpan/controllers/tersimpan_controller.dart';
import '../../history_materi/controllers/history_materi_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Controller tab utama
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<MateriController>(() => MateriController());
    Get.lazyPut<LeaderboardController>(() => LeaderboardController());

    // Profile controller (untuk user yang sudah login)
    Get.lazyPut<ProfileController>(() => ProfileController());

    // Guest profile controller — di-put permanen agar selalu tersedia
    // tanpa perlu route binding terpisah
    Get.put<ProfileGuestController>(
      ProfileGuestController(),
      permanent: true,
    );

    Get.put<TersimpanController>(
      TersimpanController(),
      permanent: true,
    );
    Get.put<HistoryMateriController>(
      HistoryMateriController(),
      permanent: true,
    );
  }
}