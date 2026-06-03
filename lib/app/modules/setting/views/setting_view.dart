import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/setting_controller.dart';

class SettingView extends GetView<SettingController> {
  const SettingView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: controller.goBack,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Judul ─────────────────────────────────────────────────
            const Center(
              child: Text(
                'Pengaturan',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ── Bahasa ────────────────────────────────────────────────
            _buildSettingItem(
              title: 'Bahasa',
              subtitle: 'Bahasa Indonesia',
              onTap: controller.goToBahasa,
            ),

            const SizedBox(height: 12),

            // ── Bergabung ─────────────────────────────────────────────
            Obx(
              () => _buildSettingItem(
                title: 'Bergabung',
                subtitle: controller.bergabungFormatted,
                onTap: () {},
              ),
            ),

            const SizedBox(height: 12),

            // ── Hubungi Kami ──────────────────────────────────────────
            _buildSettingItem(
              title: 'Hubungi Kami',
              onTap: controller.goToHubungiKami,
            ),

            const SizedBox(height: 12),

            // ── Keluar ────────────────────────────────────────────────
            _buildLogoutItem(),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tombol Keluar (merah, berbeda dari item lain) ──────────────
  Widget _buildLogoutItem() {
    return InkWell(
      onTap: controller.logout,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red.shade300),
          borderRadius: BorderRadius.circular(8),
          color: Colors.red.shade50,
        ),
        child: Row(
          children: [
            Icon(Icons.logout, color: Colors.red.shade600, size: 20),
            const SizedBox(width: 12),
            Text(
              'Keluar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.red.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
