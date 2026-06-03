import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/soal_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/border_shop_service.dart';
import '../../../services/firestore_service.dart';
import '../../history_kuis/controllers/history_kuis_controller.dart';

class IsiKuisController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  late final String languageName;
  late final String islandName;
  late final int level;
  late final String attemptId;

  final RxInt currentQuestion = 0.obs;
  final RxInt score = 0.obs;
  final RxInt correctAnswers = 0.obs;
  final RxnString selectedAnswer = RxnString(null);
  final RxList<SoalModel> questions = <SoalModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isFinishing = false.obs;
  StreamSubscription<List<SoalModel>>? _soalSubscription;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    languageName = args['languageName'] ?? 'Kuis';
    islandName = args['islandName'] ?? '';
    level = args['level'] ?? 1;
    attemptId =
        args['attemptId'] ??
        DateTime.now().microsecondsSinceEpoch.toString();
    _listenSoal();
  }

  Future<void> _listenSoal() async {
    isLoading.value = true;
    try {
      await _soalSubscription?.cancel();
      _soalSubscription = _firestoreService
          .soalByBahasaStream(languageName, level: level)
          .listen(
            (soalList) {
              questions.assignAll(soalList);
              if (questions.isEmpty) {
                currentQuestion.value = 0;
              } else if (currentQuestion.value >= questions.length) {
                currentQuestion.value = questions.length - 1;
              }
              isLoading.value = false;
            },
            onError: (Object e, StackTrace stackTrace) {
              debugPrint('LOAD_SOAL_KUIS_STREAM_ERROR: $e');
              debugPrint('LOAD_SOAL_KUIS_STREAM_STACKTRACE: $stackTrace');
              questions.clear();
              isLoading.value = false;
            },
          );
    } catch (e, stackTrace) {
      debugPrint('LOAD_SOAL_KUIS_ERROR: $e');
      debugPrint('LOAD_SOAL_KUIS_STACKTRACE: $stackTrace');
      questions.clear();
      isLoading.value = false;
    }
  }

  void _nextQuestion() {
    if (currentQuestion.value < questions.length - 1) {
      currentQuestion.value++;
      selectedAnswer.value = null;
    } else {
      _finishQuiz();
    }
  }

  void checkAnswer(String answer) {
    if (selectedAnswer.value != null) return;
    selectedAnswer.value = answer;

    if (answer == _resolvedCorrectAnswer(currentQuestionData)) {
      score.value += currentQuestionData.point;
      correctAnswers.value++;
    }

    Future.delayed(const Duration(milliseconds: 600), _nextQuestion);
  }

  Future<void> _finishQuiz() async {
    if (isFinishing.value) return;
    isFinishing.value = true;

    final uid = _authService.uid;
    final userName = _authService.currentUser.value?.name ?? 'Pengguna';
    QuizCompletionSummary? completionSummary;

    if (uid != null) {
      try {
        completionSummary = await _firestoreService.completeKuisResult(
          uid: uid,
          userName: userName,
          bahasa: languageName,
          islandName: islandName,
          score: score.value,
          totalQuestions: questions.length,
          correctAnswers: correctAnswers.value,
          level: level,
          attemptId: attemptId,
        );
        if (Get.isRegistered<BorderShopService>()) {
          await Get.find<BorderShopService>().loadUserState();
        }
        if (Get.isRegistered<HistoryKuisController>()) {
          await Get.find<HistoryKuisController>().loadHistory();
        }
      } catch (e, stackTrace) {
        debugPrint('Gagal simpan hasil kuis: $e');
        debugPrint('Gagal simpan hasil kuis stackTrace: $stackTrace');
      }
    }

    Get.offNamed(
      '/setelah-kuis',
      arguments: {
        'score': score.value,
        'totalQuestions': questions.length,
        'correctAnswers': correctAnswers.value,
        'languageName': languageName,
        'islandName': islandName,
        'level': level,
        'resultId': completionSummary?.resultId,
        'rewardCoins': completionSummary?.rewardCoins ?? 0,
        'attemptId': attemptId,
        'nextLevelUnlocked': completionSummary?.nextLevelUnlocked ?? false,
        'unlockedLevel': completionSummary?.unlockedLevel,
      },
    );
  }

  SoalModel get currentQuestionData => questions[currentQuestion.value];

  double get progress =>
      questions.isEmpty ? 0 : (currentQuestion.value + 1) / questions.length;

  void goBack() => Get.back();

  Color getButtonColor(String option) {
    final sel = selectedAnswer.value;
    if (sel == null) return const Color(0xFFB8D4F1);
    final correctAnswer = _resolvedCorrectAnswer(currentQuestionData);
    if (option == sel) {
      return option == correctAnswer
          ? Colors.green.shade300
          : Colors.red.shade300;
    }
    if (option == correctAnswer) {
      return Colors.green.shade200;
    }
    return const Color(0xFFB8D4F1);
  }

  String _resolvedCorrectAnswer(SoalModel question) {
    final key = question.correctAnswer.trim().toUpperCase();
    final index = const {'A': 0, 'B': 1, 'C': 2, 'D': 3}[key];
    if (index != null && index < question.options.length) {
      return question.options[index];
    }
    return question.correctAnswer;
  }

  @override
  void onClose() {
    _soalSubscription?.cancel();
    super.onClose();
  }
}
