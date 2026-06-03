import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../models/materi_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';
import '../../history_materi/controllers/history_materi_controller.dart';
import '../../tersimpan/controllers/tersimpan_controller.dart';

class IsiMateriController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthService _authService = Get.find<AuthService>();

  late final String bahasa;
  late final String name;
  late final String description;
  late final String image;
  late final String imageUrl;

  final Rxn<MateriModel> materi = Rxn<MateriModel>();
  final RxBool isLoading = true.obs;
  final RxBool isFavorite = false.obs;
  final RxBool isTogglingFavorite = false.obs;
  StreamSubscription<MateriModel?>? _materiSubscription;
  bool _historyRecorded = false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    bahasa = (args['bahasa'] ?? args['materiId'] ?? args['id'] ?? '')
        .toString();
    name = (args['name'] ?? args['title'] ?? '').toString();
    description = (args['description'] ?? '').toString();
    image = (args['image'] ?? args['thumbnail'] ?? '').toString();
    imageUrl = (args['imageUrl'] ?? '').toString();

    _listenMateri();
    _checkIfSaved();
  }

  void _listenMateri() {
    isLoading.value = true;
    if (bahasa.isEmpty) {
      materi.value = null;
      isLoading.value = false;
      return;
    }

    _materiSubscription?.cancel();
    _materiSubscription = _firestoreService.materiByBahasaStream(bahasa).listen(
      (data) {
        materi.value = data;
        isLoading.value = false;
        if (data != null && !_historyRecorded) {
          _historyRecorded = true;
          _recordHistory(data);
        }
      },
      onError: (Object e) {
        debugPrint('Gagal load materi realtime: $e');
        isLoading.value = false;
      },
    );
  }

  @override
  void onClose() {
    _materiSubscription?.cancel();
    super.onClose();
  }

  Future<void> _checkIfSaved() async {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty) {
      isFavorite.value = false;
      return;
    }
    try {
      isFavorite.value = await _firestoreService.isMateriSaved(uid, bahasa);
    } catch (e) {
      debugPrint('Gagal cek status tersimpan: $e');
      isFavorite.value = false;
    }
  }

  Future<void> _recordHistory(MateriModel item) async {
    try {
      final historyController = Get.find<HistoryMateriController>();
      await historyController.addHistory(
        item.bahasa,
        item.name,
        item.description,
        item.image,
        item.imageUrl,
        materiId: item.id,
      );
    } catch (e, stackTrace) {
      debugPrint('Gagal catat history materi: $e');
      debugPrint('Gagal catat history materi stackTrace: $stackTrace');
    }
  }

  Future<void> toggleFavorite(BuildContext context) async {
    final uid = _authService.uid;

    if (uid == null || uid.isEmpty) {
      Get.snackbar(
        'Perlu Login',
        'Silakan login untuk menyimpan materi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2B5BA6),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        mainButton: TextButton(
          onPressed: () => Get.toNamed('/login'),
          child: const Text('Login', style: TextStyle(color: Colors.white)),
        ),
      );
      return;
    }

    if (bahasa.isEmpty) {
      Get.snackbar(
        'Error',
        'Data materi tidak lengkap, tidak bisa disimpan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (isTogglingFavorite.value) return;
    isTogglingFavorite.value = true;

    final previousState = isFavorite.value;
    // Optimistic update — UI langsung berubah sebelum menunggu Firestore
    isFavorite.value = !previousState;

    // BUG FIX: debug print saat toggle dimulai
    debugPrint(
      'TOGGLE_SAVE_MATERI: uid=$uid bahasa=$bahasa aksi=${previousState ? "unsave" : "save"}',
    );

    Map<String, dynamic>? savedMateri;
    try {
      if (previousState) {
        // Sebelumnya tersimpan → hapus
        await _firestoreService.unsaveMateri(uid, bahasa);
        debugPrint('UNSAVE_MATERI_SUCCESS: uid=$uid bahasa=$bahasa');
        Get.snackbar(
          'Dihapus',
          'Materi dihapus dari tersimpan',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 1),
        );
      } else {
        // Sebelumnya belum tersimpan → simpan
        savedMateri = await _firestoreService.saveMateri(uid, bahasa, {
          'materiId': bahasa,
          'title': name,
          'name': name,
          'description': description,
          'image': image,
          'imageUrl': materi.value?.imageUrl.isNotEmpty == true
              ? materi.value!.imageUrl
              : imageUrl,
        });
        debugPrint('SAVE_MATERI_SUCCESS: uid=$uid bahasa=$bahasa');
        Get.snackbar(
          'Tersimpan',
          'Materi berhasil disimpan',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF2B5BA6),
          colorText: Colors.white,
          duration: const Duration(seconds: 1),
        );
      }

      // Refresh TersimpanController agar halaman Tersimpan langsung update
      // tanpa perlu navigasi ulang
      try {
        final tersimpanController = Get.find<TersimpanController>();
        if (previousState) {
          tersimpanController.tersimpanList.removeWhere(
            (item) => item['bahasa'] == bahasa || item['materiId'] == bahasa,
          );
        } else if (savedMateri != null) {
          tersimpanController.upsertLocal(savedMateri);
        }
        if (previousState) {
          await tersimpanController.loadTersimpan();
        }
      } catch (e) {
        debugPrint('TersimpanController tidak ditemukan, skip refresh: $e');
      }
    } catch (e, stackTrace) {
      // Firestore gagal → rollback optimistic update
      isFavorite.value = previousState;
      debugPrint('TOGGLE_SAVE_MATERI_ERROR: $e');
      debugPrint('TOGGLE_SAVE_MATERI_STACKTRACE: $stackTrace');
      Get.snackbar(
        'Error',
        'Gagal menyimpan materi, coba lagi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isTogglingFavorite.value = false;
    }
  }

  void goBack() => Get.back();
}
