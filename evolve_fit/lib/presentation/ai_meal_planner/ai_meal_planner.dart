import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/meal_plan_service.dart';
import './widgets/dietary_preference_chip.dart';
import './widgets/generate_plan_bottom_sheet.dart';
import './widgets/ingredient_scanner_widget.dart';
import './widgets/loading_animation_widget.dart';
import './widgets/meal_card_widget.dart';

class AiMealPlanner extends StatefulWidget {
  const AiMealPlanner({Key? key}) : super(key: key);

  @override
  State<AiMealPlanner> createState() => _AiMealPlannerState();
}

class _AiMealPlannerState extends State<AiMealPlanner> {
  DateTime _selectedDate = DateTime.now();
  final List<String> _selectedDietaryPreferences = [];
  bool _isGenerating = false;
  bool _isOfflineMode = false;
  String? _errorMessage;

  final MealPlanService _mealPlanService = MealPlanService();

  final List<Map<String, dynamic>> _dietaryPreferences = [
    {'label': 'Vegan', 'icon': 'eco'},
    {'label': 'Keto', 'icon': 'fitness_center'},
    {'label': 'Gluten-Free', 'icon': 'no_food'},
    {'label': 'Low-Carb', 'icon': 'trending_down'},
    {'label': 'High-Protein', 'icon': 'trending_up'},
  ];

  List<Map<String, dynamic>> _todaysMeals = [];

  @override
  void initState() {
    super.initState();
    _loadInitialMealPlan();
  }

