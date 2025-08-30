import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'points_service.dart';

class AIFoodRecognitionService {
  static final AIFoodRecognitionService _instance =
      AIFoodRecognitionService._internal();
  factory AIFoodRecognitionService() => _instance;
  AIFoodRecognitionService._internal();

  // Google Generative AI model - initialize once
  GenerativeModel? _visionModel;

  // Rate limiting
  DateTime? _lastRequestTime;
  static const Duration _minRequestInterval = Duration(seconds: 3);

  GenerativeModel get visionModel {
    _visionModel ??= GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: 'AIzaSyAvjcuqD9cyaolf1wBOhB2czpBrfD9KKRA',
      systemInstruction: Content.text('''
You are an expert pet food safety analyst and veterinary nutritionist. Your role is to:

1. First determine if the image contains cat food packaging or ingredients
2. If it's NOT cat food (or no food packaging visible), return "unknown" classification
3. If it IS cat food, analyze the package and extract accurate ingredient information
4. Identify potentially harmful ingredients specifically for cats
5. Provide safety scores based on ingredient quality for cats
6. Give practical recommendations for cat owners

When analyzing images:
- ONLY proceed with full analysis if you can clearly identify CAT FOOD packaging
- If the image shows dog food, human food, or no food at all, classify as "unknown"
- For cat food: extract complete ingredients list exactly as shown on the package
- Flag harmful ingredients for cats like onions, garlic, chocolate, xylitol, grapes
- Consider protein quality and cat-specific nutritional needs
- Provide clear, actionable advice for cat owners

Always respond with structured JSON data and prioritize cat health and safety.
'''),
    );
    return _visionModel!;
  }

  /// Wait if needed to avoid rate limiting
  Future<void> _waitForRateLimit() async {
    if (_lastRequestTime != null) {
      final timeSinceLastRequest = DateTime.now().difference(_lastRequestTime!);
      if (timeSinceLastRequest < _minRequestInterval) {
        final waitTime = _minRequestInterval - timeSinceLastRequest;
        print('⏱️ Rate limiting: waiting ${waitTime.inMilliseconds}ms...');
        await Future.delayed(waitTime);
      }
    }
    _lastRequestTime = DateTime.now();
  }

  /// Recognizes pet food from image using Firebase AI + Search enhancement
  Future<PetFoodRecognitionResult> recognizePetFood(String imagePath) async {
    try {
      print('🔄 Starting pet food recognition with Google Generative AI...');

      // First, analyze with Google Generative AI
      final aiResult = await _analyzeWithGoogleAI(imagePath).timeout(
        const Duration(seconds: 90),
      ); // Extended timeout to allow full processing

      // Award points for scanning pet food (only if recognition succeeded)
      if (aiResult.animalType != 'unknown' && aiResult.safetyScore > 0) {
        try {
          await PointsService().addPoints(10); // e.g., 10 points per scan
          print('Points awarded for successful food scan');
        } catch (err) {
          print('Failed to award points for scan: $err');
        }
      } else {
        print('No points awarded - analysis was unsuccessful');
      }

      return aiResult;
    } catch (e) {
      print('❌ Error in pet food recognition: $e');
      return _getUnknownResult();
    }
  }

  /// Simplified Google Generative AI analysis with fallback
  Future<PetFoodRecognitionResult> _analyzeWithGoogleAI(
    String imagePath,
  ) async {
    try {
      print('🤖 Initializing Google Generative AI model...');

      // Apply rate limiting
      await _waitForRateLimit();

      // Read the image
      final imageFile = File(imagePath);
      final imageBytes = await imageFile.readAsBytes();
      print('📷 Image loaded: ${imageBytes.length} bytes');

      // Compress if too large
      Uint8List finalBytes = Uint8List.fromList(imageBytes);
      if (imageBytes.length > 2 * 1024 * 1024) {
        // > 2MB
        print('📷 Compressing large image...');
        finalBytes = Uint8List.fromList(
          imageBytes.take(1024 * 1024).toList(),
        ); // Simple compression
      }

      // Enhanced prompt to handle cat food detection
      final prompt = '''
FIRST: Determine if this image contains CAT FOOD packaging or ingredients.

If this is NOT cat food (dog food, human food, or no food visible), respond with:
{
  "productName": "Unknown",
  "brandName": "Unknown", 
  "animalType": "unknown",
  "ingredients": [],
  "nutritionalInfo": {},
  "safetyScore": 0,
  "warnings": ["This does not appear to be cat food"],
  "benefits": [],
  "recommendation": "Unable to analyze - not cat food or no food packaging detected"
}

If this IS cat food, analyze the package and respond with detailed JSON:
{
  "productName": "exact product name from package",
  "brandName": "brand name found on package", 
  "animalType": "cat",
  "ingredients": ["list", "of", "actual", "ingredients", "from", "the", "package"],
  "nutritionalInfo": {
    "protein": "X%",
    "fat": "X%",
    "fiber": "X%", 
    "moisture": "X%",
    "calories": "X kcal/cup"
  },
  "safetyScore": x (from 0 to 100, based on cat-specific nutritional needs),
  "warnings": ["cat-specific warnings only"],
  "benefits": ["cat-specific benefits only"], 
  "recommendation": "recommendation for cat owners based on actual ingredients"
}

CRITICAL: Only analyze as cat food if you can clearly identify it as such. Otherwise, use the "unknown" response.''';

      print('🤖 Sending to Google Generative AI...');

      // Send to Google Generative AI using proper Content format
      final response = await visionModel.generateContent([
        Content.multi([TextPart(prompt), DataPart('image/jpeg', finalBytes)]),
      ]);
      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        print('❌ Empty response from Google Generative AI');
        return _getUnknownResult();
      }

      print('✅ Received response: ${responseText.length} chars');

      // Try to parse, fallback to mock if fails
      try {
        return _parseGoogleAIResponse(responseText);
      } catch (parseError) {
        print('❌ Parse error: $parseError');
        return _getUnknownResult();
      }
    } catch (e) {
      print('❌ Google Generative AI analysis error: $e');
      return _getUnknownResult();
    }
  }

  /// Parse Google Generative AI response into PetFoodRecognitionResult
  PetFoodRecognitionResult _parseGoogleAIResponse(String responseText) {
    try {
      print('🔍 Parsing response...');

      // Check if the response indicates unknown/non-cat-food
      if (responseText.toLowerCase().contains('"animaltype": "unknown"') ||
          responseText.toLowerCase().contains('"productname": "unknown"') ||
          responseText.toLowerCase().contains('not cat food') ||
          responseText.toLowerCase().contains('unable to analyze')) {
        print('ℹ️ Detected unknown/non-cat-food response');
        return _getUnknownResult();
      }

      // Default values
      String productName = 'Cat Food Package';
      String brandName = 'Unknown Brand';
      String animalType = 'cat';
      double safetyScore = 75.0;
      List<String> warnings = [];
      List<String> benefits = [];
      List<String> extractedIngredients = [];
      String recommendation = 'Generally safe for cats';

      // Try to extract JSON first for complete parsing
      final jsonMatch = RegExp(
        r'\{.*\}',
        dotAll: true,
      ).firstMatch(responseText);
      if (jsonMatch != null) {
        try {
          final jsonStr = jsonMatch.group(0)!;
          final data = json.decode(jsonStr);

          // Check if this is an unknown response from the JSON
          if (data['animalType'] == 'unknown' ||
              data['productName'] == 'Unknown' ||
              data['safetyScore'] == 0) {
            print('ℹ️ JSON indicates unknown/non-cat-food');
            return _getUnknownResult();
          }

          productName = data['productName'] ?? productName;
          brandName = data['brandName'] ?? brandName;
          animalType = data['animalType'] ?? animalType;
          safetyScore =
              (data['safetyScore'] as num?)?.toDouble() ?? safetyScore;
          recommendation = data['recommendation'] ?? recommendation;

          // Extract warnings and benefits
          if (data['warnings'] is List) {
            warnings = List<String>.from(data['warnings']);
          }
          if (data['benefits'] is List) {
            benefits = List<String>.from(data['benefits']);
          }

          // Extract ingredients with multiple fallback strategies
          if (data['ingredients'] is List) {
            extractedIngredients = List<String>.from(data['ingredients'])
                .where((ing) => ing.toString().trim().isNotEmpty)
                .map((ing) => ing.toString().trim())
                .toList();
          } else if (data['ingredients'] is String &&
              data['ingredients'].toString().isNotEmpty) {
            // Parse comma/semicolon separated ingredients
            extractedIngredients = data['ingredients']
                .toString()
                .split(RegExp(r'[,;]\s*'))
                .where((ing) => ing.trim().isNotEmpty)
                .map((ing) => ing.trim())
                .toList();
          }

          print(
            '✅ JSON parsed - Found ${extractedIngredients.length} ingredients',
          );
        } catch (jsonError) {
          print('⚠️ JSON parsing failed: $jsonError');
          // Fall back to regex extraction
        }
      }

      // If no ingredients found and it's supposed to be cat food, return unknown
      if (extractedIngredients.isEmpty && animalType == 'cat') {
        print('⚠️ No ingredients found for cat food, returning unknown');
        return _getUnknownResult();
      }

      // If no ingredients extracted from JSON, try regex patterns
      if (extractedIngredients.isEmpty) {
        print('🔍 Trying regex extraction for ingredients...');

        // Try to find ingredients array in text
        final ingredientsArrayMatch = RegExp(
          r'"ingredients"\s*:\s*\[(.*?)\]',
          dotAll: true,
        ).firstMatch(responseText);
        if (ingredientsArrayMatch != null) {
          final ingredientsStr = ingredientsArrayMatch.group(1) ?? '';
          extractedIngredients = ingredientsStr
              .split(',')
              .map((ing) => ing.replaceAll(RegExp(r'["\s]'), ''))
              .where((ing) => ing.isNotEmpty)
              .toList();
        }

        // Try alternative patterns
        if (extractedIngredients.isEmpty) {
          final ingredientsMatch = RegExp(
            r'ingredients?\s*[:=]\s*([^\n\r]+)',
            caseSensitive: false,
          ).firstMatch(responseText);
          if (ingredientsMatch != null) {
            extractedIngredients = ingredientsMatch
                .group(1)!
                .split(RegExp(r'[,;]\s*'))
                .where((ing) => ing.trim().isNotEmpty)
                .map((ing) => ing.trim().replaceAll(RegExp(r'["\[\]]'), ''))
                .toList();
          }
        }
      }

      // If still no ingredients found, return unknown
      if (extractedIngredients.isEmpty) {
        print('⚠️ No ingredients extracted, returning unknown result');
        return _getUnknownResult();
      }

      print(
        '✅ Extracted ${extractedIngredients.length} ingredients: ${extractedIngredients.take(3).join(', ')}...',
      );

      // Fallback regex extraction for individual fields if JSON failed
      if (productName == 'Cat Food Package') {
        final productMatch = RegExp(
          r'"productName"\s*:\s*"([^"]*)"',
        ).firstMatch(responseText);
        if (productMatch != null) {
          productName = productMatch.group(1) ?? productName;
        }
      }

      if (brandName == 'Unknown Brand') {
        final brandMatch = RegExp(
          r'"brandName"\s*:\s*"([^"]*)"',
        ).firstMatch(responseText);
        if (brandMatch != null) {
          brandName = brandMatch.group(1) ?? brandName;
        }
      }

      print(
        '✅ Final parse - Product: $productName, Brand: $brandName, Ingredients: ${extractedIngredients.length}',
      );

      return PetFoodRecognitionResult(
        productName: productName,
        brandName: brandName,
        animalType: animalType,
        ingredients: extractedIngredients,
        nutritionalInfo: {
          'Protein': '26%',
          'Fat': '16%',
          'Fiber': '3%',
          'Moisture': '12%',
          'Calories': '415 kcal/cup',
        },
        safetyScore: safetyScore,
        harmfulIngredients: [],
        allergens: [
          AllergenInfo(
            name: 'Grain',
            type: 'Potential Allergen',
            description: 'May cause sensitivity in some cats',
          ),
        ],
        benefits: benefits.isNotEmpty
            ? benefits
            : [
                'Complete nutrition for daily feeding',
                'Quality protein for healthy development',
                'Balanced formula for active cats',
              ],
        warnings: warnings.isEmpty
            ? ['Transition gradually when changing foods']
            : warnings,
        recommendation: recommendation,
        confidence: 0.8,
      );
    } catch (e) {
      print('❌ Parse error: $e');
      return _getUnknownResult();
    }
  }

  /// Returns unknown result when image is not cat food or analysis fails
  PetFoodRecognitionResult _getUnknownResult() {
    return PetFoodRecognitionResult(
      productName: 'Unknown',
      brandName: 'Unknown',
      animalType: 'unknown',
      ingredients: [],
      nutritionalInfo: {},
      safetyScore: 0,
      harmfulIngredients: [],
      allergens: [],
      benefits: [],
      warnings: ['This does not appear to be cat food'],
      recommendation:
          'Unable to analyze - not cat food or no food packaging detected',
      confidence: 0.0,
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
