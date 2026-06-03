import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashscreenController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<Offset> slideAnimation;

  @override
  void onInit() {
    super.onInit();

    // Animasi burung dari kanan ke tengah
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    slideAnimation = Tween<Offset>(
      begin: const Offset(5.0, 0.0), // mulai dari luar kanan layar
      end: Offset.zero,              // berhenti di tengah
    ).animate(CurvedAnimation(
      parent: animationController,
      curve: Curves.easeOutCubic,
    ));

    animationController.forward();
  }

  @override
  void onReady() {
    super.onReady();
    _navigate();
  }

  Future<void> _navigate() async {
    // Tunggu animasi selesai + sedikit jeda
    await Future.delayed(const Duration(milliseconds: 2000));

    // Selalu ke home (untuk pertama kali buka atau sudah login)
    // Tab profil akan mendeteksi sendiri apakah sudah login atau belum
    Get.offAllNamed('/home');
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}