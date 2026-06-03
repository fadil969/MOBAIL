import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/reward_config.dart';
import '../../../widgets/bordered_avatar.dart';
import '../controllers/leaderboard_controller.dart';

class LeaderboardView extends GetView<LeaderboardController> {
  const LeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const SizedBox(height: 40),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset('gambar/icon/liderbod.png'),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Peringkat Tebak Bahasa',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Selamat! Kamu telah menyelesaikan\npermainan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Papan Peringkat',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _showTop1RewardInfo(context),
                      icon: const Icon(Icons.info_outline),
                      color: const Color(0xFF2B5BA6),
                      tooltip: 'Info hadiah Top 1',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.rankings.isEmpty) {
                    return Text(
                      'Belum ada data leaderboard.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    );
                  }

                  final top1Status = controller.top1RewardStatus.value;
                  final isClaimingTop1 = controller.isClaimingTop1Reward.value;

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.rankings.length,
                    itemBuilder: (context, index) {
                      final entry = controller.rankings[index];
                      final photoUrl = (entry['photoUrl'] as String?)?.trim();
                      final borderAssetPath = controller.borderAssetPathFor(
                        entry,
                      );
                      final name =
                          entry['nickname'] ??
                          entry['name'] ??
                          entry['userName'] ??
                          'Pengguna';
                      final showTop1RewardStatus =
                          index == 0 &&
                          controller.isCurrentUser(entry) &&
                          top1Status?.isTop1 == true;
                      final showTop1ClaimButton =
                          showTop1RewardStatus &&
                          top1Status?.canClaim == true &&
                          top1Status?.alreadyClaimed != true;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                            color: controller.isCurrentUser(entry)
                                ? const Color(0xFFEAF1FB)
                                : Colors.white,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  child: Text(
                                    '${index + 1}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                BorderedAvatar(
                                  borderAssetPath: borderAssetPath,
                                  photoUrl: photoUrl,
                                  size: 58,
                                  avatarSize: 42,
                                  iconSize: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '$name',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Skor : ${entry['score'] ?? 0}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (showTop1RewardStatus) ...[
                                  const SizedBox(width: 10),
                                  showTop1ClaimButton
                                      ? ElevatedButton(
                                          onPressed: isClaimingTop1
                                              ? null
                                              : controller.claimTop1Reward,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF2B5BA6,
                                            ),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 8,
                                            ),
                                            minimumSize: const Size(0, 32),
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: isClaimingTop1
                                              ? const SizedBox(
                                                  width: 14,
                                                  height: 14,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                      ),
                                                )
                                              : const Text(
                                                  'Klaim Hadiah',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                        )
                                      : SizedBox(
                                          width: 104,
                                          child: Text(
                                            controller.top1RewardText,
                                            maxLines: 2,
                                            textAlign: TextAlign.right,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF2B5BA6),
                                            ),
                                          ),
                                        ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTop1RewardInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            'Hadiah Top 1',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B5BA6),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Naik ke Top 1 untuk membuka hadiah leaderboard.',
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Image.asset(
                    'gambar/icon/coin.png',
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${RewardConfig.top1RewardCoins} koin + border Limited',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2B5BA6),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}
