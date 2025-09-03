import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PoseDetectionWidget extends StatefulWidget {
  final bool isActive;
  final Function(Map<String, dynamic>)? onPoseDetected;

  const PoseDetectionWidget({
    super.key,
    this.isActive = false,
    this.onPoseDetected,
  });

  @override
  State<PoseDetectionWidget> createState() => _PoseDetectionWidgetState();
}

class _PoseDetectionWidgetState extends State<PoseDetectionWidget> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  String _poseStatus = 'Ready';
  Map<String, double> _jointAccuracy = {};

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      _initializeCamera();
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;
    return (await Permission.camera.request()).isGranted;
  }

  Future<void> _initializeCamera() async {
    try {
      if (!await _requestCameraPermission()) {
        setState(() => _poseStatus = 'Camera permission denied');
        return;
      }

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _poseStatus = 'No cameras available');
        return;
      }

      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first)
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first);

      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      try {
        await _cameraController!.setFocusMode(FocusMode.auto);
      } catch (e) {}

      if (!kIsWeb) {
        try {
          await _cameraController!.setFlashMode(FlashMode.off);
        } catch (e) {}
      }

      setState(() {
        _isCameraInitialized = true;
        _poseStatus = 'Camera ready';
      });

      _startPoseDetection();
    } catch (e) {
      setState(() => _poseStatus = 'Camera initialization failed');
    }
  }

  void _startPoseDetection() {
    // Simulate pose detection processing
    Future.delayed(Duration(seconds: 2), () {
      if (mounted && widget.isActive) {
        setState(() {
          _isProcessing = true;
          _poseStatus = 'Analyzing pose...';
          _jointAccuracy = {
            'shoulders': 0.85,
            'elbows': 0.92,
            'wrists': 0.78,
            'hips': 0.88,
            'knees': 0.95,
            'ankles': 0.82,
          };
        });

        // Simulate pose feedback
        Future.delayed(Duration(seconds: 1), () {
          if (mounted) {
            setState(() {
              _poseStatus = 'Good form! Keep it up';
              _isProcessing = false;
            });

            widget.onPoseDetected?.call({
              'status': 'good_form',
              'accuracy': _jointAccuracy,
              'feedback': 'Maintain this position',
            });
          }
        });
      }
    });
  }

  Color _getAccuracyColor(double accuracy) {
    if (accuracy >= 0.9) return AppTheme.getSuccessColor(true);
    if (accuracy >= 0.7) return AppTheme.getWarningColor(true);
    return AppTheme.getAccentColor(true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Camera Preview
            if (_isCameraInitialized && _cameraController != null)
              Positioned.fill(
                child: CameraPreview(_cameraController!),
              )
            else
              Positioned.fill(
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'videocam',
                          color: Colors.white,
                          size: 48,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          _poseStatus,
                          style:
                              AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Pose Overlay
            if (_isProcessing)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.3),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ),
              ),

            // Status Bar
            Positioned(
              top: 2.h,
              left: 4.w,
              right: 4.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: widget.isActive
                                ? AppTheme.getSuccessColor(true)
                                : AppTheme.getAccentColor(true),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          _poseStatus,
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (widget.isActive)
                      CustomIconWidget(
                        iconName: 'visibility',
                        color: Colors.white,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),

            // Joint Accuracy Indicators
            if (_jointAccuracy.isNotEmpty)
              Positioned(
                bottom: 2.h,
                left: 4.w,
                right: 4.w,
                child: Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Form Analysis',
                        style:
                            AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Wrap(
                        spacing: 2.w,
                        runSpacing: 1.h,
                        children: _jointAccuracy.entries.map((entry) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 2.w, vertical: 0.5.h),
                            decoration: BoxDecoration(
                              color: _getAccuracyColor(entry.value)
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _getAccuracyColor(entry.value),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              '${entry.key}: ${(entry.value * 100).toInt()}%',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: _getAccuracyColor(entry.value),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
