import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_placeholder.dart';

class MealImage extends StatelessWidget {
  final String? imageUrl;
  final Uint8List? imageBytes;
  final double? width;
  final double? height;
  final BoxFit fit;

  const MealImage({
    super.key,
    required this.imageUrl,
    this.imageBytes,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageBytes != null && imageBytes!.isNotEmpty) {
      return Image.memory(
        imageBytes!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => const MealPlaceholder(),
      );
    }

    if (imageUrl == null || imageUrl!.isEmpty) {
      return SizedBox(
        width: width,
        height: height,
        child: const MealPlaceholder(),
      );
    }

    if (imageUrl!.startsWith('http')) {
      return CachedNetworkImage(
        width: width,
        height: height,
        cacheManager: locator<CacheManager>(),
        imageUrl: imageUrl!,
        fit: fit,
        placeholder: (context, url) => const MealPlaceholder(),
        errorWidget: (context, url, error) => const MealPlaceholder(),
      );
    } else {
      // Local file path or blob URL
      if (kIsWeb) {
        return Image.network(
          imageUrl!,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) => const MealPlaceholder(),
        );
      }
      final file = File(imageUrl!);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) => const MealPlaceholder(),
        );
      } else {
        return SizedBox(
          width: width,
          height: height,
          child: const MealPlaceholder(),
        );
      }
    }
  }
}
