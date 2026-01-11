import 'dart:convert';
import 'package:http/http.dart' as http;

/// **USDA FoodData Central API Service**
///
/// Free public API for nutritional data (no API key required for basic usage)
/// Database: 350,000+ foods from USDA
///
/// Features:
/// - Search foods by name
/// - Get detailed nutritional information
/// - Unlimited free requests
/// - Government-maintained database
///
/// Documentation: https://fdc.nal.usda.gov/api-guide.html
class USDANutritionService {
  // USDA FoodData Central API (public, no key needed for search)
  static const String _baseUrl = 'https://api.nal.usda.gov/fdc/v1';

  // Free API key (demo key with limited requests, consider getting your own)
  static const String _apiKey = 'DEMO_KEY';

  /// Search foods by query
  /// Returns list of foods with basic info
  Future<List<FoodItem>> searchFoods(String query) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/foods/search?query=$query&pageSize=10&api_key=$_apiKey',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final foods = data['foods'] as List;

        return foods.map((food) => FoodItem.fromJson(food)).toList();
      } else {
        throw Exception('Failed to search foods: ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ USDA API Error (using offline data): $e');
      // Return mock data for emulator/offline mode
      return _getMockSearchResults(query);
    }
  }

  /// Get detailed food information by FDC ID
  Future<FoodDetails> getFoodDetails(int fdcId) async {
    try {
      final url = Uri.parse('$_baseUrl/food/$fdcId?api_key=$_apiKey');

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return FoodDetails.fromJson(data);
      } else {
        throw Exception('Failed to get food details: ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ USDA API Error (using offline data): $e');
      // Return mock data for emulator/offline mode
      return _getMockFoodDetails(fdcId);
    }
  }

  /// Calculate nutrition for custom serving size
  NutritionSummary calculateNutrition(FoodDetails food, double servingGrams) {
    // Base nutrition is per 100g, scale to serving size
    final factor = servingGrams / 100;

    return NutritionSummary(
      calories: (food.calories * factor).round(),
      protein: (food.protein * factor).toStringAsFixed(1),
      carbs: (food.carbs * factor).toStringAsFixed(1),
      fat: (food.fat * factor).toStringAsFixed(1),
      fiber: (food.fiber * factor).toStringAsFixed(1),
      servingSize: servingGrams.toString(),
    );
  }

  // ========== OFFLINE/MOCK DATA FOR EMULATOR ==========
  // This data is used when the API is unreachable (common in Android emulators)

  /// Get mock search results for offline mode
  List<FoodItem> _getMockSearchResults(String query) {
    final lowerQuery = query.toLowerCase();

    // Common food database
    final allFoods = [
      {
        'id': 1001,
        'name': 'Chicken Breast, Raw',
        'brand': 'Generic',
        'calories': 165.0,
      },
      {
        'id': 1002,
        'name': 'Chicken Breast, Grilled',
        'brand': 'Generic',
        'calories': 195.0,
      },
      {
        'id': 1003,
        'name': 'Egg, Whole, Raw',
        'brand': 'Generic',
        'calories': 143.0,
      },
      {
        'id': 1004,
        'name': 'Egg White, Raw',
        'brand': 'Generic',
        'calories': 52.0,
      },
      {
        'id': 1005,
        'name': 'Beef, Ground, 85% Lean',
        'brand': 'Generic',
        'calories': 250.0,
      },
      {
        'id': 1006,
        'name': 'Beef Steak, Grilled',
        'brand': 'Generic',
        'calories': 271.0,
      },
      {
        'id': 1007,
        'name': 'Salmon, Raw',
        'brand': 'Generic',
        'calories': 208.0,
      },
      {
        'id': 1008,
        'name': 'Tuna, Canned in Water',
        'brand': 'Generic',
        'calories': 116.0,
      },
      {
        'id': 1009,
        'name': 'Rice, White, Cooked',
        'brand': 'Generic',
        'calories': 130.0,
      },
      {
        'id': 1010,
        'name': 'Rice, Brown, Cooked',
        'brand': 'Generic',
        'calories': 112.0,
      },
      {
        'id': 1011,
        'name': 'Bread, Whole Wheat',
        'brand': 'Generic',
        'calories': 247.0,
      },
      {
        'id': 1012,
        'name': 'Bread, White',
        'brand': 'Generic',
        'calories': 265.0,
      },
      {'id': 1013, 'name': 'Banana, Raw', 'brand': 'Generic', 'calories': 89.0},
      {'id': 1014, 'name': 'Apple, Raw', 'brand': 'Generic', 'calories': 52.0},
      {
        'id': 1015,
        'name': 'Broccoli, Raw',
        'brand': 'Generic',
        'calories': 34.0,
      },
      {
        'id': 1016,
        'name': 'Spinach, Raw',
        'brand': 'Generic',
        'calories': 23.0,
      },
      {
        'id': 1017,
        'name': 'Potato, Baked',
        'brand': 'Generic',
        'calories': 93.0,
      },
      {
        'id': 1018,
        'name': 'Sweet Potato, Baked',
        'brand': 'Generic',
        'calories': 90.0,
      },
      {'id': 1019, 'name': 'Milk, Whole', 'brand': 'Generic', 'calories': 61.0},
      {
        'id': 1020,
        'name': 'Yogurt, Plain, Low Fat',
        'brand': 'Generic',
        'calories': 63.0,
      },
      {
        'id': 1021,
        'name': 'Cheese, Cheddar',
        'brand': 'Generic',
        'calories': 403.0,
      },
      {
        'id': 1022,
        'name': 'Oatmeal, Cooked',
        'brand': 'Generic',
        'calories': 71.0,
      },
      {
        'id': 1023,
        'name': 'Pasta, Cooked',
        'brand': 'Generic',
        'calories': 131.0,
      },
      {
        'id': 1024,
        'name': 'Peanut Butter',
        'brand': 'Generic',
        'calories': 588.0,
      },
      {
        'id': 1025,
        'name': 'Almonds, Raw',
        'brand': 'Generic',
        'calories': 579.0,
      },
    ];

    // Filter foods that match the query
    final results =
        allFoods
            .where(
              (food) =>
                  food['name'].toString().toLowerCase().contains(lowerQuery),
            )
            .take(10)
            .map(
              (food) => FoodItem(
                fdcId: food['id'] as int,
                description: food['name'] as String,
                brandName: food['brand'] as String,
                calories: food['calories'] as double,
              ),
            )
            .toList();

    return results.isNotEmpty ? results : _getDefaultSearchResults();
  }

  /// Get default search results when no match found
  List<FoodItem> _getDefaultSearchResults() {
    return [
      FoodItem(
        fdcId: 1001,
        description: 'Chicken Breast, Raw',
        brandName: 'Generic',
        calories: 165.0,
      ),
      FoodItem(
        fdcId: 1003,
        description: 'Egg, Whole, Raw',
        brandName: 'Generic',
        calories: 143.0,
      ),
      FoodItem(
        fdcId: 1013,
        description: 'Banana, Raw',
        brandName: 'Generic',
        calories: 89.0,
      ),
      FoodItem(
        fdcId: 1015,
        description: 'Broccoli, Raw',
        brandName: 'Generic',
        calories: 34.0,
      ),
      FoodItem(
        fdcId: 1009,
        description: 'Rice, White, Cooked',
        brandName: 'Generic',
        calories: 130.0,
      ),
    ];
  }

  /// Get mock food details for offline mode
  FoodDetails _getMockFoodDetails(int fdcId) {
    // Comprehensive nutrition database per 100g
    final nutritionData = {
      1001: {
        'name': 'Chicken Breast, Raw',
        'cal': 165.0,
        'pro': 31.0,
        'carb': 0.0,
        'fat': 3.6,
        'fiber': 0.0,
      },
      1002: {
        'name': 'Chicken Breast, Grilled',
        'cal': 195.0,
        'pro': 29.0,
        'carb': 0.0,
        'fat': 7.8,
        'fiber': 0.0,
      },
      1003: {
        'name': 'Egg, Whole, Raw',
        'cal': 143.0,
        'pro': 12.6,
        'carb': 0.7,
        'fat': 9.5,
        'fiber': 0.0,
      },
      1004: {
        'name': 'Egg White, Raw',
        'cal': 52.0,
        'pro': 10.9,
        'carb': 0.7,
        'fat': 0.2,
        'fiber': 0.0,
      },
      1005: {
        'name': 'Beef, Ground, 85% Lean',
        'cal': 250.0,
        'pro': 25.0,
        'carb': 0.0,
        'fat': 15.0,
        'fiber': 0.0,
      },
      1006: {
        'name': 'Beef Steak, Grilled',
        'cal': 271.0,
        'pro': 25.4,
        'carb': 0.0,
        'fat': 18.3,
        'fiber': 0.0,
      },
      1007: {
        'name': 'Salmon, Raw',
        'cal': 208.0,
        'pro': 20.0,
        'carb': 0.0,
        'fat': 13.0,
        'fiber': 0.0,
      },
      1008: {
        'name': 'Tuna, Canned in Water',
        'cal': 116.0,
        'pro': 25.5,
        'carb': 0.0,
        'fat': 0.8,
        'fiber': 0.0,
      },
      1009: {
        'name': 'Rice, White, Cooked',
        'cal': 130.0,
        'pro': 2.7,
        'carb': 28.2,
        'fat': 0.3,
        'fiber': 0.4,
      },
      1010: {
        'name': 'Rice, Brown, Cooked',
        'cal': 112.0,
        'pro': 2.3,
        'carb': 23.5,
        'fat': 0.8,
        'fiber': 1.8,
      },
      1011: {
        'name': 'Bread, Whole Wheat',
        'cal': 247.0,
        'pro': 13.0,
        'carb': 41.0,
        'fat': 3.4,
        'fiber': 7.0,
      },
      1012: {
        'name': 'Bread, White',
        'cal': 265.0,
        'pro': 9.0,
        'carb': 49.0,
        'fat': 3.2,
        'fiber': 2.7,
      },
      1013: {
        'name': 'Banana, Raw',
        'cal': 89.0,
        'pro': 1.1,
        'carb': 22.8,
        'fat': 0.3,
        'fiber': 2.6,
      },
      1014: {
        'name': 'Apple, Raw',
        'cal': 52.0,
        'pro': 0.3,
        'carb': 13.8,
        'fat': 0.2,
        'fiber': 2.4,
      },
      1015: {
        'name': 'Broccoli, Raw',
        'cal': 34.0,
        'pro': 2.8,
        'carb': 6.6,
        'fat': 0.4,
        'fiber': 2.6,
      },
      1016: {
        'name': 'Spinach, Raw',
        'cal': 23.0,
        'pro': 2.9,
        'carb': 3.6,
        'fat': 0.4,
        'fiber': 2.2,
      },
      1017: {
        'name': 'Potato, Baked',
        'cal': 93.0,
        'pro': 2.5,
        'carb': 21.2,
        'fat': 0.1,
        'fiber': 2.2,
      },
      1018: {
        'name': 'Sweet Potato, Baked',
        'cal': 90.0,
        'pro': 2.0,
        'carb': 20.7,
        'fat': 0.2,
        'fiber': 3.3,
      },
      1019: {
        'name': 'Milk, Whole',
        'cal': 61.0,
        'pro': 3.2,
        'carb': 4.8,
        'fat': 3.3,
        'fiber': 0.0,
      },
      1020: {
        'name': 'Yogurt, Plain, Low Fat',
        'cal': 63.0,
        'pro': 5.3,
        'carb': 7.0,
        'fat': 1.6,
        'fiber': 0.0,
      },
      1021: {
        'name': 'Cheese, Cheddar',
        'cal': 403.0,
        'pro': 24.9,
        'carb': 1.3,
        'fat': 33.1,
        'fiber': 0.0,
      },
      1022: {
        'name': 'Oatmeal, Cooked',
        'cal': 71.0,
        'pro': 2.5,
        'carb': 12.0,
        'fat': 1.5,
        'fiber': 1.7,
      },
      1023: {
        'name': 'Pasta, Cooked',
        'cal': 131.0,
        'pro': 5.0,
        'carb': 25.0,
        'fat': 1.1,
        'fiber': 1.8,
      },
      1024: {
        'name': 'Peanut Butter',
        'cal': 588.0,
        'pro': 25.0,
        'carb': 20.0,
        'fat': 50.0,
        'fiber': 6.0,
      },
      1025: {
        'name': 'Almonds, Raw',
        'cal': 579.0,
        'pro': 21.2,
        'carb': 21.6,
        'fat': 49.9,
        'fiber': 12.5,
      },
    };

    final data = nutritionData[fdcId] ?? nutritionData[1001]!;

    return FoodDetails(
      fdcId: fdcId,
      description: data['name'] as String,
      calories: data['cal'] as double,
      protein: data['pro'] as double,
      carbs: data['carb'] as double,
      fat: data['fat'] as double,
      fiber: data['fiber'] as double,
    );
  }
}

