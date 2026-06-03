import 'package:get/get.dart';

import '../modules/border/bindings/border_binding.dart';
import '../modules/border/views/border_view.dart';
import '../modules/history_kuis/bindings/history_kuis_binding.dart';
import '../modules/history_kuis/views/history_kuis_view.dart';
import '../modules/history_materi/bindings/history_materi_binding.dart';
import '../modules/history_materi/views/history_materi_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/isi_kuis/bindings/isi_kuis_binding.dart';
import '../modules/isi_kuis/views/isi_kuis_view.dart';
import '../modules/isi_materi/bindings/isi_materi_binding.dart';
import '../modules/isi_materi/views/isi_materi_view.dart';
import '../modules/leaderboard/bindings/leaderboard_binding.dart';
import '../modules/leaderboard/views/leaderboard_view.dart';
import '../modules/level/bindings/level_binding.dart';
import '../modules/level/views/level_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/materi/bindings/materi_binding.dart';
import '../modules/materi/views/materi_view.dart';
import '../modules/pilihan_kuis/bindings/pilihan_kuis_binding.dart';
import '../modules/pilihan_kuis/views/pilihan_kuis_view.dart';
import '../modules/profil_guest/bindings/profil_guest_binding.dart';
import '../modules/profil_guest/views/profil_guest_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/register/bindings/register_binding.dart';
import '../modules/register/views/register_view.dart';
import '../modules/semua_bahasa/bindings/semua_bahasa_binding.dart';
import '../modules/semua_bahasa/views/semua_bahasa_view.dart';
import '../modules/setelah_kuis/bindings/setelah_kuis_binding.dart';
import '../modules/setelah_kuis/views/setelah_kuis_view.dart';
import '../modules/setting/bindings/setting_binding.dart';
import '../modules/setting/views/setting_view.dart';
import '../modules/splashscreen/bindings/splashscreen_binding.dart';
import '../modules/splashscreen/views/splashscreen_view.dart';
import '../modules/tersimpan/bindings/tersimpan_binding.dart';
import '../modules/tersimpan/views/tersimpan_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.HOME;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.SPLASHSCREEN,
      page: () => const SplashscreenView(),
      binding: SplashscreenBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: _Paths.ISI_KUIS,
      page: () => const IsiKuisView(),
      binding: IsiKuisBinding(),
    ),
    GetPage(
      name: _Paths.MATERI,
      page: () => const MateriView(),
      binding: MateriBinding(),
    ),
    GetPage(
      name: _Paths.ISI_MATERI,
      page: () => const IsiMateriView(),
      binding: IsiMateriBinding(),
    ),
    GetPage(
      name: _Paths.LEADERBOARD,
      page: () => const LeaderboardView(),
      binding: LeaderboardBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: _Paths.SETTING,
      page: () => const SettingView(),
      binding: SettingBinding(),
    ),
    GetPage(
      name: _Paths.TERSIMPAN,
      page: () => const TersimpanView(),
      binding: TersimpanBinding(),
    ),
    GetPage(
      name: _Paths.HISTORY_KUIS,
      page: () => const HistoryKuisView(),
      binding: HistoryKuisBinding(),
    ),
    GetPage(
      name: _Paths.HISTORY_MATERI,
      page: () => const HistoryMateriView(),
      binding: HistoryMateriBinding(),
    ),
    GetPage(
      name: _Paths.SETELAH_KUIS,
      page: () => const SetelahKuisView(),
      binding: SetelahKuisBinding(),
    ),
    GetPage(
      name: _Paths.PILIHAN_KUIS,
      page: () => const PilihanKuisView(),
      binding: PilihanKuisBinding(),
    ),
    GetPage(
      name: _Paths.PROFIL_GUEST,
      page: () => const ProfileGuestView(),
      binding: ProfilGuestBinding(),
    ),
    GetPage(
      name: _Paths.SEMUA_BAHASA,
      page: () => const SemuaBahasaView(),
      binding: SemuaBahasaBinding(),
    ),
    GetPage(
      name: _Paths.LEVEL,
      page: () => const LevelView(),
      binding: LevelBinding(),
    ),
    GetPage(
      name: _Paths.BORDER,
      page: () => const BorderView(),
      binding: BorderBinding(),
    ),
  ];
} 