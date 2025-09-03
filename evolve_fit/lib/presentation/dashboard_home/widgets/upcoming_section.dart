import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class UpcomingSection extends StatelessWidget {
  final List<Map<String, dynamic>> upcomingItems;

  const UpcomingSection({
    Key? key,
    required this.upcomingItems,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (upcomingItems.isEmpty) {
      return SizedBox.shrink();
    }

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
                  iconName: 'schedule',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 24,
                ),
                SizedBox(width: 12),
                Text(
                  "Upcoming",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: upcomingItems.length > 2 ? 2 : upcomingItems.length,
              separatorBuilder: (context, index) => SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = upcomingItems[index];
                return _buildUpcomingItem(context, item);
              },
            ),
            if (upcomingItems.length > 2) ...[
              SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () {
                    // Navigate to full schedule
                  },
                  child: Text("View All Schedule"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingItem(BuildContext context, Map<String, dynamic> item) {
    final type = item['type'] as String;
    final title = item['title'] as String;
    final time = item['time'] as String;
    final description = item['description'] as String;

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
      case 'reminder':
        iconName = 'notifications';
        iconColor = AppTheme.getWarningColor(
            Theme.of(context).brightness == Brightness.light);
        break;
      default:
        iconName = 'event';
        iconColor = Colors.grey;
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: iconColor.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: iconName,
                color: iconColor,
                size: 24,
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        time,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: iconColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
