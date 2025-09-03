import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TimelineSlider extends StatefulWidget {
  final List<Map<String, dynamic>> progressData;
  final int currentIndex;
  final Function(int) onIndexChanged;
  final Function() onPlayAnimation;
  final bool isPlaying;

  const TimelineSlider({
    Key? key,
    required this.progressData,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.onPlayAnimation,
    this.isPlaying = false,
  }) : super(key: key);

  @override
  State<TimelineSlider> createState() => _TimelineSliderState();
}

class _TimelineSliderState extends State<TimelineSlider>
    with TickerProviderStateMixin {
  late AnimationController _playController;

  @override
  void initState() {
    super.initState();
    _playController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _playController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(TimelineSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _playController.forward();
      } else {
        _playController.reverse();
      }
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  Widget _buildTimelineMarker(int index, bool isSelected) {
    final data = widget.progressData[index];
    final date = DateTime.parse(data['date'] as String);

    return GestureDetector(
      onTap: () => widget.onIndexChanged(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isSelected ? 16 : 12,
            height: isSelected ? 16 : 12,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.outline,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      width: 3,
                    )
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.3),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
          ),
          SizedBox(height: 8),
          Text(
            _formatDate(date),
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: isSelected
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '${data['weight']} lbs',
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.progressData.isEmpty) {
      return Container(
        height: 20.h,
        padding: EdgeInsets.all(16),
        child: Center(
          child: Text(
            'No progress data available',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Container(
      height: 20.h,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with play button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress Timeline',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  Text(
                    '${widget.currentIndex + 1} of ${widget.progressData.length}',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(width: 12),
                  GestureDetector(
                    onTap: widget.onPlayAnimation,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.3),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: AnimatedBuilder(
                        animation: _playController,
                        builder: (context, child) {
                          return CustomIconWidget(
                            iconName: widget.isPlaying ? 'pause' : 'play_arrow',
                            color: Colors.white,
                            size: 20,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16),
          // Timeline slider
          Expanded(
            child: Stack(
              children: [
                // Progress line
                Positioned(
                  top: 8,
                  left: 16,
                  right: 16,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.outline,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
                // Active progress line
                Positioned(
                  top: 8,
                  left: 16,
                  child: Container(
                    width: widget.progressData.isEmpty
                        ? 0
                        : (widget.currentIndex /
                                (widget.progressData.length - 1)) *
                            (100.w - 32),
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
                // Timeline markers
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(
                      widget.progressData.length,
                      (index) => Container(
                        width: widget.progressData.length > 5
                            ? 20.w
                            : (100.w - 32) / widget.progressData.length,
                        child: _buildTimelineMarker(
                          index,
                          index == widget.currentIndex,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Current progress info
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primaryContainer
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildProgressStat(
                  'Weight Change',
                  widget.currentIndex > 0
                      ? '${(widget.progressData[widget.currentIndex]['weight'] as double) - (widget.progressData[0]['weight'] as double)} lbs'
                      : '0 lbs',
                  CustomIconWidget(
                    iconName: 'trending_up',
                    color: AppTheme.getSuccessColor(true),
                    size: 16,
                  ),
                ),
                _buildProgressStat(
                  'Body Fat',
                  '${widget.progressData[widget.currentIndex]['bodyFat'] ?? 'N/A'}%',
                  CustomIconWidget(
                    iconName: 'fitness_center',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 16,
                  ),
                ),
                _buildProgressStat(
                  'Duration',
                  widget.currentIndex > 0
                      ? '${DateTime.parse(widget.progressData[widget.currentIndex]['date'] as String).difference(DateTime.parse(widget.progressData[0]['date'] as String)).inDays} days'
                      : '0 days',
                  CustomIconWidget(
                    iconName: 'schedule',
                    color: AppTheme.lightTheme.colorScheme.secondary,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStat(String label, String value, Widget icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
