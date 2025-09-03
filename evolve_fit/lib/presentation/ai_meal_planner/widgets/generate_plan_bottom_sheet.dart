import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class GeneratePlanBottomSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onGeneratePlan;

  const GeneratePlanBottomSheet({
    Key? key,
    required this.onGeneratePlan,
  }) : super(key: key);

  @override
  State<GeneratePlanBottomSheet> createState() =>
      _GeneratePlanBottomSheetState();
}

class _GeneratePlanBottomSheetState extends State<GeneratePlanBottomSheet> {
  double _budgetValue = 50.0;
  final TextEditingController _ingredientsController = TextEditingController();
  final List<String> _selectedCuisines = [];

  final List<Map<String, String>> _cuisineOptions = [
    {'name': 'Italian', 'icon': 'restaurant'},
    {'name': 'Asian', 'icon': 'ramen_dining'},
    {'name': 'Mexican', 'icon': 'local_dining'},
    {'name': 'Mediterranean', 'icon': 'eco'},
    {'name': 'American', 'icon': 'fastfood'},
    {'name': 'Indian', 'icon': 'curry'},
  ];

  @override
  void dispose() {
    _ingredientsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85.h,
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
                    'Generate New Meal Plan',
                    style:
                        AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.7),
                    size: 6.w,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Budget slider
                  _buildSectionTitle('Weekly Budget'),
                  SizedBox(height: 2.h),
                  Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primaryContainer
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Budget Range',
                              style: AppTheme.lightTheme.textTheme.bodyMedium,
                            ),
                            Text(
                              '\$${_budgetValue.toInt()}',
                              style: AppTheme.lightTheme.textTheme.titleMedium
                                  ?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape:
                                RoundSliderThumbShape(enabledThumbRadius: 8),
                          ),
                          child: Slider(
                            value: _budgetValue,
                            min: 20,
                            max: 200,
                            divisions: 18,
                            onChanged: (value) {
                              setState(() {
                                _budgetValue = value;
                              });
                            },
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '\$20',
                              style: AppTheme.lightTheme.textTheme.labelSmall,
                            ),
                            Text(
                              '\$200',
                              style: AppTheme.lightTheme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 4.h),

                  // Available ingredients
                  _buildSectionTitle('Available Ingredients'),
                  SizedBox(height: 2.h),
                  TextField(
                    controller: _ingredientsController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText:
                          'Enter ingredients you have available (e.g., chicken, rice, broccoli, olive oil)',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(3.w),
                        child: CustomIconWidget(
                          iconName: 'kitchen',
                          color: AppTheme.lightTheme.colorScheme.primary,
                          size: 5.w,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 4.h),

                  // Cuisine preferences
                  _buildSectionTitle('Cuisine Preferences'),
                  SizedBox(height: 2.h),
                  Wrap(
                    spacing: 2.w,
                    runSpacing: 1.h,
                    children: _cuisineOptions.map((cuisine) {
                      final isSelected =
                          _selectedCuisines.contains(cuisine['name']);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedCuisines.remove(cuisine['name']);
                            } else {
                              _selectedCuisines.add(cuisine['name']!);
                            }
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 1.5.h),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.lightTheme.colorScheme.primary
                                : AppTheme.lightTheme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.lightTheme.colorScheme.primary
                                  : AppTheme.lightTheme.colorScheme.outline
                                      .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomIconWidget(
                                iconName: cuisine['icon']!,
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.lightTheme.colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                size: 4.w,
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                cuisine['name']!,
                                style: AppTheme.lightTheme.textTheme.labelMedium
                                    ?.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : AppTheme
                                          .lightTheme.colorScheme.onSurface,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  SizedBox(height: 6.h),
                ],
              ),
            ),
          ),

          // Generate button
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                ),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final planData = {
                    'budget': _budgetValue,
                    'ingredients': _ingredientsController.text,
                    'cuisines': _selectedCuisines,
                  };
                  Navigator.pop(context);
                  widget.onGeneratePlan(planData);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName: 'auto_awesome',
                      color: Colors.white,
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Generate AI Meal Plan',
                      style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
