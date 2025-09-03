import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class WorkoutTimerWidget extends StatefulWidget {
  final bool isRestTimer;
  final int restDuration;
  final VoidCallback? onTimerComplete;

  const WorkoutTimerWidget({
    super.key,
    this.isRestTimer = false,
    this.restDuration = 60,
    this.onTimerComplete,
  });

  @override
  State<WorkoutTimerWidget> createState() => WorkoutTimerWidgetState();
}

class WorkoutTimerWidgetState extends State<WorkoutTimerWidget> {
  Timer? _timer;
  int _workoutSeconds = 0;
  int _restSeconds = 0;
  bool _isResting = false;

  @override
  void initState() {
    super.initState();
    _startWorkoutTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startWorkoutTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_isResting) {
          if (_restSeconds > 0) {
            _restSeconds--;
          } else {
            _isResting = false;
            widget.onTimerComplete?.call();
          }
        } else {
          _workoutSeconds++;
        }
      });
    });
  }

  void startRestTimer() {
    setState(() {
      _isResting = true;
      _restSeconds = widget.restDuration;
    });
  }

  String _formatTime(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: _isResting
            ? AppTheme.getWarningColor(true).withValues(alpha: 0.1)
            : AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: _isResting
            ? Border.all(color: AppTheme.getWarningColor(true), width: 2)
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Workout Time',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  _formatTime(_workoutSeconds),
                  style: AppTheme.getTimerTextStyle(
                    isLight: true,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (_isResting) ...[
            Container(
              width: 1,
              height: 6.h,
              color: AppTheme.lightTheme.colorScheme.outline,
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CustomIconWidget(
                        iconName: 'timer',
                        color: AppTheme.getWarningColor(true),
                        size: 20,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        'Rest Time',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.getWarningColor(true),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    _formatTime(_restSeconds),
                    style: AppTheme.getTimerTextStyle(
                      isLight: true,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ).copyWith(
                      color: AppTheme.getWarningColor(true),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
