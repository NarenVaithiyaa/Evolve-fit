import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ExerciseRecommendationsWidget extends StatelessWidget {
  final String equipmentName;
  final VoidCallback onClose;
  final Function(Map<String, dynamic>) onAddToWorkout;

  const ExerciseRecommendationsWidget({
    Key? key,
    required this.equipmentName,
    required this.onClose,
    required this.onAddToWorkout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> exercises =
        _getExercisesForEquipment(equipmentName);

    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 1.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Exercises for',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withValues(alpha: 0.7),
                        ),
                      ),
                      Text(
                        equipmentName,
                        style:
                            AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).textTheme.titleLarge?.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                    child: CustomIconWidget(
                      iconName: 'close',
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Exercise list
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              itemCount: exercises.length,
              separatorBuilder: (context, index) => SizedBox(height: 2.h),
              itemBuilder: (context, index) {
                final exercise = exercises[index];
                return _buildExerciseCard(context, exercise);
              },
            ),
          ),

          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(
      BuildContext context, Map<String, dynamic> exercise) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise['name'] as String,
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).textTheme.titleMedium?.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Row(
                      children: [
                        _buildDifficultyChip(
                            context, exercise['difficulty'] as String),
                        SizedBox(width: 2.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 2.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.primaryColor
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            exercise['muscleGroup'] as String,
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.lightTheme.primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => onAddToWorkout(exercise),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Add to Workout',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            exercise['description'] as String,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withValues(alpha: 0.8),
            ),
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: 'timer',
                color: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.color
                    ?.withValues(alpha: 0.6),
                size: 16,
              ),
              SizedBox(width: 1.w),
              Text(
                '${exercise['duration']} min',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.color
                      ?.withValues(alpha: 0.6),
                ),
              ),
              SizedBox(width: 4.w),
              CustomIconWidget(
                iconName: 'local_fire_department',
                color: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.color
                    ?.withValues(alpha: 0.6),
                size: 16,
              ),
              SizedBox(width: 1.w),
              Text(
                '${exercise['calories']} cal',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.color
                      ?.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyChip(BuildContext context, String difficulty) {
    Color chipColor;
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        chipColor = AppTheme.getSuccessColor(
            Theme.of(context).brightness == Brightness.light);
        break;
      case 'intermediate':
        chipColor = AppTheme.getWarningColor(
            Theme.of(context).brightness == Brightness.light);
        break;
      case 'advanced':
        chipColor = AppTheme.getAccentColor(
            Theme.of(context).brightness == Brightness.light);
        break;
      default:
        chipColor = Theme.of(context).primaryColor;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        difficulty,
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          color: chipColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getExercisesForEquipment(String equipment) {
    final Map<String, List<Map<String, dynamic>>> equipmentExercises = {
      'Treadmill': [
        {
          'name': 'Interval Running',
          'difficulty': 'Intermediate',
          'muscleGroup': 'Cardio',
          'description':
              'Alternate between high-intensity sprints and recovery periods to maximize calorie burn and improve cardiovascular fitness.',
          'duration': 20,
          'calories': 250,
        },
        {
          'name': 'Incline Walking',
          'difficulty': 'Beginner',
          'muscleGroup': 'Lower Body',
          'description':
              'Walk at a steady pace on an inclined surface to target glutes and calves while building endurance.',
          'duration': 30,
          'calories': 180,
        },
        {
          'name': 'Hill Sprints',
          'difficulty': 'Advanced',
          'muscleGroup': 'Full Body',
          'description':
              'Short bursts of maximum effort running on steep inclines for explosive power development.',
          'duration': 15,
          'calories': 200,
        },
      ],
      'Dumbbells': [
        {
          'name': 'Bicep Curls',
          'difficulty': 'Beginner',
          'muscleGroup': 'Arms',
          'description':
              'Classic arm exercise targeting the biceps. Keep elbows stationary and focus on controlled movement.',
          'duration': 10,
          'calories': 80,
        },
        {
          'name': 'Chest Press',
          'difficulty': 'Intermediate',
          'muscleGroup': 'Chest',
          'description':
              'Lie on bench and press dumbbells upward, focusing on chest muscle contraction and control.',
          'duration': 12,
          'calories': 100,
        },
        {
          'name': 'Turkish Get-Up',
          'difficulty': 'Advanced',
          'muscleGroup': 'Full Body',
          'description':
              'Complex movement pattern that builds strength, stability, and coordination throughout the entire body.',
          'duration': 15,
          'calories': 120,
        },
      ],
      'Barbell': [
        {
          'name': 'Deadlifts',
          'difficulty': 'Intermediate',
          'muscleGroup': 'Back & Legs',
          'description':
              'Fundamental compound movement targeting posterior chain muscles. Focus on proper hip hinge technique.',
          'duration': 15,
          'calories': 150,
        },
        {
          'name': 'Squats',
          'difficulty': 'Beginner',
          'muscleGroup': 'Lower Body',
          'description':
              'Essential lower body exercise targeting quads, glutes, and core. Maintain proper knee tracking.',
          'duration': 12,
          'calories': 120,
        },
        {
          'name': 'Clean and Press',
          'difficulty': 'Advanced',
          'muscleGroup': 'Full Body',
          'description':
              'Olympic lift variation combining explosive power and overhead strength in one fluid movement.',
          'duration': 20,
          'calories': 200,
        },
      ],
      'Bench Press': [
        {
          'name': 'Flat Bench Press',
          'difficulty': 'Intermediate',
          'muscleGroup': 'Chest',
          'description':
              'Classic chest building exercise. Lower bar to chest with control and press up explosively.',
          'duration': 15,
          'calories': 130,
        },
        {
          'name': 'Incline Press',
          'difficulty': 'Intermediate',
          'muscleGroup': 'Upper Chest',
          'description':
              'Target upper chest fibers with angled bench position. Great for building chest definition.',
          'duration': 12,
          'calories': 110,
        },
        {
          'name': 'Close-Grip Press',
          'difficulty': 'Advanced',
          'muscleGroup': 'Triceps',
          'description':
              'Narrow grip variation emphasizing tricep development while maintaining chest activation.',
          'duration': 10,
          'calories': 90,
        },
      ],
    };

    return equipmentExercises[equipment] ??
        [
          {
            'name': 'General Workout',
            'difficulty': 'Beginner',
            'muscleGroup': 'Full Body',
            'description':
                'Basic exercise routine suitable for this equipment. Consult a trainer for specific guidance.',
            'duration': 15,
            'calories': 100,
          },
        ];
  }
}
