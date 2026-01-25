import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/utils/env.dart';
import 'package:opennutritracker/features/add_meal/data/dto/fdc/fdc_const.dart';
import 'package:opennutritracker/features/add_meal/data/dto/fdc_sp/sp_const.dart';
import 'package:opennutritracker/features/add_meal/data/dto/fdc_sp/sp_fdc_food_dto.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class FdcDataSource {
  final log = Logger('FdcDataSource');

  Future<List<SpFdcFoodDTO>> fetchSearchWordResults(String searchString) async {
    try {
      log.fine('Fetching FDC API results for: $searchString');

      final url = FDCConst.getFDCWordSearchUrl(searchString, Env.fdcApiKey);

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> foods = data['foods'] ?? [];

        final fdcFoodItems = foods.map((foodJson) {
          final map = foodJson as Map<String, dynamic>;

          final nutrients = (map['foodNutrients'] as List<dynamic>?)?.map((n) {
                return {
                  SPConst.fdcNutrientId: n['nutrientId'],
                  SPConst.fdcNutrientsAmount: n['value'],
                };
              }).toList() ??
              [];

          final portions = (map['foodMeasures'] as List<dynamic>?)?.map((m) {
                return {
                  SPConst.fdcPortionsAmount: m['amount'],
                  SPConst.fdcPortionsMeasureUnitId: 9999,
                  SPConst.fdcPortionsGramWeight: m['gramWeight'],
                };
              }).toList() ??
              [];

          final normalizedJson = {
            SPConst.fdcFoodId: map['fdcId'],
            SPConst.fdcFoodDescriptionEn: map['description'],
            SPConst.fdcFoodDescriptionDe: map['description'],
            SPConst.fdcFoodBrandName: map['brandName'],
            SPConst.fdcNutrientsName: nutrients,
            SPConst.fdcPortionsName: portions,
          };

          return SpFdcFoodDTO.fromJson(normalizedJson);
        }).toList();

        log.fine(
          'Successful response from FDC API: ${fdcFoodItems.length} items found',
        );
        return fdcFoodItems;
      } else {
        throw Exception('FDC API returned status code ${response.statusCode}');
      }
    } catch (exception, stacktrace) {
      log.severe('Exception while getting FDC search $exception');
      Sentry.captureException(exception, stackTrace: stacktrace);
      return Future.error(exception);
    }
  }
}
