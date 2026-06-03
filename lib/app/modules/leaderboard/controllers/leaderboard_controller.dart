import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../services/border_shop_service.dart';
import '../../../services/firestore_service.dart';
import '../../../utils/reward_config.dart';

class LeaderboardController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthService _authService = Get.find<AuthService>();
  final BorderShopService _borderShopService = Get.find<BorderShopService>();

  final RxList<Map<String, dynamic>> rankings = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isClaimingTop1Reward = false.obs;
  final Rxn<Top1RewardStatus> top1RewardStatus = Rxn<Top1RewardStatus>();
  StreamSubscription<List<Map<String, dynamic>>>? _leaderboardSubscription;

  String? get currentUid => _authService.uid;
  bool get isCurrentUserTop1 =>
      rankings.isNotEmpty && rankings.first['uid'] == currentUid;

  @override
  void onInit() {
    super.onInit();
    _listenLeaderboard();
  }

  void _listenLeaderboard() {
    _leaderboardSubscription?.cancel();
    _leaderboardSubscription = _firestoreService
        .leaderboardStream(limit: 20)
        .listen(
          (list) {
            rankings.assignAll(list);
            isLoading.value = false;
            debugPrint('LEADERBOARD_STREAM_COUNT: ${list.length}');
            loadTop1RewardStatus();
          },
          onError: (Object e) {
            debugPrint('UPDATE_LEADERBOARD_ERROR: $e');
            isLoading.value = false;
          },
        );
  }

  /// Cek apakah entry ini milik user yang sedang login
  bool isCurrentUser(Map<String, dynamic> entry) {
    return entry['uid'] == currentUid;
  }

  String? borderAssetPathFor(Map<String, dynamic> entry) {
    return _borderShopService.assetPathForBorderId(
      entry['activeBorderId'] as String?,
    );
  }

  Future<void> loadTop1RewardStatus() async {
    final uid = currentUid;
    if (uid == null || uid.isEmpty) {
      top1RewardStatus.value = null;
      return;
    }

    try {
      top1RewardStatus.value = await _firestoreService.getTop1RewardStatus(uid);
    } catch (e) {
      debugPrint('Gagal load status reward Top 1: $e');
    }
  }

  String get top1RewardText {
    final status = top1RewardStatus.value;
    if (status == null || !status.isTop1) {
      return 'Naik ke Top 1 untuk membuka hadiah leaderboard.';
    }
    if (status.alreadyClaimed) return 'Hadiah Top 1 sudah diklaim.';
    if (status.canClaim) return 'Hadiah Top 1 sudah bisa diklaim.';
    return 'Belum bisa diklaim.';
  }

  String get top1RewardDetail {
    final status = top1RewardStatus.value;
    if (status == null || !status.isTop1 || status.canClaim) {
      return '${RewardConfig.top1RewardCoins} koin + border Limited';
    }
    return '${RewardConfig.top1RewardCoins} koin + border Limited';
  }

  Future<bool> claimTop1Reward() async {
    final uid = currentUid;
    final status = top1RewardStatus.value;
    if (uid == null || status == null || !status.canClaim) return false;

    isClaimingTop1Reward.value = true;
    try {
      await _firestoreService.claimTop1Reward(uid);
      await _borderShopService.loadUserState();
      await loadTop1RewardStatus();
      Get.snackbar(
        'Berhasil',
        'Hadiah Top 1 berhasil diklaim.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2B5BA6),
        colorText: Colors.white,
      );
      return true;
    } catch (e) {
      debugPrint('UPDATE_LEADERBOARD_ERROR: claimTop1Reward $e');
      Get.snackbar(
        'Gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isClaimingTop1Reward.value = false;
    }
  }

  @override
  void onClose() {
    _leaderboardSubscription?.cancel();
    super.onClose();
  }
}