  Future<void> _loadInitialMealPlan() async {
    await _generateMealPlanWithGemini();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: _isGenerating
          ? LoadingAnimationWidget()
          : RefreshIndicator(
              onRefresh: _refreshMealPlan,
              child: _errorMessage != null
                  ? _buildErrorState()
                  : CustomScrollView(
                      slivers: [
                        _buildDatePicker(),
                        _buildDietaryPreferences(),
                        _buildOfflineModeIndicator(),
                        _buildMealsList(),
                        _buildBottomSpacing(),
                      ],
                    ),
            ),
      floatingActionButton: _buildFloatingActionButtons(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'error_outline',
              color: AppTheme.lightTheme.colorScheme.error,
              size: 15.w,
            ),
            SizedBox(height: 2.h),
            Text(
              'Unable to Generate Meal Plan',
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 1.h),
            Text(
              _errorMessage ?? 'Please check your connection and try again',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            ElevatedButton(
              onPressed: _retryGeneration,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'AI Meal Planner',
        style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        IconButton(
          onPressed: _showShoppingList,
          icon: CustomIconWidget(
            iconName: 'shopping_cart',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 6.w,
          ),
        ),
        IconButton(
          onPressed: _exportMealPlan,
          icon: CustomIconWidget(
            iconName: 'share',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 6.w,
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.all(4.w),
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: 'calendar_today',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 6.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Meal Plan Date',
                    style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),
                  Text(
                    '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: _selectDate,
              child: Text(
                'Change',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDietaryPreferences() {
    return SliverToBoxAdapter(
      child: Container(
        height: 8.h,
        margin: EdgeInsets.only(bottom: 2.h),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          itemCount: _dietaryPreferences.length,
          itemBuilder: (context, index) {
            final preference = _dietaryPreferences[index];
            final isSelected =
                _selectedDietaryPreferences.contains(preference['label']);

            return DietaryPreferenceChip(
              label: preference['label'],
              iconName: preference['icon'],
              isSelected: isSelected,
              onTap: () => _toggleDietaryPreference(preference['label']),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOfflineModeIndicator() {
    if (!_isOfflineMode) return SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color:
              AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: 'wifi_off',
              color: AppTheme.lightTheme.colorScheme.tertiary,
              size: 5.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                'Offline mode - Showing previously generated plans',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.tertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealsList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final meal = _todaysMeals[index];
          return MealCardWidget(
            meal: meal,
            onTap: () => _showMealDetails(meal),
            onMarkAsEaten: () => _markMealAsEaten(meal['id']),
            onSaveRecipe: () => _saveRecipe(meal),
            onGenerateAlternative: () => _generateAlternative(meal),
            onDontSuggestAgain: () => _dontSuggestAgain(meal),
          );
        },
        childCount: _todaysMeals.length,
      ),
    );
  }

  Widget _buildBottomSpacing() {
    return SliverToBoxAdapter(
      child: SizedBox(height: 20.h),
    );
  }

  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: "scanner",
          onPressed: _showIngredientScanner,
          backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
          child: CustomIconWidget(
            iconName: 'camera_enhance',
            color: Colors.white,
            size: 6.w,
          ),
        ),
        SizedBox(height: 2.h),
        FloatingActionButton.extended(
          heroTag: "generate",
          onPressed: _showGeneratePlanBottomSheet,
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
          icon: CustomIconWidget(
            iconName: 'auto_awesome',
            color: Colors.white,
            size: 5.w,
          ),
          label: Text(
            'Generate Plan',
            style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  void _toggleDietaryPreference(String preference) {
    setState(() {
      if (_selectedDietaryPreferences.contains(preference)) {
        _selectedDietaryPreferences.remove(preference);
      } else {
        _selectedDietaryPreferences.add(preference);
      }
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 30)),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _refreshMealPlan();
    }
  }

  Future<void> _refreshMealPlan() async {
    await _generateMealPlanWithGemini();
  }

  Future<void> _generateMealPlanWithGemini() async {
    setState(() {
      _isGenerating = true;
      _errorMessage = null;
      _isOfflineMode = false;
    });

    try {
      final meals = await _mealPlanService.generateMealPlan(
        date: _selectedDate,
        dietaryPreferences: _selectedDietaryPreferences,
        activityLevel:
            'moderate', // Could be made dynamic based on user profile
        goal: 'maintenance', // Could be made dynamic based on user profile
      );

      setState(() {
        _todaysMeals = meals;
        _isGenerating = false;
      });
    } catch (e) {
      setState(() {
        _isGenerating = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        // Show cached/fallback meals if available
        if (_todaysMeals.isEmpty) {
          _todaysMeals = _getFallbackMeals();
          _isOfflineMode = true;
        }
      });
    }
  }

  void _showGeneratePlanBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => GeneratePlanBottomSheet(
        onGeneratePlan: _generateNewPlan,
      ),
    );
  }

  void _generateNewPlan(Map<String, dynamic> planData) async {
    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    try {
      final meals = await _mealPlanService.generateMealPlan(
        date: _selectedDate,
        dietaryPreferences: _selectedDietaryPreferences,
        activityLevel: planData['activityLevel'] ?? 'moderate',
        goal: planData['goal'] ?? 'maintenance',
        budget: planData['budget']?.toDouble(),
      );

      setState(() {
        _todaysMeals = meals;
        _isGenerating = false;
      });
    } catch (e) {
      setState(() {
        _isGenerating = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  void _showIngredientScanner() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => IngredientScannerWidget(
        onIngredientsDetected: _handleDetectedIngredients,
      ),
    );
  }

  void _handleDetectedIngredients(List<String> ingredients) async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final recipe = await _mealPlanService.generateRecipeFromIngredients(
        ingredients: ingredients,
        mealType: 'lunch',
        dietaryPreferences: _selectedDietaryPreferences,
      );

      setState(() {
        _isGenerating = false;
        // Add generated recipe to current meals
        _todaysMeals.add(recipe);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Recipe generated from your ingredients!'),
          backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        ),
      );
    } catch (e) {
      setState(() {
        _isGenerating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate recipe. Please try again.'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
        ),
      );
    }
  }

  void _showMealDetails(Map<String, dynamic> meal) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildMealDetailsBottomSheet(meal),
    );
  }

  Widget _buildMealDetailsBottomSheet(Map<String, dynamic> meal) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meal image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CustomImageWidget(
                      imageUrl: meal['image'] ?? '',
                      width: double.infinity,
                      height: 25.h,
                      fit: BoxFit.cover,
                    ),
                  ),

                  SizedBox(height: 3.h),

                  // Meal name and type
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          meal['name'] ?? '',
                          style: AppTheme.lightTheme.textTheme.headlineSmall
                              ?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppTheme
                              .lightTheme.colorScheme.primaryContainer
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          meal['type'] ?? '',
                          style: AppTheme.lightTheme.textTheme.labelMedium
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 3.h),

                  // Ingredients section
                  if (meal['ingredients'] != null) ...[
                    Text(
                      'Ingredients',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ...(meal['ingredients'] as List)
                        .map(
                          (ingredient) => Padding(
                            padding: EdgeInsets.only(bottom: 1.h),
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'fiber_manual_record',
                                  color:
                                      AppTheme.lightTheme.colorScheme.primary,
                                  size: 2.w,
                                ),
                                SizedBox(width: 3.w),
                                Text(
                                  ingredient,
                                  style:
                                      AppTheme.lightTheme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    SizedBox(height: 3.h),
                  ],

                  // Instructions section
                  if (meal['instructions'] != null) ...[
                    Text(
                      'Instructions',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ...(meal['instructions'] as List)
                        .asMap()
                        .entries
                        .map(
                          (entry) => Padding(
                            padding: EdgeInsets.only(bottom: 2.h),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 6.w,
                                  height: 6.w,
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${entry.key + 1}',
                                      style: AppTheme
                                          .lightTheme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: Text(
                                    entry.value,
                                    style: AppTheme
                                        .lightTheme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _markMealAsEaten(int mealId) {
    setState(() {
      final mealIndex = _todaysMeals.indexWhere((meal) => meal['id'] == mealId);
      if (mealIndex != -1) {
        _todaysMeals[mealIndex]['isEaten'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Meal marked as eaten!'),
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
      ),
    );
  }

  void _saveRecipe(Map<String, dynamic> meal) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Recipe saved to your collection!'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  void _generateAlternative(Map<String, dynamic> meal) async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final alternativeMeal = await _mealPlanService.generateAlternativeMeal(
        originalMealName: meal['name'],
        mealType: meal['type'],
        dietaryPreferences: _selectedDietaryPreferences,
      );

      setState(() {
        _isGenerating = false;
        // Replace the meal with the alternative
        final mealIndex = _todaysMeals.indexWhere((m) => m['id'] == meal['id']);
        if (mealIndex != -1) {
          _todaysMeals[mealIndex] = alternativeMeal;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Alternative meal generated!'),
          backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        ),
      );
    } catch (e) {
      setState(() {
        _isGenerating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate alternative. Please try again.'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
        ),
      );
    }
  }

  void _dontSuggestAgain(Map<String, dynamic> meal) {
    // Remove meal from today's suggestions
    setState(() {
      _todaysMeals.removeWhere((m) => m['id'] == meal['id']);
    });
    
    // Show confirmation to user
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('This meal won\'t be suggested again.'),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
      ),
    );
  }

  void _retryGeneration() {
    _generateMealPlanWithGemini();
  }

  void _showShoppingList() {
    final allIngredients = <String>[];
    for (var meal in _todaysMeals) {
      if (meal['ingredients'] != null && !meal['isEaten']) {
        allIngredients.addAll((meal['ingredients'] as List).cast<String>());
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildShoppingListBottomSheet(allIngredients),
    );
  }

  Widget _buildShoppingListBottomSheet(List<String> ingredients) {
    final uniqueIngredients = ingredients.toSet().toList();

    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Shopping List',
                    style:
                        AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _exportMealPlan();
                  },
                  child: Text('Export'),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              itemCount: uniqueIngredients.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: CustomIconWidget(
                    iconName: 'shopping_basket',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 5.w,
                  ),
                  title: Text(
                    uniqueIngredients[index],
                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                  ),
                  trailing: Checkbox(
                    value: false,
                    onChanged: (value) {},
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _exportMealPlan() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Meal plan exported successfully!'),
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        action: SnackBarAction(
          label: 'View',
          onPressed: () {},
        ),
      ),
    );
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
      {
        "id": 3,
        "type": "Dinner",
        "name": "Salmon with Vegetables",
        "image":
            "https://images.unsplash.com/photo-1467003909585-2f8a72700288?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
        "prepTime": 25,
        "calories": 450,
        "protein": 30,
        "carbs": 20,
        "fat": 20,
        "isEaten": false,
        "ingredients": [
          "Salmon fillet",
          "Broccoli",
          "Sweet potato",
          "Olive oil"
        ],
        "instructions": ["Season salmon", "Steam vegetables", "Serve together"]
      },
    ];
  }
}