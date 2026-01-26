import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:opennutritracker/features/add_meal/data/repository/products_repository.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';

class DetectFoodByImageUseCase {
  final ProductsRepository _productsRepository;

  DetectFoodByImageUseCase(this._productsRepository);

  Future<MealEntity> detectFoodByImage(String imagePath) async {
    if (kIsWeb) {
      // On web, imagePath might be a blob URL
      final response = await http.get(Uri.parse(imagePath));
      if (response.statusCode == 200) {
        return await detectFoodByBytes(response.bodyBytes,
            imagePath: imagePath);
      }
      throw Exception('Failed to fetch image bytes from URL: $imagePath');
    }
    final imageFile = File(imagePath);
    return await _productsRepository.detectFoodFromImage(imageFile);
  }

  Future<MealEntity> detectFoodByBytes(Uint8List bytes,
      {String? imagePath}) async {
    return await _productsRepository.detectFoodFromBytes(bytes,
        imagePath: imagePath);
  }
}
