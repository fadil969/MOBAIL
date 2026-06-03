import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../../services/auth_service.dart';

// Import view tab
import '../../materi/views/materi_view.dart';
import '../../leaderboard/views/leaderboard_view.dart';
import '../../profile/views/profile_view.dart';
import '../../profil_guest/views/profil_guest_view.dart'; // BUGFIX: import guest view

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // BUGFIX: Ambil AuthService untuk cek status login secara reaktif
    final authService = Get.find<AuthService>();

    return Obx(
      () => Scaffold(
        backgroundColor: Colors.white,

        // Semua tab tetap hidup di memory, hanya yang aktif terlihat
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: [
            const _BerandaTab(),
            const MateriView(),
            const LeaderboardView(),
            // BUGFIX: Tampilkan ProfileGuestView jika belum login,
            // ProfileView jika sudah login. Reactive karena pakai Obx di luar.
            authService.isLoggedIn
                ? const ProfileView()
                : const ProfileGuestView(),
          ],
        ),

        bottomNavigationBar: _buildBottomNavBar(),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.black87,
          unselectedItemColor: Colors.grey[500],
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          onTap: controller.changeTab,
          items: [
            BottomNavigationBarItem(
              icon: Image.asset('gambar/icon/home1.png', width: 26, height: 26),
              activeIcon:
                  Image.asset('gambar/icon/home2.png', width: 26, height: 26),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('gambar/icon/buku1.png', width: 26, height: 26),
              activeIcon:
                  Image.asset('gambar/icon/buku2.png', width: 26, height: 26),
              label: 'Materi',
            ),
            BottomNavigationBarItem(
              icon:
                  Image.asset('gambar/icon/podium1.png', width: 26, height: 26),
              activeIcon:
                  Image.asset('gambar/icon/podium.png', width: 26, height: 26),
              label: 'Leaderboard',
            ),
            BottomNavigationBarItem(
              icon:
                  Image.asset('gambar/icon/akun1.png', width: 26, height: 26),
              activeIcon:
                  Image.asset('gambar/icon/akun2.png', width: 26, height: 26),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab Beranda (private, hanya dipakai di file ini)
// ─────────────────────────────────────────────────────────────────────────────
class _BerandaTab extends GetView<HomeController> {
  const _BerandaTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Nusava',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  Obx(
                    () => _CoinChip(amount: controller.formattedCoins),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildBannerCard(),
              const SizedBox(height: 28),
              const Text(
                'Pilih Pulau',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 14),
              ...controller.pulauList
                  .map((pulau) => _buildPulauCard(pulau))
                  .toList(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBannerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        color: const Color(0xFF5BA4B8),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mari mulai berpetualang!',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Jelajahi keberagaman bahasa yang ada di Indonesia.',
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.white,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 42,
            child: ElevatedButton(
              onPressed: controller.goToQuizFromBanner,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF4A90A4),
                padding: const EdgeInsets.symmetric(horizontal: 28),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Mulai Kuis',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulauCard(Map<String, dynamic> pulau) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              spreadRadius: 0,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              child: Stack(
                children: [
                  Image.asset(
                    pulau['image'],
                    width: double.infinity,
                    height: 165,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    height: 165,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.55),
                        ],
                        stops: const [0.45, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    left: 16,
                    child: Text(
                      pulau['name'],
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 6,
                            color: Colors.black45,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => controller.goToIslandDetail(pulau['name']),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00AEEF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Mulai Kuis',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoinChip extends StatelessWidget {
  final String amount;

  const _CoinChip({required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E3),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFFFD77A)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'gambar/icon/coin.png',
            width: 22,
            height: 22,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
          const SizedBox(width: 7),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF5B4100),
            ),
          ),
        ],
      ),
    );
  }
}
