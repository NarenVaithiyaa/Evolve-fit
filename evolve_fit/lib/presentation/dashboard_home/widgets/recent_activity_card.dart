import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class RecentActivityCard extends StatelessWidget {
  final List<Map<String, dynamic>> activities;
  final Function(int) onDeleteActivity;

  const RecentActivityCard({
    Key? key,
    required this.activities,
    required this.onDeleteActivity,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
                  iconName: 'history',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 24,
                ),
                SizedBox(width: 12),
                Text(
                  "Recent Activity",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            SizedBox(height: 16),
            activities.isEmpty
                ? _buildEmptyState(context)
                : ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: activities.length > 3 ? 3 : activities.length,
                    separatorBuilder: (context, index) => SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final activity = activities[index];
                      return Dismissible(
                        key: Key(activity['id'].toString()),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) => onDeleteActivity(index),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: CustomIconWidget(
                            iconName: 'delete',
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        child: _buildActivityItem(context, activity),
                      );
                    },
                  ),
            if (activities.length > 3) ...[
              SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () {
                    // Navigate to full activity history
                  },
                  child: Text("View All Activities"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(
      BuildContext context, Map<String, dynamic> activity) {
    final type = activity['type'] as String;
    final title = activity['title'] as String;
    final subtitle = activity['subtitle'] as String;
    final time = activity['time'] as String;

    String iconName;
    Color iconColor;

    switch (type) {
      case 'workout':
        iconName = 'fitness_center';
        iconColor = AppTheme.lightTheme.primaryColor;
        break;
      case 'meal':
        iconName = 'restaurant';
        iconColor = AppTheme.getSuccessColor(
            Theme.of(context).brightness == Brightness.light);
        break;
      case 'water':
        iconName = 'water_drop';
        iconColor = Colors.blue;
        break;
      default:
        iconName = 'circle';
        iconColor = Colors.grey;
    }

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: iconName,
                color: iconColor,
                size: 20,
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'fitness_center',
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            size: 48,
          ),
          SizedBox(height: 16),
          Text(
            "No recent activities",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          SizedBox(height: 8),
          Text(
            "Start your fitness journey today!",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
