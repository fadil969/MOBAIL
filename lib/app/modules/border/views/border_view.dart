import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/border_item_model.dart';
import '../../../utils/app_color.dart';
import '../../../widgets/bordered_avatar.dart';
import '../controllers/border_controller.dart';

class BorderView extends GetView<BorderController> {
  const BorderView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.black,
            size: 20,
          ),
        ),
        title: const Text(
          'Tukar Border',
          style: TextStyle(
            color: AppColors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: controller.showHelp,
            icon: const Icon(Icons.info_outline, color: AppColors.primaryDark),
          ),
        ],
      ),
      body: Obx(
        () => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CoinCard(controller: controller),
                    const SizedBox(height: 16),
                    _PreviewCard(controller: controller),
                    const SizedBox(height: 22),
                    const Text(
                      'PILIH BORDER',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _BorderCard(
                    item: controller.borders[index],
                    controller: controller,
                  ),
                  childCount: controller.borders.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoinCard extends StatelessWidget {
  final BorderController controller;

  const _CoinCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.greyBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: Image.asset(
              'gambar/icon/coin.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Koin Kamu',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.greySubtitle,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  controller.formattedCoins,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final BorderController controller;

  const _PreviewCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final activeBorder = controller.activeBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PREVIEW TAMPILAN',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.greyBorder),
          ),
          child: Column(
            children: [
              BorderedAvatar(
                borderAssetPath: activeBorder.assetPath,
                size: 132,
                avatarSize: 100,
                iconSize: 50,
              ),
              const SizedBox(height: 14),
              Text(
                activeBorder.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Sedang digunakan',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BorderCard extends StatelessWidget {
  final BorderItemModel item;
  final BorderController controller;

  const _BorderCard({required this.item, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isEnabled = controller.isActionEnabled(item);
    final isActive = item.isSelected;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppColors.primaryDark : AppColors.greyBorder,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Center(
                  child: Image.asset(
                    item.assetPath,
                    width: 82,
                    height: 82,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.greyHint,
                      size: 36,
                    ),
                  ),
                ),
                if (item.isLimited)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0D2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'LIMITED',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFC27A00),
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            controller.statusText(item),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: item.isLimited
                  ? const Color(0xFFC27A00)
                  : item.isOwned
                  ? AppColors.primaryDark
                  : AppColors.greySubtitle,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ElevatedButton(
              onPressed: isEnabled
                  ? () => controller.handleBorderAction(item)
                  : null,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: isActive
                    ? const Color(0xFFEAF1FB)
                    : AppColors.primaryDark,
                foregroundColor: isActive
                    ? AppColors.primaryDark
                    : AppColors.white,
                disabledBackgroundColor: AppColors.greyLight,
                disabledForegroundColor: AppColors.greySubtitle,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  controller.buttonText(item),
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
