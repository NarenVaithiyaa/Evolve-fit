import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CameraOverlayWidget extends StatelessWidget {
  final String? detectedEquipment;
  final double? confidenceScore;
  final bool isScanning;
  final VoidCallback? onEquipmentTap;

  const CameraOverlayWidget({
    Key? key,
    this.detectedEquipment,
    this.confidenceScore,
    this.isScanning = false,
    this.onEquipmentTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Scanning reticle
        Center(
          child: Container(
            width: 70.w,
            height: 35.h,
            decoration: BoxDecoration(
              border: Border.all(
                color: detectedEquipment != null
                    ? AppTheme.getSuccessColor(
                        Theme.of(context).brightness == Brightness.light)
                    : AppTheme.lightTheme.primaryColor,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                // Corner indicators
                Positioned(
                  top: -1,
                  left: -1,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: detectedEquipment != null
                          ? AppTheme.getSuccessColor(
                              Theme.of(context).brightness == Brightness.light)
                          : AppTheme.lightTheme.primaryColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -1,
                  right: -1,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: detectedEquipment != null
                          ? AppTheme.getSuccessColor(
                              Theme.of(context).brightness == Brightness.light)
                          : AppTheme.lightTheme.primaryColor,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(12),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -1,
                  left: -1,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: detectedEquipment != null
                          ? AppTheme.getSuccessColor(
                              Theme.of(context).brightness == Brightness.light)
                          : AppTheme.lightTheme.primaryColor,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -1,
                  right: -1,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: detectedEquipment != null
                          ? AppTheme.getSuccessColor(
                              Theme.of(context).brightness == Brightness.light)
                          : AppTheme.lightTheme.primaryColor,
                      borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                  ),
                ),
                // Scanning animation
                if (isScanning && detectedEquipment == null)
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 1500),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppTheme.lightTheme.primaryColor
                                .withValues(alpha: 0.3),
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Equipment detection overlay
        if (detectedEquipment != null)
          Positioned(
            top: 25.h,
            left: 15.w,
            right: 15.w,
            child: GestureDetector(
              onTap: onEquipmentTap,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppTheme.getSuccessColor(
                          Theme.of(context).brightness == Brightness.light)
                      .withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'fitness_center',
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Flexible(
                          child: Text(
                            detectedEquipment!,
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (confidenceScore != null) ...[
                      SizedBox(height: 1.h),
                      Text(
                        'Confidence: ${(confidenceScore! * 100).toStringAsFixed(0)}%',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                    SizedBox(height: 1.h),
                    Text(
                      'Tap for exercises',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
