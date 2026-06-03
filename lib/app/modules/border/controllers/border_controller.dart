import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../models/border_item_model.dart';
import '../../../services/border_shop_service.dart';

class BorderController extends GetxController {
  final BorderShopService _borderShopService = Get.find<BorderShopService>();
  final NumberFormat _coinFormat = NumberFormat.decimalPattern('en_US');

  int get coins => _borderShopService.coins.value;
  String get formattedCoins => _coinFormat.format(coins);
  List<BorderItemModel> get borders => _borderShopService.borders;
  BorderItemModel get activeBorder => _borderShopService.activeBorder;

  String formatCoins(int value) => _coinFormat.format(value);

  String statusText(BorderItemModel item) {
    if (item.isLimited && !item.isOwned) return 'Limited / Reward Top 1';
    if (item.isOwned) return 'Dimiliki';
    return '${formatCoins(item.price ?? 0)} Koin';
  }

  String buttonText(BorderItemModel item) {
    if (item.isSelected) return 'Digunakan';
    if (item.isLimited && !item.isOwned) return 'Reward Top 1';
    if (item.isOwned) return 'Gunakan';
    if (!_borderShopService.canBuy(item)) return 'Koin Kurang';
    return 'Beli & Gunakan';
  }

  bool isActionEnabled(BorderItemModel item) {
    if (item.isSelected) return false;
    if (item.isLimited && !item.isOwned) return false;
    if (item.isOwned) return true;
    return _borderShopService.canBuy(item);
  }

  Future<void> handleBorderAction(BorderItemModel item) async {
    try {
      if (item.isOwned) {
        await _borderShopService.selectBorder(item);
        Get.snackbar(
          'Border digunakan',
          '${item.name} sekarang aktif.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF2B5BA6),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        return;
      }

      final success = await _borderShopService.redeemAndUse(item);
      if (!success) return;

      Get.snackbar(
        'Border digunakan',
        '${item.name} berhasil dibeli dan digunakan.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2B5BA6),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void showHelp() {
    Get.snackbar(
      'Tukar Border',
      'Tukar border dengan koin, lalu border aktif akan tampil di profil.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF2B5BA6),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}
