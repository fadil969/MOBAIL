import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';
import '../../history_kuis/controllers/history_kuis_controller.dart';

class SetelahKuisController extends GetxController {
  late final int score;
  late final int totalQuestions;
  late final int correctAnswers;
  late final String languageName;
  late final String islandName;
  late final int level;
  late int rewardCoins;
  late bool nextLevelUnlocked;
  late int? unlockedLevel;
  late String? resultId;
  late String? attemptId;
  Future<void>? _saveFuture;

  final AuthService _authService = Get.find<AuthService>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final RxBool isCheckingNextLevel = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    score = args['score'] ?? 0;
    totalQuestions = args['totalQuestions'] ?? 0;
    correctAnswers = args['correctAnswers'] ?? 0;
    languageName = args['languageName'] ?? '';
    islandName = args['islandName'] ?? '';
    level = args['level'] ?? 1;
    resultId = args['resultId'] as String?;
    attemptId = args['attemptId'] as String?;
    rewardCoins = args['rewardCoins'] ?? 0;
    nextLevelUnlocked = args['nextLevelUnlocked'] ?? false;
    unlockedLevel = args['unlockedLevel'];
    _saveFuture = _ensureKuisResultSaved();
  }

  Future<void> _ensureKuisResultSaved() async {
    if (resultId != null && resultId!.isNotEmpty) return;

    final uid = _authService.uid;
    if (uid == null || uid.isEmpty) {
      debugPrint('SETELAH_KUIS_SAVE_SKIPPED: user belum login');
      return;
    }

    try {
      final summary = await _firestoreService.completeKuisResult(
        uid: uid,
        userName: _authService.currentUser.value?.name ?? 'Pengguna',
        bahasa: languageName,
        islandName: islandName,
        score: score,
        totalQuestions: totalQuestions,
        correctAnswers: correctAnswers,
        level: level,
        attemptId: attemptId,
      );
      resultId = summary.resultId;
      rewardCoins = summary.rewardCoins;
      nextLevelUnlocked = summary.nextLevelUnlocked;
      unlockedLevel = summary.unlockedLevel;
      if (Get.isRegistered<HistoryKuisController>()) {
        await Get.find<HistoryKuisController>().loadHistory();
      }
      debugPrint('SETELAH_KUIS_SAVE_SUCCESS: resultId=$resultId');
    } catch (e, stackTrace) {
      debugPrint('SETELAH_KUIS_SAVE_ERROR: $e');
      debugPrint('SETELAH_KUIS_SAVE_STACKTRACE: $stackTrace');
    }
  }

  double get percentage =>
      totalQuestions == 0 ? 0 : (correctAnswers / totalQuestions) * 100;

  // BUGFIX: scorePercentage dihitung dari score / maxScore (maxScore = totalQuestions * 10)
  double get scorePercentage {
    final maxScore = totalQuestions * 10; // tiap soal 10 poin
    if (maxScore == 0) return 0;
    return (score / maxScore).clamp(0.0, 1.0);
  }

  String get scoreLabel {
    if (percentage >= 80) return 'Luar Biasa! ';
    if (percentage >= 60) return 'Bagus! ';
    if (percentage >= 40) return 'Cukup Baik ';
    return 'NT YAH';
  }

  String get grade => scoreLabel;

  bool get hasCoinReward => rewardCoins > 0;
  bool get hasLevelUnlock => nextLevelUnlocked && unlockedLevel != null;

  Future<void> lanjutLevelBerikutnya() async {
    if (isCheckingNextLevel.value) return;
    isCheckingNextLevel.value = true;

    try {
      await _saveFuture;

      final uid = _authService.uid;
      if (uid == null || uid.isEmpty) {
        _showNextLevelMessage('Level selanjutnya masih terkunci.');
        return;
      }

      final nextLevel = level + 1;
      final progress = await _firestoreService.getQuizLevelProgress(
        uid,
        languageName,
      );
      if (!progress.unlockedLevels.contains(nextLevel)) {
        _showNextLevelMessage('Level selanjutnya masih terkunci.');
        return;
      }

      final soal = await _firestoreService.getSoalByBahasa(
        languageName,
        level: nextLevel,
      );
      if (soal.isEmpty) {
        _showNextLevelMessage('Soal level selanjutnya belum tersedia.');
        return;
      }

      Get.offNamed(
        '/isi-kuis',
        arguments: {
          'languageName': languageName,
          'islandName': islandName,
          'level': nextLevel,
        },
      );
    } catch (e, stackTrace) {
      debugPrint('LANJUT_LEVEL_BERIKUTNYA_ERROR: $e');
      debugPrint('LANJUT_LEVEL_BERIKUTNYA_STACKTRACE: $stackTrace');
      _showNextLevelMessage('Level selanjutnya belum bisa dibuka.');
    } finally {
      isCheckingNextLevel.value = false;
    }
  }

  Future<void> ulangiKuis() async {
    Get.offNamed(
      '/isi-kuis',
      arguments: {
        'languageName': languageName,
        'islandName': islandName,
        'level': level,
      },
    );
  }

  void tryAgain() => ulangiKuis();

  void _showNextLevelMessage(String message) {
    Get.snackbar(
      'Level Selanjutnya',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF2B5BA6),
      colorText: Colors.white,
    );
  }

  // BUGFIX: Gunakan Get.offAllNamed dengan try-catch agar tidak crash
  // jika ada controller yang belum terinisialisasi saat kembali ke home
  void kembaliKeHome() {
    try {
      Get.offAllNamed('/home');
    } catch (e) {
      // Fallback: paksa navigasi ke home meskipun ada error
      Get.until((route) => route.settings.name == '/home');
    }
  }

  void goHome() => kembaliKeHome();
}
