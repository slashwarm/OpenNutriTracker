import 'dart:io';

import 'package:opennutritracker/features/add_meal/data/repository/products_repository.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';

class DetectFoodByImageUseCase {
  final ProductsRepository _productsRepository;

  DetectFoodByImageUseCase(this._productsRepository);

  Future<MealEntity> detectFoodByImage(String imagePath) async {
    final imageFile = File(imagePath);
    return await _productsRepository.detectFoodFromImage(imageFile);
  }
}
