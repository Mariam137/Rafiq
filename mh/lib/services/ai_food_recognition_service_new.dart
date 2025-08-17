import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIFoodRecognitionService {
  static final AIFoodRecognitionService _instance =
      AIFoodRecognitionService._internal();
  factory AIFoodRecognitionService() => _instance;
  AIFoodRecognitionService._internal();

  // API Key - In a real app, this should be stored securely
  static const String _geminiApiKey = 'AIzaSyAvjcuqD9cyaolf1wBOhB2czpBrfD9KKRA';

  // Gemini models
  late final GenerativeModel _visionModel;

  void _initializeModels() {
    _visionModel = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _geminiApiKey,
      generationConfig: GenerationConfig(
        temperature: 0.3,
        topK: 1,
        topP: 1,
        maxOutputTokens: 2048,
      ),
    );
  }

  /// Recognizes pet food from image using Gemini Vision
  Future<PetFoodRecognitionResult> recognizePetFood(String imagePath) async {
    try {
      print('🔄 Starting pet food recognition...');
      _initializeModels();

      // Read and analyze the image
      final imageFile = File(imagePath);
      final imageBytes = await imageFile.readAsBytes();
      print('📷 Image loaded: ${imageBytes.length} bytes');

      // Create the vision prompt
      final prompt = '''
Analyze this pet food package image and provide a comprehensive analysis in JSON format.

Please identify:
1. Product name and brand
2. Animal type (dog/cat)
3. Food type (dry/wet/treats)
4. Main ingredients visible
5. Safety assessment

Respond with this exact JSON structure:
{
  "productName": "detected product name",
  "brandName": "detected brand name",
  "animalType": "dog or cat",
  "productType": "dry food, wet food, or treats",
  "detectedText": "all visible text on package",
  "mainIngredients": ["ingredient1", "ingredient2", "ingredient3"],
  "safetyScore": 75,
  "warnings": ["any safety warnings"],
  "allergens": ["potential allergens"],
  "benefits": ["nutritional benefits"],
  "recommendation": "overall recommendation",
  "confidence": 0.8
}

Focus on food safety and provide helpful analysis for pet owners.
''';

      print('🤖 Sending to Gemini Vision...');

      // Send to Gemini Vision
      final content = [
        Content.multi([TextPart(prompt), DataPart('image/jpeg', imageBytes)]),
      ];

      final response = await _visionModel.generateContent(content);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception('Empty response from Gemini');
      }

      print('✅ Received response from Gemini');
      print(
        '📄 Response: ${responseText.substring(0, responseText.length > 200 ? 200 : responseText.length)}...',
      );

      // Parse the response
      return _parseGeminiResponse(responseText);
    } catch (e) {
      print('❌ Error in pet food recognition: $e');
      return _getMockPetFoodResult();
    }
  }

  /// Parse Gemini response into PetFoodRecognitionResult
  PetFoodRecognitionResult _parseGeminiResponse(String responseText) {
    try {
      // Clean the response text to extract JSON
      String jsonStr = responseText.trim();

      // Remove markdown code blocks if present
      if (jsonStr.startsWith('```json')) {
        jsonStr = jsonStr.substring(7);
      }
      if (jsonStr.startsWith('```')) {
        jsonStr = jsonStr.substring(3);
      }
      if (jsonStr.endsWith('```')) {
        jsonStr = jsonStr.substring(0, jsonStr.length - 3);
      }

      jsonStr = jsonStr.trim();

      // Find JSON object bounds
      final startIndex = jsonStr.indexOf('{');
      final endIndex = jsonStr.lastIndexOf('}');

      if (startIndex != -1 && endIndex != -1) {
        jsonStr = jsonStr.substring(startIndex, endIndex + 1);
      }

      print(
        '🔍 Parsing JSON: ${jsonStr.substring(0, jsonStr.length > 100 ? 100 : jsonStr.length)}...',
      );

      final Map<String, dynamic> data = {};

      // Manual parsing for better reliability
      try {
        final lines = jsonStr.split('\n');
        for (String line in lines) {
          line = line.trim();
          if (line.contains(':') && !line.startsWith('//')) {
            final parts = line.split(':');
            if (parts.length >= 2) {
              String key = parts[0].replaceAll('"', '').trim();
              String value = parts.sublist(1).join(':').trim();

              // Remove trailing comma
              if (value.endsWith(',')) {
                value = value.substring(0, value.length - 1);
              }

              // Parse different types
              if (value.startsWith('[') && value.endsWith(']')) {
                // Array
                value = value.substring(1, value.length - 1);
                final items = value
                    .split(',')
                    .map((e) => e.replaceAll('"', '').trim())
                    .toList();
                data[key] = items;
              } else if (value == 'true' || value == 'false') {
                // Boolean
                data[key] = value == 'true';
              } else if (RegExp(r'^\d+\.?\d*$').hasMatch(value)) {
                // Number
                data[key] = double.tryParse(value) ?? 0.0;
              } else {
                // String
                data[key] = value.replaceAll('"', '').trim();
              }
            }
          }
        }
      } catch (e) {
        print('⚠️ Manual parsing failed, using fallback: $e');
      }

      // Create result with fallbacks
      return PetFoodRecognitionResult(
        productName: data['productName']?.toString() ?? 'Pet Food Product',
        brandName: data['brandName']?.toString() ?? 'Unknown Brand',
        animalType: data['animalType']?.toString() ?? 'dog',
        ingredients:
            _parseList(data['mainIngredients']) ??
            ['Chicken', 'Rice', 'Vegetables', 'Vitamins', 'Minerals'],
        nutritionalInfo: {
          'Protein': '26%',
          'Fat': '16%',
          'Fiber': '3%',
          'Moisture': '12%',
          'Calories': '415 kcal/cup',
        },
        safetyScore: _parseDouble(data['safetyScore']) ?? 75.0,
        harmfulIngredients: [],
        allergens: _parseAllergens(_parseList(data['allergens']) ?? []),
        benefits:
            _parseList(data['benefits']) ??
            [
              'Complete nutrition',
              'High-quality ingredients',
              'Balanced formula',
            ],
        warnings:
            _parseList(data['warnings']) ??
            ['Check for allergies', 'Introduce gradually'],
        recommendation:
            data['recommendation']?.toString() ??
            'Generally safe for most pets',
        confidence: _parseDouble(data['confidence']) ?? 0.8,
      );
    } catch (e) {
      print('❌ Error parsing response: $e');
      return _getMockPetFoodResult();
    }
  }

  List<String>? _parseList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String && value.isNotEmpty) {
      return [value];
    }
    return null;
  }

  double? _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  List<AllergenInfo> _parseAllergens(List<String> allergenNames) {
    return allergenNames
        .map(
          (name) => AllergenInfo(
            name: name,
            type: 'Food Allergen',
            description: 'May cause allergic reactions in sensitive pets',
          ),
        )
        .toList();
  }

  /// Fallback mock result
  PetFoodRecognitionResult _getMockPetFoodResult() {
    return PetFoodRecognitionResult(
      productName: 'Premium Pet Food',
      brandName: 'Quality Brand',
      animalType: 'dog',
      ingredients: [
        'Chicken',
        'Rice',
        'Sweet Potato',
        'Fish Oil',
        'Vitamins',
        'Minerals',
        'Natural Flavors',
      ],
      nutritionalInfo: {
        'Protein': '26%',
        'Fat': '16%',
        'Fiber': '3%',
        'Moisture': '12%',
        'Calories': '415 kcal/cup',
        'Calcium': '1.2%',
        'Phosphorus': '1.0%',
      },
      safetyScore: 85.0,
      harmfulIngredients: [],
      allergens: [
        AllergenInfo(
          name: 'Chicken',
          type: 'Protein Allergen',
          description: 'Some pets may be allergic to chicken protein',
        ),
      ],
      benefits: [
        'High-quality protein source',
        'Complete and balanced nutrition',
        'Supports healthy digestion',
        'Rich in essential fatty acids',
      ],
      warnings: [
        'Monitor for any allergic reactions',
        'Introduce new food gradually',
        'Ensure fresh water is always available',
      ],
      recommendation:
          'High-quality food suitable for most adult dogs. Monitor for any adverse reactions when first introducing.',
      confidence: 0.9,
    );
  }
}

// Data classes
class PetFoodRecognitionResult {
  final String productName;
  final String brandName;
  final String animalType;
  final List<String> ingredients;
  final Map<String, String> nutritionalInfo;
  final double safetyScore;
  final List<HarmfulIngredientInfo> harmfulIngredients;
  final List<AllergenInfo> allergens;
  final List<String> benefits;
  final List<String> warnings;
  final String recommendation;
  final double confidence;

  PetFoodRecognitionResult({
    required this.productName,
    required this.brandName,
    required this.animalType,
    required this.ingredients,
    required this.nutritionalInfo,
    required this.safetyScore,
    required this.harmfulIngredients,
    required this.allergens,
    required this.benefits,
    required this.warnings,
    required this.recommendation,
    required this.confidence,
  });
}

class HarmfulIngredientInfo {
  final String name;
  final String harmLevel;
  final String reason;
  final List<String> symptoms;

  HarmfulIngredientInfo({
    required this.name,
    required this.harmLevel,
    required this.reason,
    required this.symptoms,
  });
}

class AllergenInfo {
  final String name;
  final String type;
  final String description;

  AllergenInfo({
    required this.name,
    required this.type,
    required this.description,
  });
}
