import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/scanner/data/product_not_found_exception.dart';
import 'package:opennutritracker/features/scanner/domain/usecase/detect_food_by_image_usecase.dart';
import 'package:opennutritracker/features/scanner/domain/usecase/search_product_by_barcode_usecase.dart';

part 'scanner_event.dart';

part 'scanner_state.dart';

class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  static final _log = Logger('ScannerBloc');
  final SearchProductByBarcodeUseCase _searchProductUseCase;
  final DetectFoodByImageUseCase _detectFoodByImageUseCase;
  final GetConfigUsecase _getConfigUsecase;

  ScannerBloc(this._searchProductUseCase, this._detectFoodByImageUseCase,
      this._getConfigUsecase)
      : super(ScannerInitial()) {
    on<ScannerLoadProductEvent>((event, emit) async {
      emit(ScannerLoadingState());

      try {
        final result =
            await _searchProductUseCase.searchProductByBarcode(event.barcode);
        final config = await _getConfigUsecase.getConfig();
        emit(ScannerLoadedState(
            product: result, usesImperialUnits: config.usesImperialUnits));
      } catch (exception, stack) {
        _log.severe('Error loading product by barcode', exception, stack);
        if (exception == ProductNotFoundException) {
          emit(
              const ScannerFailedState(ScannerFailedStateType.productNotFound));
        } else {
          emit(const ScannerFailedState(ScannerFailedStateType.error));
        }
      }
    });

    on<ScannerDetectFoodFromImageEvent>((event, emit) async {
      emit(ScannerLoadingState());

      try {
        final result =
            await _detectFoodByImageUseCase.detectFoodByImage(event.imagePath);
        final config = await _getConfigUsecase.getConfig();
        emit(ScannerLoadedState(
            product: result, usesImperialUnits: config.usesImperialUnits));
      } catch (exception, stack) {
        _log.severe('Error detecting food from image', exception, stack);
        emit(const ScannerFailedState(ScannerFailedStateType.error));
      }
    });

    on<ScannerDetectFoodFromBytesEvent>((event, emit) async {
      emit(ScannerLoadingState());

      try {
        final result = await _detectFoodByImageUseCase
            .detectFoodByBytes(event.bytes, imagePath: event.imagePath);
        final config = await _getConfigUsecase.getConfig();
        emit(ScannerLoadedState(
            product: result, usesImperialUnits: config.usesImperialUnits));
      } catch (exception, stack) {
        _log.severe('Error detecting food from bytes', exception, stack);
        emit(const ScannerFailedState(ScannerFailedStateType.error));
      }
    });
  }
}
