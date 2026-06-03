import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/bordered_avatar.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Header Profil + ikon settings ─────────────────────────
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Stack(
                  children: [
                    const Center(
                      child: Text(
                        'Profil',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      child: GestureDetector(
                        onTap: controller.goToBorderShop,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEAF1FB),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.storefront,
                            size: 20,
                            color: Color(0xFF2B5BA6),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: GestureDetector(
                        onTap: controller.goToSettings,
                        child: Image.asset(
                          'gambar/icon/setting.png',
                          width: 28,
                          height: 28,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Avatar ────────────────────────────────────────────────
              Obx(
                () => BorderedAvatar(
                  borderAssetPath: controller.borderShop.activeBorder.assetPath,
                  photoUrl: controller.photoUrl.value,
                  size: 132,
                  avatarSize: 100,
                  iconSize: 50,
                ),
              ),

              const SizedBox(height: 8),

              TextButton.icon(
                onPressed: () => _showEditPhotoSheet(),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF2B5BA6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.camera_alt, size: 18),
                label: const Text(
                  'Edit Foto Profile',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 8),

              // ── Nama + tombol rename ───────────────────────────────────
              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Spacer kiri agar nama tetap di tengah
                    const SizedBox(width: 32),

                    Flexible(
                      child: Text(
                        controller.userName.value,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Tombol edit rename di sebelah kanan nama
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => controller.showRenameDialog(context),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1FB),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 16,
                          color: Color(0xFF2B5BA6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Email ─────────────────────────────────────────────────
              Obx(
                () => Text(
                  controller.userEmail.value,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),

              const SizedBox(height: 30),

              // ── Statistik ─────────────────────────────────────────────
              Obx(
                () => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem(controller.statBermain.value, 'Bermain'),
                      Container(
                        height: 40,
                        width: 1,
                        color: Colors.grey.shade300,
                      ),
                      _buildStatItem(
                        controller.statLeaderboard.value,
                        'Leaderboard',
                      ),
                      Container(
                        height: 40,
                        width: 1,
                        color: Colors.grey.shade300,
                      ),
                      _buildStatItem(controller.statSkor.value, 'Skor Akhir'),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // ── Riwayat Section ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Riwayat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildMenuButton(
                      title: 'Riwayat Kuis',
                      subtitle: 'Lihat perkembangan dan skor terbaikmu',
                      onTap: controller.goToRiwayatKuis,
                    ),

                    const SizedBox(height: 12),

                    _buildMenuButton(
                      title: 'Riwayat Materi',
                      subtitle: 'Lihat materi yang sudah kamu pelajari',
                      onTap: controller.goToRiwayatMateri,
                    ),

                    const SizedBox(height: 12),

                    _buildMenuButton(
                      title: 'Tersimpan',
                      subtitle: 'Lihat materi yang kamu simpan',
                      onTap: controller.goToTersimpan,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditPhotoSheet() {
    controller.clearSelectedProfilePhoto();

    Get.bottomSheet(
      SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Obx(() {
            final hasSelectedPhoto =
                controller.selectedProfilePhoto.value != null;
            final isSaving = controller.isLoading.value;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Edit Foto Profile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: Get.back,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                BorderedAvatar(
                  borderAssetPath: controller.borderShop.activeBorder.assetPath,
                  photoUrl: controller.photoUrl.value,
                  imageBytes: controller.selectedProfilePhotoBytes.value,
                  size: 118,
                  avatarSize: 90,
                  iconSize: 42,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: isSaving ? null : controller.changeProfilePhoto,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2B5BA6),
                      side: const BorderSide(color: Color(0xFF2B5BA6)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: Text(hasSelectedPhoto ? 'Ganti Foto' : 'Pilih Foto'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: (!hasSelectedPhoto || isSaving)
                        ? null
                        : controller.saveProfilePhoto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2B5BA6),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      disabledForegroundColor: Colors.grey.shade600,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save, size: 18),
                    label: Text(isSaving ? 'Menyimpan...' : 'Simpan Foto'),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    ).whenComplete(controller.clearSelectedProfilePhoto);
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildMenuButton({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2C5F7F), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
