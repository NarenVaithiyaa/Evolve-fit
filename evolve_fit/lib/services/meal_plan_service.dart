import 'dart:convert';
import '../services/gemini_service.dart';
import '../services/gemini_client.dart';

class MealPlanService {
  static final MealPlanService _instance = MealPlanService._internal();
  late final GeminiClient _geminiClient;

  factory MealPlanService() {
    return _instance;
  }

  MealPlanService._internal() {
    final service = GeminiService();
    _geminiClient = GeminiClient(service.dio, service.authApiKey);
  }

  Future<List<Map<String, dynamic>>> generateMealPlan({
    required DateTime date,
    required List<String> dietaryPreferences,
    required String activityLevel,
    required String goal,
    double? budget,
    List<String>? allergies,
  }) async {
    try {
      final prompt = _buildMealPlanPrompt(
        date: date,
        dietaryPreferences: dietaryPreferences,
        activityLevel: activityLevel,
        goal: goal,
        budget: budget,
        allergies: allergies,
      );

      final message = Message(role: 'user', content: prompt);
      final response = await _geminiClient.createChat(
        messages: [message],
        model: 'gemini-1.5-flash-002',
        maxTokens: 2048,
        temperature: 0.7,
      );

      return _parseMealPlanResponse(response.text);
    } on GeminiException catch (e) {
      throw Exception('Failed to generate meal plan: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error generating meal plan: $e');
    }
  }

  Future<Map<String, dynamic>> generateRecipeFromIngredients({
    required List<String> ingredients,
    required String mealType,
    List<String>? dietaryPreferences,
    String? cuisinePreference,
  }) async {
    try {
      final prompt = _buildRecipePrompt(
        ingredients: ingredients,
        mealType: mealType,
        dietaryPreferences: dietaryPreferences,
        cuisinePreference: cuisinePreference,
      );

      final message = Message(role: 'user', content: prompt);
      final response = await _geminiClient.createChat(
        messages: [message],
        model: 'gemini-1.5-flash-002',
        maxTokens: 1024,
        temperature: 0.8,
      );

      return _parseRecipeResponse(response.text);
    } on GeminiException catch (e) {
      throw Exception('Failed to generate recipe: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error generating recipe: $e');
    }
  }

  Future<Map<String, dynamic>> generateAlternativeMeal({
    required String originalMealName,
    required String mealType,
    List<String>? dietaryPreferences,
    List<String>? dislikedIngredients,
  }) async {
    try {
      final prompt = _buildAlternativeMealPrompt(
        originalMealName: originalMealName,
        mealType: mealType,
        dietaryPreferences: dietaryPreferences,
        dislikedIngredients: dislikedIngredients,
      );

      final message = Message(role: 'user', content: prompt);
      final response = await _geminiClient.createChat(
        messages: [message],
        model: 'gemini-1.5-flash-002',
        maxTokens: 1024,
        temperature: 0.9,
      );

      return _parseRecipeResponse(response.text);
    } on GeminiException catch (e) {
      throw Exception('Failed to generate alternative meal: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error generating alternative meal: $e');
    }
  }

  String _buildMealPlanPrompt({
    required DateTime date,
    required List<String> dietaryPreferences,
    required String activityLevel,
    required String goal,
    double? budget,
    List<String>? allergies,
  }) {
    final dateStr = '${date.day}/${date.month}/${date.year}';
    final preferences = dietaryPreferences.join(', ');
    final allergyInfo = allergies?.isNotEmpty == true
        ? 'Allergies: ${allergies!.join(', ')}'
        : '';
    final budgetInfo = budget != null
        ? 'Monthly grocery budget: \$${budget.toStringAsFixed(2)}'
        : '';

    return '''
Create a complete daily meal plan for $dateStr with the following requirements:

USER PROFILE:
- Activity Level: $activityLevel
- Fitness Goal: $goal
- Dietary Preferences: $preferences
$allergyInfo
$budgetInfo

REQUIREMENTS:
- Generate exactly 4 meals: Breakfast, Lunch, Dinner, and Snack
- Include complete nutritional information (calories, protein, carbs, fat)
- Provide detailed ingredients list for each meal
- Include step-by-step cooking instructions
- Suggest preparation time for each meal
- Ensure meals align with the user's fitness goal and activity level

RESPONSE FORMAT (return as valid JSON):
{
  "meals": [
    {
      "id": 1,
      "type": "Breakfast",
      "name": "Meal Name",
      "image": "https://images.unsplash.com/photo-example.jpg",
      "prepTime": 15,
      "calories": 420,
      "protein": 18,
      "carbs": 32,
      "fat": 24,
      "isEaten": false,
      "ingredients": ["ingredient1", "ingredient2"],
      "instructions": ["step1", "step2"]
    }
  ]
}

Generate nutritionally balanced meals that support the user's $goal goal.
''';
  }

