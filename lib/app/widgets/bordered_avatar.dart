import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../utils/app_color.dart';

class BorderedAvatar extends StatelessWidget {
  final String? borderAssetPath;
  final String? photoUrl;
  final Uint8List? imageBytes;
  final double size;
  final double avatarSize;
  final double iconSize;

  const BorderedAvatar({
    super.key,
    this.borderAssetPath,
    this.photoUrl,
    this.imageBytes,
    this.size = 132,
    this.avatarSize = 88,
    this.iconSize = 46,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (borderAssetPath != null && borderAssetPath!.isNotEmpty)
            Positioned.fill(
              child: Image.asset(
                borderAssetPath!,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.avatarBackground,
              border: Border.all(color: AppColors.profileBorder, width: 2.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: _buildAvatarContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarContent() {
    final trimmedPhotoUrl = photoUrl?.trim();

    if (imageBytes != null) {
      return Image.memory(
        imageBytes!,
        width: avatarSize,
        height: avatarSize,
        fit: BoxFit.cover,
      );
    }

    if (trimmedPhotoUrl != null && trimmedPhotoUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: trimmedPhotoUrl,
        width: avatarSize,
        height: avatarSize,
        fit: BoxFit.cover,
        placeholder: (context, url) => _buildDefaultAvatar(),
        errorWidget: (context, url, error) => _buildDefaultAvatar(),
      );
    }

    return _buildDefaultAvatar();
  }

  Widget _buildDefaultAvatar() {
    return Icon(Icons.person, size: iconSize, color: AppColors.profileBorder);
  }
}
