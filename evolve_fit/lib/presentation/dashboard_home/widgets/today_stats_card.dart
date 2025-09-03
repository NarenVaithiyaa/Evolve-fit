import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class TodayStatsCard extends StatelessWidget {
  final Map<String, dynamic> statsData;

  const TodayStatsCard({
    Key? key,
    required this.statsData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'trending_up',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 24,
                ),
                SizedBox(width: 12),
                Text(
                  "Today's Progress",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Steps',
                    (statsData['steps'] as int).toString(),
                    (statsData['stepsGoal'] as int).toString(),
                    (statsData['steps'] as int) /
                        (statsData['stepsGoal'] as int),
                    'directions_walk',
                    AppTheme.lightTheme.primaryColor,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Calories',
                    (statsData['calories'] as int).toString(),
                    (statsData['caloriesGoal'] as int).toString(),
                    (statsData['calories'] as int) /
                        (statsData['caloriesGoal'] as int),
                    'local_fire_department',
                    Colors.orange,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Water',
                    "${(statsData['water'] as double).toStringAsFixed(1)}L",
                    "${(statsData['waterGoal'] as double).toStringAsFixed(1)}L",
                    (statsData['water'] as double) /
                        (statsData['waterGoal'] as double),
                    'water_drop',
                    Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String title,
    String current,
    String goal,
    double progress,
    String iconName,
    Color color,
  ) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                value: progress > 1.0 ? 1.0 : progress,
                strokeWidth: 4,
                backgroundColor: color.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            CustomIconWidget(
              iconName: iconName,
              color: color,
              size: 24,
            ),
          ],
        ),
        SizedBox(height: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        SizedBox(height: 4),
        Text(
          current,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
        ),
        Text(
          "of $goal",
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
