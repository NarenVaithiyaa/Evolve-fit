import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ScannerControlsWidget extends StatelessWidget {
  final VoidCallback onCapture;
  final VoidCallback onGallery;
  final VoidCallback onFlashToggle;
  final VoidCallback onCameraFlip;
  final bool isFlashOn;
  final bool isProcessing;

  const ScannerControlsWidget({
    Key? key,
    required this.onCapture,
    required this.onGallery,
    required this.onFlashToggle,
    required this.onCameraFlip,
    this.isFlashOn = false,
    this.isProcessing = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Gallery button
            GestureDetector(
              onTap: isProcessing ? null : onGallery,
              child: Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: CustomIconWidget(
                  iconName: 'photo_library',
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),

            // Capture button
            GestureDetector(
              onTap: isProcessing ? null : onCapture,
              child: Container(
                width: 18.w,
                height: 18.w,
                decoration: BoxDecoration(
                  color: isProcessing
                      ? Colors.grey.withValues(alpha: 0.5)
                      : AppTheme.lightTheme.primaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: isProcessing
                    ? Center(
                        child: SizedBox(
                          width: 6.w,
                          height: 6.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                      )
                    : CustomIconWidget(
                        iconName: 'camera_alt',
                        color: Colors.white,
                        size: 28,
                      ),
              ),
            ),

            // Flash toggle button
            GestureDetector(
              onTap: isProcessing ? null : onFlashToggle,
              child: Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color: isFlashOn
                      ? AppTheme.getWarningColor(
                              Theme.of(context).brightness == Brightness.light)
                          .withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isFlashOn
                        ? AppTheme.getWarningColor(
                            Theme.of(context).brightness == Brightness.light)
                        : Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: CustomIconWidget(
                  iconName: isFlashOn ? 'flash_on' : 'flash_off',
                  color: isFlashOn
                      ? AppTheme.getWarningColor(
                          Theme.of(context).brightness == Brightness.light)
                      : Colors.white,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
