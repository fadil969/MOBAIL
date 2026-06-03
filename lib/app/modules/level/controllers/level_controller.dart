import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';

class LevelController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  late final String languageName;
  late final String islandName;

  final RxList<int> unlockedLevels = <int>[1].obs;
  final RxInt visibleLevel = 2.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    languageName = args['languageName'] ?? 'Bahasa Daerah';
    islandName = args['islandName'] ?? '';
    loadUnlockedLevels();
  }

  bool isLevelUnlocked(int level) => unlockedLevels.contains(level);

  Future<void> loadUnlockedLevels() async {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty) {
      unlockedLevels.assignAll([1]);
      visibleLevel.value = 2;
      return;
    }

    isLoading.value = true;
    try {
      final progress = await _firestoreService.getQuizLevelProgress(
        uid,
        languageName,
      );
      unlockedLevels.assignAll(progress.unlockedLevels);
      visibleLevel.value = progress.visibleLevel;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> goToKuis(int level) async {
    if (!isLevelUnlocked(level)) return;
    Get.toNamed(
      '/isi-kuis',
      arguments: {
        'languageName': languageName,
        'islandName': islandName,
        'level': level,
      },
    );
  }

  void goBack() => Get.back();
}
