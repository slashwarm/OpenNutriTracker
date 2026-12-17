import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:opennutritracker/core/utils/env.dart';

class GeminiDataSource {
  static final _log = Logger('GeminiDataSource');
  late final GenerativeModel _model;

  GeminiDataSource() {
    final apiKey = Env.geminiApiKey;
    if (apiKey.isEmpty || apiKey == 'YOUR_API_KEY') {
      _log.severe(
          'Gemini API Key is not configured. Please check your .env file.');
    }

    _model = GenerativeModel(
      model: 'gemini-3-flash-preview',
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.1,
      ),
    );
  }

  Future<FoodAnalysis?> detectFoodAndNutrients(XFile imageFile) async {
    // Skip existsSync check for XFile as it's not supported synchronously
    // if (!imageFile.existsSync()) {
    //   _log.severe('Image file not found: ${imageFile.path}');
    //   return null;
    // }

    try {
      final imageBytes = await imageFile.readAsBytes();

      final extension = imageFile.path.split('.').last.toLowerCase();
      String mimeType;

      switch (extension) {
        case 'png':
          mimeType = 'image/png';
          break;
        case 'webp':
          mimeType = 'image/webp';
          break;
        case 'heic':
        case 'heif':
          mimeType = 'image/heic';
          break;
        case 'jpg':
        case 'jpeg':
          mimeType = 'image/jpeg';
          break;
        default:
          mimeType = 'image/jpeg';
      }

      return await analyzeFoodImage(imageBytes, mimeType: mimeType);
    } catch (e, stack) {
      _log.severe('Error reading image file', e, stack);
      return null;
    }
  }

  Future<FoodAnalysis?> analyzeFoodImage(Uint8List imageBytes,
      {String? mimeType}) async {
    final apiKey = Env.geminiApiKey;
    if (apiKey.isEmpty || apiKey == 'YOUR_API_KEY') {
      _log.severe('Gemini API Key is not properly configured.');
      return null;
    }

    final promptText =
        'You are an expert nutritionist. Analyze this image to identify the food. '
        '1. Estimate the nutritional values per 100g. '
        '2. Estimate the total weight of the food shown in the image in grams. '
        'You must account for visible oils, sauces, or cooking methods (fried vs grilled). '
        'Return ONLY a JSON object with this schema: '
        '{"name": "string", "calories": number, "protein": number, "carbs": number, "fat": number, "weightGrams": number}';

    try {
      final actualMimeType = mimeType ?? 'image/jpeg';

      final content = [
        Content.multi([
          TextPart(promptText),
          DataPart(actualMimeType, imageBytes),
        ])
      ];

      final response = await _model.generateContent(content);

      if (response.text != null && response.text!.isNotEmpty) {
        return FoodAnalysis.fromJson(response.text!);
      } else {
        _log.warning('Gemini returned an empty response text');
      }
    } catch (e, stack) {
      _log.severe('Gemini analysis failed: $e', e, stack);
    }

    return null;
  }
}

class FoodAnalysis {
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double weightGrams;

  FoodAnalysis({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.weightGrams,
  });

  factory FoodAnalysis.fromJson(String jsonString) {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      return FoodAnalysis(
        name: data['name']?.toString() ?? 'Unknown Food',
        calories: _asDouble(data['calories']),
        protein: _asDouble(data['protein']),
        carbs: _asDouble(data['carbs']),
        fat: _asDouble(data['fat']),
        weightGrams: _asDouble(data['weightGrams'], defaultValue: 100.0),
      );
    } catch (e) {
      throw FormatException(
          'Failed to parse Gemini response: $jsonString. Error: $e');
    }
  }

  static double _asDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'weightGrams': weightGrams,
    };
  }
}