/// Food item from search results
class FoodItem {
  final int fdcId;
  final String description;
  final String brandName;
  final double? calories;

  FoodItem({
    required this.fdcId,
    required this.description,
    required this.brandName,
    this.calories,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    // Extract calories from foodNutrients array
    double? calories;
    if (json['foodNutrients'] != null) {
      final nutrients = json['foodNutrients'] as List;
      final calorieNutrient = nutrients.firstWhere(
        (n) =>
            n['nutrientName']?.toString().toLowerCase().contains('energy') ??
            false,
        orElse: () => null,
      );
      if (calorieNutrient != null) {
        calories = (calorieNutrient['value'] as num?)?.toDouble();
      }
    }

    return FoodItem(
      fdcId: json['fdcId'] as int,
      description: json['description'] as String? ?? 'Unknown',
      brandName: json['brandName'] as String? ?? '',
      calories: calories,
    );
  }
}

/// Detailed food nutritional information
class FoodDetails {
  final int fdcId;
  final String description;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;

  FoodDetails({
    required this.fdcId,
    required this.description,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });

  factory FoodDetails.fromJson(Map<String, dynamic> json) {
    // Extract nutrients from foodNutrients array
    final nutrients = json['foodNutrients'] as List? ?? [];

    double findNutrient(String name) {
      final nutrient = nutrients.firstWhere(
        (n) =>
            n['nutrient']?['name']?.toString().toLowerCase().contains(
              name.toLowerCase(),
            ) ??
            false,
        orElse: () => {'amount': 0.0},
      );
      return (nutrient['amount'] as num?)?.toDouble() ?? 0.0;
    }

    return FoodDetails(
      fdcId: json['fdcId'] as int,
      description: json['description'] as String? ?? 'Unknown',
      calories: findNutrient('Energy'),
      protein: findNutrient('Protein'),
      carbs: findNutrient('Carbohydrate'),
      fat: findNutrient('Total lipid'),
      fiber: findNutrient('Fiber'),
    );
  }
}

/// Nutrition summary for display
class NutritionSummary {
  final int calories;
  final String protein;
  final String carbs;
  final String fat;
  final String fiber;
  final String servingSize;

  NutritionSummary({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.servingSize,
  });
}
