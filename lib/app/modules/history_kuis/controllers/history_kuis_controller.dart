import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../models/kuis_result_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';

class HistoryKuisController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthService _authService = Get.find<AuthService>();

  final RxList<KuisResultModel> history = <KuisResultModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Reload history setiap kali auth state berubah (login/logout/ganti akun)
    ever(_authService.firebaseUser, (_) {
      history.clear();
      loadHistory();
    });
    loadHistory();
  }

  /// BUG FIX: onReady() dipanggil setiap kali halaman ditampilkan ke layar.
  /// Karena controller ini permanent: true, onInit() hanya jalan sekali.
  /// Akibatnya setelah user selesai kuis dan kembali ke halaman history,
  /// data baru tidak muncul karena loadHistory() tidak dipanggil ulang.
  /// Dengan onReady(), halaman history selalu fresh setiap kali dibuka.
  @override
  void onReady() {
    super.onReady();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty) {
      history.clear();
      return;
    }

    isLoading.value = true;
    try {
      final list = await _firestoreService.getKuisHistory(uid);
      history.assignAll(list);
      debugPrint('HISTORY_KUIS_COUNT: ${list.length}');
    } catch (e, stackTrace) {
      debugPrint('HISTORY_KUIS_LOAD_ERROR: $e');
      debugPrint('HISTORY_KUIS_LOAD_STACKTRACE: $stackTrace');
      history.clear();
    } finally {
      isLoading.value = false;
    }
  }

  int get totalQuizCompleted => history.length;
  RxList<KuisResultModel> get quizHistory => history;

  int get totalScore => history.fold(0, (sum, item) => sum + item.score);
  double get averageScore =>
      history.isEmpty ? 0 : totalScore / history.length;
}
