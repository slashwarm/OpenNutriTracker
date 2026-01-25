import 'dart:convert';
import 'dart:io';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:opennutritracker/core/utils/env.dart';

class GeminiDataSource {
  GeminiDataSource() {
    Gemini.init(apiKey: Env.googleAiApiKey);
  }

  Future<GeminiResponse> detectFoodAndNutrients(File imageFile) async {
    if (!imageFile.existsSync()) {
      throw Exception('Image file not found: ${imageFile.path}');
    }

    final response = await Gemini.instance.prompt(
      parts: [
        Part.text('Analyze this image and identify the food. '
            'Estimate its calories, protein, carbs, and fat per 100g or 100ml. '
            'Return JSON in this exact format: {"name": "food name", "calories": 100, "protein": 10, "carbs": 20, "fat": 5}'),
        Part.bytes(imageFile.readAsBytesSync()),
      ],
    );

    final output = response?.output;
    if (output == null || output.isEmpty) {
      throw Exception('No response from Gemini API');
    }

    final match = RegExp(r'\{.*\}').firstMatch(output);
    if (match == null) {
      throw Exception('No valid JSON found in response: $output');
    }

    final foodData = jsonDecode(match.group(0)!);

    return GeminiResponse(
      name: foodData['name'] as String,
      calories: (foodData['calories'] as num).toDouble(),
      protein: (foodData['protein'] as num).toDouble(),
      carbs: (foodData['carbs'] as num).toDouble(),
      fat: (foodData['fat'] as num).toDouble(),
    );
  }
}

class GeminiResponse {
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  GeminiResponse({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}
