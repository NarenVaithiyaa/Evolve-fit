import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class WorkoutActionButtonsWidget extends StatelessWidget {
  final VoidCallback? onCompleteSet;
  final VoidCallback? onSkipExercise;
  final VoidCallback? onStartRest;
  final VoidCallback? onPreviousExercise;
  final VoidCallback? onNextExercise;
  final bool isRestActive;
  final bool canGoBack;
  final bool canGoNext;

  const WorkoutActionButtonsWidget({
    super.key,
    this.onCompleteSet,
    this.onSkipExercise,
    this.onStartRest,
    this.onPreviousExercise,
    this.onNextExercise,
    this.isRestActive = false,
    this.canGoBack = true,
    this.canGoNext = true,
  });

  void _triggerHapticFeedback() {
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Navigation Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Previous Exercise
                Expanded(
                  child: GestureDetector(
                    onTap: canGoBack
                        ? () {
                            _triggerHapticFeedback();
                            onPreviousExercise?.call();
                          }
                        : null,
                    child: Container(
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: canGoBack
                            ? AppTheme.lightTheme.colorScheme.surfaceContainerHighest
                            : AppTheme.lightTheme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.outline,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'chevron_left',
                            color: canGoBack
                                ? AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant
                                : AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.5),
                            size: 24,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            'Previous',
                            style: AppTheme.lightTheme.textTheme.labelLarge
                                ?.copyWith(
                              color: canGoBack
                                  ? AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant
                                  : AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                // Next Exercise
                Expanded(
                  child: GestureDetector(
                    onTap: canGoNext
                        ? () {
                            _triggerHapticFeedback();
                            onNextExercise?.call();
                          }
                        : null,
                    child: Container(
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: canGoNext
                            ? AppTheme.lightTheme.colorScheme.surfaceContainerHighest
                            : AppTheme.lightTheme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.outline,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Next',
                            style: AppTheme.lightTheme.textTheme.labelLarge
                                ?.copyWith(
                              color: canGoNext
                                  ? AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant
                                  : AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.5),
                            ),
                          ),
                          SizedBox(width: 1.w),
                          CustomIconWidget(
                            iconName: 'chevron_right',
                            color: canGoNext
                                ? AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant
                                : AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.5),
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),

            // Main Action Buttons
            Row(
              children: [
                // Complete Set Button
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: () {
                      _triggerHapticFeedback();
                      onCompleteSet?.call();
                    },
                    child: Container(
                      height: 7.h,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'check_circle',
                            color: AppTheme.lightTheme.colorScheme.onPrimary,
                            size: 24,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Complete Set',
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 3.w),

                // Rest Timer Button
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      _triggerHapticFeedback();
                      onStartRest?.call();
                    },
                    child: Container(
                      height: 7.h,
                      decoration: BoxDecoration(
                        color: isRestActive
                            ? AppTheme.getWarningColor(true)
                            : AppTheme.lightTheme.colorScheme.secondary,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: (isRestActive
                                    ? AppTheme.getWarningColor(true)
                                    : AppTheme.lightTheme.colorScheme.secondary)
                                .withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: isRestActive ? 'pause' : 'timer',
                            color: isRestActive
                                ? Colors.white
                                : AppTheme.lightTheme.colorScheme.onSecondary,
                            size: 20,
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            isRestActive ? 'Resting' : 'Rest',
                            style: AppTheme.lightTheme.textTheme.labelMedium
                                ?.copyWith(
                              color: isRestActive
                                  ? Colors.white
                                  : AppTheme.lightTheme.colorScheme.onSecondary,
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
            SizedBox(height: 2.h),

            // Skip Exercise Button
            GestureDetector(
              onTap: () {
                _triggerHapticFeedback();
                onSkipExercise?.call();
              },
              child: Container(
                width: double.infinity,
                height: 6.h,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName: 'skip_next',
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Skip Exercise',
                      style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Voice Command Hint
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primaryContainer
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'mic',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 16,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Say "Complete set" or "Start rest" for hands-free control',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
