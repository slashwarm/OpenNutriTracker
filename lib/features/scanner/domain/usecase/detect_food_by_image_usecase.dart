import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:opennutritracker/features/add_meal/data/repository/products_repository.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';

class DetectFoodByImageUseCase {
  final ProductsRepository _productsRepository;

  DetectFoodByImageUseCase(this._productsRepository);

  Future<MealEntity> detectFoodByImage(String imagePath) async {
    if (kIsWeb) {
      // On web, imagePath might be a blob URL. http.get is unreliable for blob URLs.
      // XFile is the recommended way to read from blob URLs on Web.
      final xFile = XFile(imagePath);
      final bytes = await xFile.readAsBytes();
      return await detectFoodByBytes(bytes, imagePath: imagePath);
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
