import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/level_controller.dart';

class LevelView extends GetView<LevelController> {
  const LevelView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: controller.goBack,
                    icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  ),
                  const Expanded(
                    child: Text(
                      'Pilih Level',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // ── Nama Bahasa ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  controller.languageName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1C3A6E),
                  ),
                ),
              ),
            ),

            // ── Grid Level ─────────────────────────────────────────────
            // TIDAK pakai Obx di sini — tiap card punya Obx sendiri
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: controller.visibleLevel.value,
                  itemBuilder: (context, index) {
                    final level = index + 1;
                    final unlocked = controller.isLevelUnlocked(level);
                    return _LevelCard(
                      level: level,
                      unlocked: unlocked,
                      onTap: () => controller.goToKuis(level),
                    );
                  },
                );
              }),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int level;
  final bool unlocked;
  final VoidCallback onTap;

  const _LevelCard({
    required this.level,
    required this.unlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: unlocked ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: unlocked ? const Color(0xFF1C3A6E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: unlocked
                ? const Color(0xFF1C3A6E)
                : const Color(0xFFD0DCEE),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: unlocked
                  ? const Color(0xFF1C3A6E).withOpacity(0.25)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!unlocked)
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFD0DCEE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: Color(0xFF8FA3C0),
                ),
              )
            else
              const SizedBox(height: 4),

            if (unlocked) const SizedBox(height: 4),

            if (unlocked)
              const Text(
                'Terbuka',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),

            const SizedBox(height: 6),

            Text(
              'LVL $level',
              style: TextStyle(
                fontSize: level >= 10 ? 26 : 30,
                fontWeight: FontWeight.bold,
                color: unlocked ? Colors.white : const Color(0xFF8FA3C0),
              ),
            ),

            if (!unlocked) ...[
              const SizedBox(height: 4),
              const Text(
                'Terkunci',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF8FA3C0),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
