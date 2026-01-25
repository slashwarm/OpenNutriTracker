import 'dart:io';

import 'package:logging/logging.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/supported_language.dart';
import 'package:opennutritracker/features/add_meal/data/dto/fdc_sp/sp_const.dart';
import 'package:opennutritracker/features/add_meal/data/dto/fdc_sp/sp_fdc_food_dto.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:postgres/postgres.dart';

class SpFdcDataSource {
  final log = Logger('PostgresFoodDataSource');

  Future<List<SpFdcFoodDTO>> fetchSearchWordResults(String searchString) async {
    try {
      log.fine('Fetching Postgres FDC results for: $searchString');
      final connection = locator<Connection>();

      final currentLang = SupportedLanguage.fromCode(Platform.localeName);
      final searchVector = currentLang == SupportedLanguage.de
          ? 'search_vector_de'
          : 'search_vector_en';
      final language =
          currentLang == SupportedLanguage.de ? 'german' : 'english';

      final sql = '''
        SELECT 
          f.fdc_id, 
          f.description_en, 
          f.description_de,
          f.brand_name,
          (
            SELECT json_agg(json_build_object('nutrient_id', n.nutrient_id, 'amount', n.amount))
            FROM fdc_nutrients n 
            WHERE n.fdc_id = f.fdc_id
          ) as fdc_nutrients,
          (
            SELECT json_agg(json_build_object('measure_unit_id', p.measure_unit_id, 'amount', p.amount, 'gram_weight', p.gram_weight))
            FROM fdc_portions p 
            WHERE p.fdc_id = f.fdc_id
          ) as fdc_portions
        FROM fdc_food f
        WHERE f.$searchVector @@ websearch_to_tsquery('$language', @query)
        ORDER BY ts_rank(f.$searchVector, websearch_to_tsquery('$language', @query)) DESC
        LIMIT ${SPConst.maxNumberOfItems}
      ''';

      final result = await connection.execute(
        Sql.named(sql),
        parameters: {'query': searchString},
      );

      final fdcFoodItems = result.map((row) {
        return SpFdcFoodDTO.fromJson(row.toColumnMap());
      }).toList();

      log.fine(
        'Successful response from Postgres: ${fdcFoodItems.length} items found',
      );
      return fdcFoodItems;
    } catch (exception, stacktrace) {
      log.severe('Exception while getting Postgres FDC search $exception');
      Sentry.captureException(exception, stackTrace: stacktrace);
      return Future.error(exception);
    }
  }
}
