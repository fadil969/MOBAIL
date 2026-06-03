import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../services/auth_service.dart';
import '../../../services/border_shop_service.dart';

class HomeController extends GetxController {
  final RxInt currentIndex = 0.obs;
  final AuthService authService = Get.find<AuthService>();
  final BorderShopService borderShopService = Get.find<BorderShopService>();
  final NumberFormat _coinFormat = NumberFormat.decimalPattern('en_US');

  int get coins => borderShopService.coins.value;
  String get formattedCoins => _coinFormat.format(coins);

  final List<Map<String, dynamic>> pulauList = [
    {
      'name': 'Pulau Jawa',
      'image': 'gambar/Home/Jawak.jpg',
      'isLocked': false,
    },
    {
      'name': 'Pulau Kalimantan',
      'image': 'gambar/Home/Kalimantan.jpg',
      'isLocked': false,
    },
    {
      'name': 'Pulau Sumatera',
      'image': 'gambar/Home/Sumatra.jpg',
      'isLocked': false,
    },
    {
      'name': 'Pulau Papua',
      'image': 'gambar/Home/Papua.jpg',
      'isLocked': false,
    },
    {
      'name': 'Pulau Sulawesi',
      'image': 'gambar/Home/Sulawesi.jpg',
      'isLocked': false,
    },
  ];

  void changeTab(int index) {
    currentIndex.value = index;
  }

  // Navigasi ke halaman pilih bahasa per pulau — cek login
  void goToIslandDetail(String islandName) {
    if (!authService.isLoggedIn) {
      _showLoginRequired();
      return;
    }
    Get.toNamed('/pilihan-kuis', arguments: {'islandName': islandName});
  }

  // Banner "Mulai Kuis" → ke halaman semua bahasa (gabungan) — cek login
  void goToQuizFromBanner() {
    if (!authService.isLoggedIn) {
      _showLoginRequired();
      return;
    }
    Get.toNamed('/semua-bahasa');
  }

  void _showLoginRequired() {
    Get.snackbar(
      'Perlu Login',
      'Silakan login untuk memulai kuis',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF2B5BA6),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      mainButton: TextButton(
        onPressed: () {
          Get.back();
          Get.toNamed('/login');
        },
        child: const Text(
          'Login',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
