import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class AvatarPreviewCard extends StatelessWidget {
  final Map<String, dynamic> avatarData;
  final VoidCallback onTapToView;

  const AvatarPreviewCard({
    Key? key,
    required this.avatarData,
    required this.onTapToView,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progressPercentage = avatarData['progressPercentage'] as double;
    final lastUpdate = avatarData['lastUpdate'] as String;
    final bodyFatPercentage = avatarData['bodyFatPercentage'] as double;
    final muscleMass = avatarData['muscleMass'] as double;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTapToView,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.purple,
                          Colors.purple.withValues(alpha: 0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: CustomIconWidget(
                      iconName: 'view_in_ar',
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "3D Avatar Progress",
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        Text(
                          "Last updated: $lastUpdate",
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  CustomIconWidget(
                    iconName: 'arrow_forward_ios',
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 16,
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.purple.withValues(alpha: 0.1),
                            Colors.blue.withValues(alpha: 0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.purple.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'accessibility_new',
                            color: Colors.purple,
                            size: 48,
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Tap to View",
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.purple,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                          Text(
                            "3D Model",
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.purple,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        _buildMetricItem(
                          context,
                          "Progress",
                          "${progressPercentage.toStringAsFixed(1)}%",
                          progressPercentage / 100,
                          Colors.green,
                        ),
                        SizedBox(height: 16),
                        _buildMetricItem(
                          context,
                          "Body Fat",
                          "${bodyFatPercentage.toStringAsFixed(1)}%",
                          bodyFatPercentage /
                              30, // Assuming 30% as max for visualization
                          Colors.orange,
                        ),
                        SizedBox(height: 16),
                        _buildMetricItem(
                          context,
                          "Muscle Mass",
                          "${muscleMass.toStringAsFixed(1)}kg",
                          muscleMass /
                              100, // Assuming 100kg as max for visualization
                          Colors.blue,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem(
    BuildContext context,
    String label,
    String value,
    double progress,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
            ),
          ],
        ),
        SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress > 1.0 ? 1.0 : progress,
          backgroundColor: color.withValues(alpha: 0.2),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }
}
