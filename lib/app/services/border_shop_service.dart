import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../models/border_item_model.dart';
import '../models/user_model.dart';
import '../utils/reward_config.dart';
import 'auth_service.dart';
import 'firestore_service.dart';

class BorderShopService extends GetxService {
  final AuthService _authService = Get.find<AuthService>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  final RxInt coins = 0.obs;
  final RxString activeBorderId = 'basic_learner'.obs;
  final RxSet<String> ownedBorderIds = <String>{'basic_learner'}.obs;
  final RxBool isLoading = false.obs;
  Worker? _currentUserWorker;

  final List<BorderItemModel> _catalog = const [
    BorderItemModel(
      id: 'basic_learner',
      name: 'Basic Learner',
      assetPath: 'gambar/Border/border_basic_learner/screen.png',
      isOwned: true,
    ),
    BorderItemModel(
      id: 'quiz_explorer',
      name: 'Quiz Explorer',
      assetPath: 'gambar/Border/border_quiz_explorer/screen.png',
      price: 350,
    ),
    BorderItemModel(
      id: 'language_scholar',
      name: 'Language Scholar',
      assetPath: 'gambar/Border/border_language_scholar/screen.png',
      price: 500,
    ),
    BorderItemModel(
      id: 'nusantara_bronze',
      name: 'Nusantara Bronze',
      assetPath: 'gambar/Border/border_nusantara_bronze/screen.png',
      price: 2000,
    ),
    BorderItemModel(
      id: 'nusantara_silver',
      name: 'Nusantara Silver',
      assetPath: 'gambar/Border/border_nusantara_silver/screen.png',
      price: 150,
    ),
    BorderItemModel(
      id: 'nusantara_gold',
      name: 'Nusantara Gold',
      assetPath: 'gambar/Border/border_nusantara_gold/screen.png',
      price: 1000,
    ),
    BorderItemModel(
      id: 'java_badge',
      name: 'Java Badge',
      assetPath: 'gambar/Border/border_java_badge/screen.png',
      price: 2500,
    ),
    BorderItemModel(
      id: RewardConfig.top1BorderId,
      name: RewardConfig.top1BorderName,
      assetPath: RewardConfig.top1BorderAssetPath,
      price: 0,
      isLimited: true,
      source: 'leaderboard_reward',
    ),
    BorderItemModel(
      id: 'kalimantan_badge',
      name: 'Kalimantan Badge',
      assetPath: 'gambar/Border/border_kalimantan_badge/screen.png',
      price: 1500,
    ),
    BorderItemModel(
      id: 'papua_sulawesi',
      name: 'Papua & Sulawesi',
      assetPath: 'gambar/Border/border_sulawesi/screen.png',
      price: 750,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    _currentUserWorker = ever(_authService.currentUser, _syncFromUser);
    _syncFromUser(_authService.currentUser.value);
  }

  @override
  void onClose() {
    _currentUserWorker?.dispose();
    super.onClose();
  }

  List<BorderItemModel> get borders {
    return _catalog
        .map(
          (item) => item.copyWith(
            isOwned: ownedBorderIds.contains(item.id),
            isSelected: activeBorderId.value == item.id,
          ),
        )
        .toList(growable: false);
  }

  BorderItemModel get activeBorder {
    final allBorders = borders;
    return allBorders.firstWhere(
      (item) => item.id == activeBorderId.value,
      orElse: () => allBorders.first,
    );
  }

  String? assetPathForBorderId(String? borderId) {
    final id = borderId?.trim();
    if (id == null || id.isEmpty) return null;

    for (final item in _catalog) {
      if (item.id == id) return item.assetPath;
    }
    return null;
  }

  Future<void> loadUserState() async {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty) {
      coins.value = 0;
      activeBorderId.value = 'basic_learner';
      ownedBorderIds
        ..clear()
        ..add('basic_learner');
      ownedBorderIds.refresh();
      return;
    }

    isLoading.value = true;
    try {
      final user = await _firestoreService.getUser(uid);
      coins.value = user?.coins ?? 0;
      activeBorderId.value = user?.activeBorderId ?? 'basic_learner';
      ownedBorderIds
        ..clear()
        ..addAll(user?.ownedBorders ?? const ['basic_learner']);
      if (!ownedBorderIds.contains('basic_learner')) {
        ownedBorderIds.add('basic_learner');
      }
      ownedBorderIds.refresh();
    } catch (e) {
      debugPrint('Gagal load border user: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _syncFromUser(UserModel? user) {
    if (user == null) {
      coins.value = 0;
      activeBorderId.value = 'basic_learner';
      ownedBorderIds
        ..clear()
        ..add('basic_learner');
      ownedBorderIds.refresh();
      return;
    }

    coins.value = user.coins;
    activeBorderId.value = user.activeBorderId;
    ownedBorderIds
      ..clear()
      ..addAll(user.ownedBorders);
    if (!ownedBorderIds.contains('basic_learner')) {
      ownedBorderIds.add('basic_learner');
    }
    ownedBorderIds.refresh();
  }

  bool isOwned(BorderItemModel item) => ownedBorderIds.contains(item.id);

  bool canBuy(BorderItemModel item) {
    if (item.isLimited || isOwned(item) || item.price == null) return false;
    return coins.value >= item.price!;
  }

  Future<void> selectBorder(BorderItemModel item) async {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty || !isOwned(item)) return;

    await _firestoreService.selectBorder(uid: uid, borderId: item.id);
    activeBorderId.value = item.id;
  }

  Future<bool> redeemAndUse(BorderItemModel item) async {
    final uid = _authService.uid;
    if (uid == null || uid.isEmpty || !canBuy(item)) return false;

    await _firestoreService.buyBorder(
      uid: uid,
      borderId: item.id,
      price: item.price!,
    );
    coins.value -= item.price!;
    ownedBorderIds.add(item.id);
    ownedBorderIds.refresh();
    activeBorderId.value = item.id;
    return true;
  }
}
