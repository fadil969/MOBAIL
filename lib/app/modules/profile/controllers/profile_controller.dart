import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/border_shop_service.dart';
import '../../../services/firestore_service.dart';
import '../../../services/supabase_storage_service.dart';

class ProfileController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final SupabaseStorageService _storageService =
      Get.find<SupabaseStorageService>();
  final BorderShopService borderShop = Get.find<BorderShopService>();
  final ImagePicker _imagePicker = ImagePicker();
  Worker? _authUserWorker;

  final Rxn<UserModel> user = Rxn<UserModel>();
  final RxBool isLoading = false.obs;
  final RxBool isRenaming = false.obs; // loading state saat simpan rename

  final RxString userName = '-'.obs;
  final RxString userEmail = '-'.obs;
  final RxString joinDate = ''.obs;
  final RxString statBermain = '0'.obs;
  final RxString statLeaderboard = '10+'.obs;
  final RxString statSkor = '0'.obs;
  final Rxn<String> photoUrl = Rxn<String>();
  final Rxn<XFile> selectedProfilePhoto = Rxn<XFile>();
  final Rxn<Uint8List> selectedProfilePhotoBytes = Rxn<Uint8List>();

  // Controller untuk TextField rename dialog
  final TextEditingController renameController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    ever(user, _syncFields);
    _authUserWorker = ever(_authService.currentUser, (freshUser) {
      user.value = freshUser;
      if (freshUser != null) {
        loadLeaderboardRank();
      }
    });
    user.value = _authService.currentUser.value;
    loadProfile();
  }

  @override
  void onClose() {
    _authUserWorker?.dispose();
    renameController.dispose();
    super.onClose();
  }

  void _syncFields(UserModel? u) {
    userName.value = u?.name ?? '-';
    userEmail.value = u?.email ?? '-';
    joinDate.value = u?.joinDateFormatted ?? '';
    statBermain.value = '${u?.totalGames ?? 0}';
    statSkor.value = '${u?.totalScore ?? 0}';
    photoUrl.value = u?.photoUrl;
  }

  Future<void> loadProfile() async {
    final uid = _authService.uid;
    if (uid == null) return;

    isLoading.value = true;
    try {
      final fresh = await _firestoreService.getUser(uid);
      if (fresh != null) user.value = fresh;
      await borderShop.loadUserState();
      await loadLeaderboardRank();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadLeaderboardRank() async {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty) {
      statLeaderboard.value = '10+';
      return;
    }

    try {
      final topUsers = await _firestoreService.getLeaderboard(limit: 10);
      final index = topUsers.indexWhere((entry) => entry['uid'] == uid);
      statLeaderboard.value = index == -1 ? '10+' : '${index + 1}';
    } catch (e, stackTrace) {
      debugPrint('PROFILE_LEADERBOARD_RANK_ERROR: $e');
      debugPrint('PROFILE_LEADERBOARD_RANK_STACKTRACE: $stackTrace');
      statLeaderboard.value = '10+';
    }
  }

  Future<void> changeProfilePhoto() async {
    final uid = _authService.uid;
    debugPrint('CHANGE_PROFILE_PHOTO_FIREBASE_UID: $uid');

    if (uid == null) {
      _showErrorSnackbar('User harus login untuk mengganti foto profil.');
      return;
    }

    try {
      final pickedPhoto = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (pickedPhoto == null) return;

      final photoBytes = await pickedPhoto.readAsBytes();
      selectedProfilePhoto.value = pickedPhoto;
      selectedProfilePhotoBytes.value = photoBytes;
    } catch (e, stackTrace) {
      debugPrint('UPLOAD_PROFILE_ERROR: $e');
      debugPrint('UPLOAD_PROFILE_STACKTRACE: $stackTrace');
      _showErrorSnackbar('Tidak bisa memilih foto, coba lagi.');
    }
  }

  Future<void> saveProfilePhoto() async {
    final uid = _authService.uid;
    const bucketName = 'profile-photos';
    final storagePathFormat = uid == null
        ? null
        : 'users/$uid/avatar_{timestamp}.jpg';

    debugPrint('SAVE_PROFILE_PHOTO_FIREBASE_UID: $uid');
    debugPrint('SAVE_PROFILE_PHOTO_BUCKET: $bucketName');
    debugPrint('SAVE_PROFILE_PHOTO_PATH_FORMAT: $storagePathFormat');

    if (uid == null) {
      _showErrorSnackbar('User harus login untuk menyimpan foto profil.');
      return;
    }

    final selectedPhoto = selectedProfilePhoto.value;
    if (selectedPhoto == null) {
      _showErrorSnackbar('Pilih foto terlebih dahulu.');
      return;
    }

    isLoading.value = true;
    try {
      final uploadedPhotoUrl = await _storageService.uploadProfilePhoto(
        uid: uid,
        image: selectedPhoto,
      );

      await _firestoreService.updateUserProfile(
        uid,
        photoUrl: uploadedPhotoUrl,
      );

      photoUrl.value = uploadedPhotoUrl;
      if (user.value != null) {
        user.value = user.value!.copyWith(photoUrl: uploadedPhotoUrl);
      }
      if (_authService.currentUser.value != null) {
        _authService.currentUser.value = _authService.currentUser.value!
            .copyWith(photoUrl: uploadedPhotoUrl);
      }

      clearSelectedProfilePhoto();
      await loadProfile();

      if (Get.isBottomSheetOpen == true) Get.back();
      _showSuccessSnackbar('Foto profil berhasil disimpan.');
    } catch (e, stackTrace) {
      debugPrint('UPLOAD_PROFILE_ERROR: $e');
      debugPrint('UPLOAD_PROFILE_STACKTRACE: $stackTrace');
      _showErrorSnackbar('Tidak bisa menyimpan foto profil, coba lagi.');
    } finally {
      isLoading.value = false;
    }
  }

  void clearSelectedProfilePhoto() {
    selectedProfilePhoto.value = null;
    selectedProfilePhotoBytes.value = null;
  }

  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'Berhasil',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF2B5BA6),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Gagal',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  // ── Rename ────────────────────────────────────────────────────
  /// Buka dialog rename — isi field dengan nama sekarang
  void showRenameDialog(BuildContext context) {
    renameController.text = userName.value == '-' ? '' : userName.value;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RenameDialog(controller: this),
    );
  }

  /// Simpan nama baru ke Firestore
  Future<void> saveRename() async {
    final newName = renameController.text.trim();
    if (newName.isEmpty) {
      Get.snackbar(
        'Nama kosong',
        'Nama tidak boleh kosong',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (newName == userName.value) {
      Get.back(); // tutup dialog
      return;
    }

    final uid = _authService.uid;
    if (uid == null) return;

    isRenaming.value = true;
    try {
      await _firestoreService.updateUserProfile(uid, name: newName);
      // Update lokal langsung tanpa perlu refetch
      userName.value = newName;
      if (user.value != null) {
        user.value = user.value!.copyWith(name: newName);
      }
      Get.back(); // tutup dialog
      Get.snackbar(
        'Berhasil',
        'Nama berhasil diubah',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2B5BA6),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Tidak bisa mengubah nama, coba lagi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isRenaming.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    Get.offAllNamed('/login');
  }

  void goToSettings() => Get.toNamed('/setting');
  void goToBorderShop() => Get.toNamed('/border');
  void goToRiwayatKuis() => Get.toNamed('/history-kuis');
  void goToRiwayatMateri() => Get.toNamed('/history-materi');
  void goToTersimpan() => Get.toNamed('/tersimpan');
}

// ── Widget Dialog Rename (private, di file yang sama) ─────────────────────────
class _RenameDialog extends StatelessWidget {
  final ProfileController controller;
  const _RenameDialog({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Ubah Nama',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masukkan nama baru kamu:',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.renameController,
            autofocus: true,
            maxLength: 30,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Nama baru...',
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF2B5BA6),
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text('Batal', style: TextStyle(color: Colors.grey[600])),
        ),
        Obx(
          () => ElevatedButton(
            onPressed: controller.isRenaming.value
                ? null
                : controller.saveRename,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2B5BA6),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: controller.isRenaming.value
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Simpan'),
          ),
        ),
      ],
    );
  }
}
