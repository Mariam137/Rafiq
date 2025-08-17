class FoodAnalysisService {
  static final FoodAnalysisService _instance = FoodAnalysisService._internal();
  factory FoodAnalysisService() => _instance;
  FoodAnalysisService._internal();

  // Database of harmful ingredients for pets
  final Map<String, HarmfulIngredient> _harmfulIngredients = {
    'chocolate': HarmfulIngredient(
      name: 'Chocolate',
      harmLevel: HarmLevel.dangerous,
      description: 'Contains theobromine which is toxic to pets',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['vomiting', 'diarrhea', 'seizures', 'irregular heartbeat'],
    ),
    'xylitol': HarmfulIngredient(
      name: 'Xylitol',
      harmLevel: HarmLevel.dangerous,
      description: 'Artificial sweetener that can cause liver failure',
      affectedAnimals: ['dogs'],
      symptoms: ['vomiting', 'loss of coordination', 'lethargy'],
    ),
    'onion': HarmfulIngredient(
      name: 'Onion',
      harmLevel: HarmLevel.dangerous,
      description: 'Can cause hemolytic anemia',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['weakness', 'vomiting', 'breathing problems'],
    ),
    'garlic': HarmfulIngredient(
      name: 'Garlic',
      harmLevel: HarmLevel.dangerous,
      description: 'Can damage red blood cells',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['weakness', 'vomiting', 'breathing problems'],
    ),
    'grapes': HarmfulIngredient(
      name: 'Grapes',
      harmLevel: HarmLevel.dangerous,
      description: 'Can cause kidney failure',
      affectedAnimals: ['dogs'],
      symptoms: ['vomiting', 'diarrhea', 'lethargy', 'loss of appetite'],
    ),
    'raisins': HarmfulIngredient(
      name: 'Raisins',
      harmLevel: HarmLevel.dangerous,
      description: 'Can cause kidney failure',
      affectedAnimals: ['dogs'],
      symptoms: ['vomiting', 'diarrhea', 'lethargy', 'loss of appetite'],
    ),
    'avocado': HarmfulIngredient(
      name: 'Avocado',
      harmLevel: HarmLevel.moderate,
      description: 'Contains persin which can be toxic',
      affectedAnimals: ['dogs', 'cats', 'birds'],
      symptoms: ['vomiting', 'diarrhea', 'difficulty breathing'],
    ),
    'macadamia nuts': HarmfulIngredient(
      name: 'Macadamia Nuts',
      harmLevel: HarmLevel.dangerous,
      description: 'Can cause muscle weakness and tremors',
      affectedAnimals: ['dogs'],
      symptoms: ['weakness', 'vomiting', 'tremors', 'hyperthermia'],
    ),
    'alcohol': HarmfulIngredient(
      name: 'Alcohol',
      harmLevel: HarmLevel.dangerous,
      description: 'Can cause respiratory depression and coma',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['vomiting', 'diarrhea', 'difficulty breathing', 'coma'],
    ),
    'caffeine': HarmfulIngredient(
      name: 'Caffeine',
      harmLevel: HarmLevel.dangerous,
      description: 'Can cause heart problems and nervous system issues',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['restlessness', 'rapid breathing', 'heart palpitations'],
    ),
    'corn': HarmfulIngredient(
      name: 'Corn',
      harmLevel: HarmLevel.mild,
      description: 'Common allergen, can cause digestive issues',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['skin irritation', 'digestive upset', 'ear infections'],
    ),
    'wheat': HarmfulIngredient(
      name: 'Wheat',
      harmLevel: HarmLevel.mild,
      description: 'Common allergen, contains gluten',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['skin irritation', 'digestive upset', 'itching'],
    ),
    'soy': HarmfulIngredient(
      name: 'Soy',
      harmLevel: HarmLevel.mild,
      description: 'Common allergen, can interfere with thyroid function',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['skin irritation', 'digestive upset', 'ear infections'],
    ),
    'dairy': HarmfulIngredient(
      name: 'Dairy',
      harmLevel: HarmLevel.mild,
      description: 'Many pets are lactose intolerant',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['diarrhea', 'vomiting', 'gas', 'bloating'],
    ),
    'artificial colors': HarmfulIngredient(
      name: 'Artificial Colors',
      harmLevel: HarmLevel.mild,
      description: 'Can cause hyperactivity and allergic reactions',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['hyperactivity', 'skin irritation', 'digestive upset'],
    ),
    'artificial preservatives': HarmfulIngredient(
      name: 'Artificial Preservatives',
      harmLevel: HarmLevel.mild,
      description: 'BHA, BHT, and ethoxyquin may cause health issues',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['skin problems', 'liver issues', 'cancer risk'],
    ),
    'by-products': HarmfulIngredient(
      name: 'By-products',
      harmLevel: HarmLevel.mild,
      description: 'Low quality protein sources, poor nutritional value',
      affectedAnimals: ['dogs', 'cats'],
      symptoms: ['poor coat quality', 'digestive issues', 'low energy'],
    ),
  };

  // Common allergens for pets
  final Map<String, AllergenInfo> _commonAllergens = {
    'beef': AllergenInfo(
      name: 'Beef',
      type: AllergenType.protein,
      description: 'Common protein allergen',
      alternatives: ['chicken', 'fish', 'lamb'],
    ),
    'chicken': AllergenInfo(
      name: 'Chicken',
      type: AllergenType.protein,
      description: 'Most common protein allergen',
      alternatives: ['beef', 'fish', 'turkey'],
    ),
    'dairy': AllergenInfo(
      name: 'Dairy',
      type: AllergenType.protein,
      description: 'Lactose intolerance is common',
      alternatives: ['lactose-free options'],
    ),
    'wheat': AllergenInfo(
      name: 'Wheat',
      type: AllergenType.grain,
      description: 'Contains gluten',
      alternatives: ['rice', 'oats', 'sweet potato'],
    ),
    'corn': AllergenInfo(
      name: 'Corn',
      type: AllergenType.grain,
      description: 'Common grain allergen',
      alternatives: ['rice', 'oats', 'barley'],
    ),
    'soy': AllergenInfo(
      name: 'Soy',
      type: AllergenType.protein,
      description: 'Plant protein allergen',
      alternatives: ['pea protein', 'lentils'],
    ),
    'fish': AllergenInfo(
      name: 'Fish',
      type: AllergenType.protein,
      description: 'Seafood allergen',
      alternatives: ['chicken', 'beef', 'lamb'],
    ),
    'eggs': AllergenInfo(
      name: 'Eggs',
      type: AllergenType.protein,
      description: 'Protein allergen',
      alternatives: ['other protein sources'],
    ),
  };

  Future<FoodAnalysisResult> analyzeIngredients(
    List<String> ingredients, {
    String? petType,
  }) async {
    List<HarmfulIngredient> harmfulFound = [];
    List<AllergenInfo> allergensFound = [];
    List<String> goodIngredients = [];
    List<AnalysisWarning> warnings = [];

    // Analyze each ingredient
    for (String ingredient in ingredients) {
      String cleanIngredient = ingredient.toLowerCase().trim();

      // Check for harmful ingredients
      for (String harmfulKey in _harmfulIngredients.keys) {
        if (cleanIngredient.contains(harmfulKey)) {
          HarmfulIngredient harmful = _harmfulIngredients[harmfulKey]!;
          if (petType == null ||
              harmful.affectedAnimals.contains(petType.toLowerCase())) {
            harmfulFound.add(harmful);
          }
        }
      }

      // Check for allergens
      for (String allergenKey in _commonAllergens.keys) {
        if (cleanIngredient.contains(allergenKey)) {
          allergensFound.add(_commonAllergens[allergenKey]!);
        }
      }

      // Identify good ingredients
      if (_isGoodIngredient(cleanIngredient)) {
        goodIngredients.add(ingredient);
      }
    }

    // Generate warnings
    warnings = _generateWarnings(ingredients, harmfulFound, allergensFound);

    // Calculate overall safety score
    double safetyScore = _calculateSafetyScore(
      harmfulFound,
      allergensFound,
      ingredients.length,
    );

    return FoodAnalysisResult(
      ingredients: ingredients,
      harmfulIngredients: harmfulFound,
      allergens: allergensFound,
      goodIngredients: goodIngredients,
      warnings: warnings,
      safetyScore: safetyScore,
      recommendation: _generateRecommendation(safetyScore, harmfulFound),
    );
  }

  bool _isGoodIngredient(String ingredient) {
    List<String> goodIngredients = [
      'chicken',
      'beef',
      'lamb',
      'fish',
      'salmon',
      'turkey',
      'rice',
      'oats',
      'sweet potato',
      'carrots',
      'peas',
      'blueberries',
      'cranberries',
      'spinach',
      'pumpkin',
      'flaxseed',
      'fish oil',
      'omega-3',
      'probiotics',
      'vitamins',
      'minerals',
      'antioxidants',
    ];

    return goodIngredients.any((good) => ingredient.contains(good));
  }

  List<AnalysisWarning> _generateWarnings(
    List<String> ingredients,
    List<HarmfulIngredient> harmful,
    List<AllergenInfo> allergens,
  ) {
    List<AnalysisWarning> warnings = [];

    // High level warnings
    var dangerousIngredients = harmful.where(
      (h) => h.harmLevel == HarmLevel.dangerous,
    );
    if (dangerousIngredients.isNotEmpty) {
      warnings.add(
        AnalysisWarning(
          type: WarningType.dangerous,
          title: 'Dangerous Ingredients Found',
          message:
              'This food contains ingredients that are toxic to pets: ${dangerousIngredients.map((e) => e.name).join(', ')}',
          action:
              'Do not feed this to your pet. Consult a veterinarian immediately if already consumed.',
        ),
      );
    }

    // Allergen warnings
    if (allergens.isNotEmpty) {
      warnings.add(
        AnalysisWarning(
          type: WarningType.allergen,
          title: 'Common Allergens Present',
          message:
              'This food contains common pet allergens: ${allergens.map((e) => e.name).join(', ')}',
          action:
              'Monitor your pet for allergic reactions. Consider alternatives if your pet has known allergies.',
        ),
      );
    }

    // Quality warnings
    bool hasFillers = ingredients.any(
      (i) =>
          i.toLowerCase().contains('corn') ||
          i.toLowerCase().contains('wheat') ||
          i.toLowerCase().contains('by-product'),
    );

    if (hasFillers) {
      warnings.add(
        AnalysisWarning(
          type: WarningType.quality,
          title: 'Low Quality Ingredients',
          message:
              'This food contains fillers and by-products that provide poor nutritional value.',
          action:
              'Consider switching to a higher quality food with whole meat proteins.',
        ),
      );
    }

    return warnings;
  }

  double _calculateSafetyScore(
    List<HarmfulIngredient> harmful,
    List<AllergenInfo> allergens,
    int totalIngredients,
  ) {
    double score = 100.0;

    // Deduct points for harmful ingredients
    for (var ingredient in harmful) {
      switch (ingredient.harmLevel) {
        case HarmLevel.dangerous:
          score -= 30;
          break;
        case HarmLevel.moderate:
          score -= 15;
          break;
        case HarmLevel.mild:
          score -= 5;
          break;
      }
    }

    // Deduct points for allergens
    score -= allergens.length * 3;

    return score.clamp(0, 100);
  }

  String _generateRecommendation(
    double safetyScore,
    List<HarmfulIngredient> harmful,
  ) {
    if (harmful.any((h) => h.harmLevel == HarmLevel.dangerous)) {
      return 'AVOID - Contains toxic ingredients that are dangerous for pets';
    } else if (safetyScore >= 80) {
      return 'GOOD - This food appears safe for most pets';
    } else if (safetyScore >= 60) {
      return 'CAUTION - Contains some concerning ingredients, monitor your pet';
    } else {
      return 'NOT RECOMMENDED - Contains multiple problematic ingredients';
    }
  }

  Future<List<String>> extractTextFromImage(String imagePath) async {
    // This would integrate with Google ML Kit for text recognition
    // For now, returning a mock result
    await Future.delayed(const Duration(seconds: 2));

    // Mock extracted text that would come from image processing
    return [
      'INGREDIENTS: Chicken meal, brown rice, corn, chicken fat, wheat gluten, natural flavors, dried beet pulp, fish oil, vitamins, minerals, artificial colors',
    ];
  }

  List<String> parseIngredients(String extractedText) {
    // Find ingredients section
    String ingredientsText = extractedText.toLowerCase();

    if (ingredientsText.contains('ingredients:')) {
      ingredientsText = ingredientsText.split('ingredients:')[1];
    }

    // Split by common separators and clean up
    List<String> ingredients = ingredientsText
        .split(RegExp(r'[,;]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // Remove any non-ingredient text
    ingredients = ingredients.where((ingredient) {
      return !ingredient.contains('guaranteed analysis') &&
          !ingredient.contains('crude protein') &&
          !ingredient.contains('%') &&
          ingredient.length > 2;
    }).toList();

    return ingredients;
  }
}

enum HarmLevel { mild, moderate, dangerous }

enum AllergenType { protein, grain, additive }

enum WarningType { dangerous, allergen, quality }

class HarmfulIngredient {
  final String name;
  final HarmLevel harmLevel;
  final String description;
  final List<String> affectedAnimals;
  final List<String> symptoms;

  HarmfulIngredient({
    required this.name,
    required this.harmLevel,
    required this.description,
    required this.affectedAnimals,
    required this.symptoms,
  });
}

class AllergenInfo {
  final String name;
  final AllergenType type;
  final String description;
  final List<String> alternatives;

  AllergenInfo({
    required this.name,
    required this.type,
    required this.description,
    required this.alternatives,
  });
}

class AnalysisWarning {
  final WarningType type;
  final String title;
  final String message;
  final String action;

  AnalysisWarning({
    required this.type,
    required this.title,
    required this.message,
    required this.action,
  });
}

class FoodAnalysisResult {
  final List<String> ingredients;
  final List<HarmfulIngredient> harmfulIngredients;
  final List<AllergenInfo> allergens;
  final List<String> goodIngredients;
  final List<AnalysisWarning> warnings;
  final double safetyScore;
  final String recommendation;

  FoodAnalysisResult({
    required this.ingredients,
    required this.harmfulIngredients,
    required this.allergens,
    required this.goodIngredients,
    required this.warnings,
    required this.safetyScore,
    required this.recommendation,
  });
}
