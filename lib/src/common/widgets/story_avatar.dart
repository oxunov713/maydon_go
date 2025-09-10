import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../style/app_colors.dart';

Widget buildStoryAvatar({
  required bool hasSeenStory,
  required String? imageUrl,
  required String? fullName,
}) {
  return Container(
    width: 70,
    height: 70,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: hasSeenStory
          ? const LinearGradient(
              colors: [Colors.grey, Colors.grey], // Ko‘rilgan story border
            )
          : const LinearGradient(
              colors: [AppColors.green, AppColors.green2],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(3), // Border qalinligi
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white, // Ichki qism orqa fon
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(2), // Ichki bo‘sh joy
          child: CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.white,
            backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                ? CachedNetworkImageProvider(imageUrl)
                : null,
            child: (imageUrl == null || imageUrl.isEmpty)
                ? ClipOval(
                    child: Icon(
                      Icons.person,
                      color: AppColors.secondary,
                    ),
                  )
                : null,
          ),
        ),
      ),
    ),
  );
}
