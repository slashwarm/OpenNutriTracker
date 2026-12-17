import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

import 'package:opennutritracker/features/add_meal/data/data_sources/fdc_data_source.dart';
import 'package:opennutritracker/features/add_meal/data/data_sources/gemini_data_source.dart';
import 'package:opennutritracker/features/add_meal/data/data_sources/off_data_source.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';

class ProductsRepository {
  final OFFDataSource _offDataSource;
  final FdcDataSource _fdcDataSource;
  final GeminiDataSource _geminiDataSource;

  ProductsRepository(
      this._offDataSource, this._fdcDataSource, this._geminiDataSource);

  Future<List<MealEntity>> getOFFProductsByString(String searchString) async {
    final offWordResponse =
        await _offDataSource.fetchSearchWordResults(searchString);

    final products = offWordResponse.products
        .map((offProduct) => MealEntity.fromOFFProduct(offProduct))
        .toList();

    return products;
  }

  Future<List<MealEntity>> getFDCFoodsByString(String searchString) async {
    final spFdcWordResponse =
        await _fdcDataSource.fetchSearchWordResults(searchString);
    final products = spFdcWordResponse
        .map((foodItem) => MealEntity.fromSpFDCFood(foodItem))
        .toList();
    return products;
  }

  Future<MealEntity> getOFFProductByBarcode(String barcode) async {
    final productResponse = await _offDataSource.fetchBarcodeResults(barcode);

    return MealEntity.fromOFFProduct(productResponse.product);
  }

  Future<MealEntity> detectFoodFromXFile(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    return await detectFoodFromBytes(bytes, imagePath: imageFile.path);
  }

  Future<MealEntity> detectFoodFromBytes(Uint8List bytes,
      {String? imagePath}) async {
    final geminiResponse = await _geminiDataSource.analyzeFoodImage(bytes);

    if (geminiResponse == null) {
      throw Exception(
          'Food detection failed or could not identify the food in the image.');
    }

    return MealEntity.fromFoodAnalysis(geminiResponse,
        imagePath: imagePath, imageBytes: bytes);
  }
}
