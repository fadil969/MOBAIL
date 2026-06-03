import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pjbl_backend/app/modules/splashscreen/controllers/splashscreen_controller.dart';

class SplashscreenView extends GetView<SplashscreenController> {
  const SplashscreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Background gradasi biru gelap (full screen)
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A3F6F),
              Color(0xFF205295),
              Color(0xFF1565C0),
            ],
          ),
        ),
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // ── Background biru muda STAY di tengah (tidak bergerak) ──
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF5BA4B8).withOpacity(0.35),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.lightBlue.withOpacity(0.4),
                      blurRadius: 60,
                      spreadRadius: 20,
                    ),
                  ],
                ),
              ),

              // ── Logo burung bergerak dari kanan ke tengah ──
              AnimatedBuilder(
                animation: controller.animationController,
                builder: (context, child) {
                  return SlideTransition(
                    position: controller.slideAnimation,
                    child: child,
                  );
                },
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Image.asset(
                      'gambar/logo1.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}