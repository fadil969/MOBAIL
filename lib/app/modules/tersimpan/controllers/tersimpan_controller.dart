import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';

class TersimpanController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthService _authService = Get.find<AuthService>();

  final RxList<Map<String, dynamic>> tersimpanList =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();

    // BUG FIX: Bedakan antara login dan logout di dalam ever().
    // Versi lama memanggil loadTersimpan() di semua perubahan auth state,
    // sehingga saat logout (user == null) query tetap dijalankan dengan uid
    // null — hasilnya list tidak dibersihkan dan data akun A terbawa ke akun B.
    ever(_authService.firebaseUser, (user) {
      if (user == null) {
        // Logout: wajib clear agar data akun lama tidak terbawa
        tersimpanList.clear();
        debugPrint('TERSIMPAN: user logout, list dibersihkan');
      } else {
        // Login / ganti akun: reload data milik user baru
        loadTersimpan();
      }
    });

    // Load sekarang juga kalau uid sudah tersedia saat controller dibuat
    loadTersimpan();
  }

  Future<void> loadTersimpan() async {
    final uid = _authService.uid;

    // uid null atau kosong → clear list, jangan query Firestore
    if (uid == null || uid.isEmpty) {
      tersimpanList.clear();
      return;
    }

    isLoading.value = true;
    try {
      final list = await _firestoreService.getTersimpan(uid);
      tersimpanList.assignAll(list);
      debugPrint('TERSIMPAN_COUNT: ${list.length}');
    } catch (e, stackTrace) {
      debugPrint('[TersimpanController] gagal loadTersimpan: $e');
      debugPrint('[TersimpanController] stackTrace: $stackTrace');
    } finally {
      isLoading.value = false;
    }
  }

  void upsertLocal(Map<String, dynamic> item) {
    final materiId = item['materiId'] ?? item['bahasa'];
    if (materiId == null) return;

    tersimpanList.removeWhere(
      (saved) => saved['materiId'] == materiId || saved['bahasa'] == materiId,
    );
    tersimpanList.insert(0, item);
    debugPrint('TERSIMPAN_LOCAL_UPSERT: materiId=$materiId');
  }

  Future<void> removeTersimpan(String bahasa) async {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty) return;

    await _firestoreService.unsaveMateri(uid, bahasa);
    tersimpanList.removeWhere(
      (item) => item['bahasa'] == bahasa || item['materiId'] == bahasa,
    );
  }
}