  String _buildRecipePrompt({
    required List<String> ingredients,
    required String mealType,
    List<String>? dietaryPreferences,
    String? cuisinePreference,
  }) {
    final ingredientsList = ingredients.join(', ');
    final preferences = dietaryPreferences?.join(', ') ?? '';
    final cuisine = cuisinePreference ?? 'any cuisine';

    return '''
Create a $mealType recipe using these available ingredients: $ingredientsList

REQUIREMENTS:
- Primary ingredients must come from the provided list
- Style: $cuisine
- Dietary preferences: $preferences
- Include complete nutritional information
- Provide detailed cooking instructions
- Suggest additional ingredients if needed (mark as optional)

RESPONSE FORMAT (return as valid JSON):
{
  "id": 1,
  "type": "$mealType",
  "name": "Recipe Name",
  "image": "https://images.unsplash.com/photo-example.jpg",
  "prepTime": 25,
  "calories": 520,
  "protein": 22,
  "carbs": 68,
  "fat": 16,
  "isEaten": false,
  "ingredients": ["ingredient1", "ingredient2"],
  "instructions": ["step1", "step2"]
}

Focus on creating a delicious and nutritious recipe.
''';
  }

  String _buildAlternativeMealPrompt({
    required String originalMealName,
    required String mealType,
    List<String>? dietaryPreferences,
    List<String>? dislikedIngredients,
  }) {
    final preferences = dietaryPreferences?.join(', ') ?? '';
    final dislikes = dislikedIngredients?.join(', ') ?? '';

    return '''
Create an alternative $mealType recipe that's different from "$originalMealName"

REQUIREMENTS:
- Must be a completely different recipe than the original
- Dietary preferences: $preferences
- Avoid these ingredients: $dislikes
- Similar nutritional profile to the original
- Include complete nutritional information
- Provide detailed cooking instructions

RESPONSE FORMAT (return as valid JSON):
{
  "id": 1,
  "type": "$mealType",
  "name": "Alternative Recipe Name",
  "image": "https://images.unsplash.com/photo-example.jpg",
  "prepTime": 25,
  "calories": 520,
  "protein": 22,
  "carbs": 68,
  "fat": 16,
  "isEaten": false,
  "ingredients": ["ingredient1", "ingredient2"],
  "instructions": ["step1", "step2"]
}

Create a nutritious and appealing alternative meal.
''';
  }

  List<Map<String, dynamic>> _parseMealPlanResponse(String response) {
    try {
      // Clean the response to extract JSON
      String cleanResponse = response.trim();

      // Find JSON boundaries
      int startIndex = cleanResponse.indexOf('{');
      int endIndex = cleanResponse.lastIndexOf('}') + 1;

      if (startIndex != -1 && endIndex > startIndex) {
        cleanResponse = cleanResponse.substring(startIndex, endIndex);
      }

      final parsed = jsonDecode(cleanResponse);

      if (parsed['meals'] != null) {
        return List<Map<String, dynamic>>.from(parsed['meals']);
      }

      // Fallback parsing if structure is different
      if (parsed is List) {
        return List<Map<String, dynamic>>.from(parsed);
      }

      throw Exception('Invalid meal plan format');
    } catch (e) {
      // Return fallback meals if parsing fails
      return _getFallbackMeals();
    }
  }

  Map<String, dynamic> _parseRecipeResponse(String response) {
    try {
      // Clean the response to extract JSON
      String cleanResponse = response.trim();

      // Find JSON boundaries
      int startIndex = cleanResponse.indexOf('{');
      int endIndex = cleanResponse.lastIndexOf('}') + 1;

      if (startIndex != -1 && endIndex > startIndex) {
        cleanResponse = cleanResponse.substring(startIndex, endIndex);
      }

      final parsed = jsonDecode(cleanResponse);
      return Map<String, dynamic>.from(parsed);
    } catch (e) {
      // Return fallback recipe if parsing fails
      return _getFallbackRecipe();
    }
  }

  List<Map<String, dynamic>> _getFallbackMeals() {
    return [
      {
        "id": 1,
        "type": "Breakfast",
        "name": "Healthy Oatmeal Bowl",
        "image":
            "https://images.unsplash.com/photo-1517686469429-8bdb88b9f907?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
        "prepTime": 10,
        "calories": 350,
        "protein": 12,
        "carbs": 45,
        "fat": 8,
        "isEaten": false,
        "ingredients": ["Oats", "Banana", "Almonds", "Honey", "Cinnamon"],
        "instructions": [
          "Cook oats with water",
          "Add sliced banana",
          "Top with almonds and honey"
        ]
      },
      {
        "id": 2,
        "type": "Lunch",
        "name": "Grilled Chicken Salad",
        "image":
            "https://images.unsplash.com/photo-1546793665-c74683f339c1?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
        "prepTime": 20,
        "calories": 400,
        "protein": 35,
        "carbs": 15,
        "fat": 18,
        "isEaten": false,
        "ingredients": [
          "Chicken breast",
          "Mixed greens",
          "Tomatoes",
          "Cucumber",
          "Olive oil"
        ],
        "instructions": [
          "Grill chicken breast",
          "Prepare salad vegetables",
          "Combine and dress with olive oil"
        ]
      },
    ];
  }

  Map<String, dynamic> _getFallbackRecipe() {
    return {
      "id": 1,
      "type": "Lunch",
      "name": "Simple Healthy Meal",
      "image":
          "https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "prepTime": 15,
      "calories": 300,
      "protein": 20,
      "carbs": 25,
      "fat": 10,
      "isEaten": false,
      "ingredients": ["Main protein", "Vegetables", "Healthy fats"],
      "instructions": [
        "Prepare ingredients",
        "Cook according to preference",
        "Serve balanced meal"
      ]
    };
  }
}
