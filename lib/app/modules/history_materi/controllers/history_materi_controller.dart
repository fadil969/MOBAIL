import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../models/history_materi_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';

class HistoryMateriController extends GetxController {
  static HistoryMateriController get to => Get.find();

  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthService _authService = Get.find<AuthService>();

  final RxList<MateriHistoryModel> history = <MateriHistoryModel>[].obs;
  final RxBool isLoading = false.obs;
  StreamSubscription<List<MateriHistoryModel>>? _historySubscription;

  @override
  void onInit() {
    super.onInit();
    ever(_authService.firebaseUser, (_) {
      history.clear();
      _listenHistory();
    });
    _listenHistory();
  }

  Future<void> loadHistory() async {
    _listenHistory();
  }

  void _listenHistory() {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty) {
      _historySubscription?.cancel();
      history.clear();
      return;
    }

    isLoading.value = true;
    _historySubscription?.cancel();
    _historySubscription = _firestoreService.historyMateriStream(uid).listen(
      (list) {
        history.assignAll(list);
        isLoading.value = false;
      },
      onError: (Object e, StackTrace stackTrace) {
        debugPrint('HISTORY_MATERI_LOAD_ERROR: $e');
        debugPrint('HISTORY_MATERI_LOAD_STACKTRACE: $stackTrace');
        history.clear();
        isLoading.value = false;
      },
    );
  }

  /// Dipanggil dari IsiMateriController saat user membuka materi
  Future<void> addHistory(
    String bahasa,
    String name,
    String description,
    String image,
    String imageUrl, {
    String materiId = '',
  }) async {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty || bahasa.isEmpty) return;

    final item = MateriHistoryModel(
      materiId: materiId,
      bahasa: bahasa,
      name: name,
      description: description,
      image: image,
      imageUrl: imageUrl,
    );

    try {
      await _firestoreService.addHistoryMateri(uid, item);
      final existingIndex = history.indexWhere(
        (h) => h.materiId == materiId || h.bahasa == bahasa,
      );
      if (existingIndex != -1) history.removeAt(existingIndex);
      history.insert(0, item);
    } catch (e, stackTrace) {
      debugPrint('HISTORY_MATERI_SAVE_ERROR: $e');
      debugPrint('HISTORY_MATERI_SAVE_STACKTRACE: $stackTrace');
    }
  }

  void clearHistory() => history.clear();

  int get totalMateriRead => history.length;

  @override
  void onClose() {
    _historySubscription?.cancel();
    super.onClose();
  }
}
