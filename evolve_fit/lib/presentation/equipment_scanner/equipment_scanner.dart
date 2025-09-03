import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/camera_overlay_widget.dart';
import './widgets/exercise_recommendations_widget.dart';
import './widgets/scanner_controls_widget.dart';
import './widgets/scanning_instructions_widget.dart';

class EquipmentScanner extends StatefulWidget {
  const EquipmentScanner({Key? key}) : super(key: key);

  @override
  State<EquipmentScanner> createState() => _EquipmentScannerState();
}

class _EquipmentScannerState extends State<EquipmentScanner>
    with TickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isFlashOn = false;
  bool _isProcessing = false;
  bool _isScanning = false;
  String? _detectedEquipment;
  double? _confidenceScore;
  XFile? _capturedImage;
  late AnimationController _scanningAnimationController;
  final ImagePicker _imagePicker = ImagePicker();

  // Mock equipment detection data
  final List<Map<String, dynamic>> _mockEquipmentData = [
    {
      'name': 'Treadmill',
      'confidence': 0.95,
      'keywords': ['treadmill', 'running', 'cardio', 'belt'],
    },
    {
      'name': 'Dumbbells',
      'confidence': 0.92,
      'keywords': ['dumbbell', 'weight', 'iron', 'handle'],
    },
    {
      'name': 'Barbell',
      'confidence': 0.88,
      'keywords': ['barbell', 'olympic', 'weight', 'bar'],
    },
    {
      'name': 'Bench Press',
      'confidence': 0.90,
      'keywords': ['bench', 'press', 'rack', 'support'],
    },
    {
      'name': 'Cable Machine',
      'confidence': 0.85,
      'keywords': ['cable', 'pulley', 'machine', 'stack'],
    },
    {
      'name': 'Leg Press',
      'confidence': 0.87,
      'keywords': ['leg', 'press', 'plate', 'seat'],
    },
  ];

  @override
  void initState() {
    super.initState();
    _scanningAnimationController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );
    _initializeCamera();
    _startScanningSimulation();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _scanningAnimationController.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      if (!await _requestCameraPermission()) {
        _showPermissionDeniedDialog();
        return;
      }

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _showNoCameraDialog();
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
      await _applySettings();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
      if (mounted) {
        _showCameraErrorDialog();
      }
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<void> _applySettings() async {
    if (_cameraController == null) return;

    try {
      await _cameraController!.setFocusMode(FocusMode.auto);
      if (!kIsWeb) {
        await _cameraController!.setFlashMode(FlashMode.off);
      }
    } catch (e) {
      debugPrint('Settings application error: $e');
    }
  }

  void _startScanningSimulation() {
    setState(() {
      _isScanning = true;
    });
    _scanningAnimationController.repeat();

    // Simulate equipment detection after 3-5 seconds
    Future.delayed(Duration(seconds: 3 + (DateTime.now().millisecond % 3)), () {
      if (mounted && _detectedEquipment == null) {
        _simulateEquipmentDetection();
      }
    });
  }

  void _simulateEquipmentDetection() {
    final randomEquipment = _mockEquipmentData[
        DateTime.now().millisecond % _mockEquipmentData.length];

    setState(() {
      _detectedEquipment = randomEquipment['name'] as String;
      _confidenceScore = randomEquipment['confidence'] as double;
      _isScanning = false;
    });

    _scanningAnimationController.stop();

    // Haptic feedback simulation
    if (!kIsWeb) {
      // HapticFeedback.mediumImpact(); // Would be imported if needed
    }
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final XFile photo = await _cameraController!.takePicture();
      setState(() {
        _capturedImage = photo;
      });

      // Simulate ML processing
      await Future.delayed(Duration(seconds: 2));
      _simulateEquipmentDetection();
    } catch (e) {
      debugPrint('Photo capture error: $e');
      _showErrorSnackBar('Failed to capture photo');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _selectFromGallery() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _capturedImage = image;
        });

        // Simulate ML processing
        await Future.delayed(Duration(seconds: 2));
        _simulateEquipmentDetection();
      }
    } catch (e) {
      debugPrint('Gallery selection error: $e');
      _showErrorSnackBar('Failed to select image');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || kIsWeb) return;

    try {
      final newFlashMode = _isFlashOn ? FlashMode.off : FlashMode.torch;
      await _cameraController!.setFlashMode(newFlashMode);
      setState(() {
        _isFlashOn = !_isFlashOn;
      });
    } catch (e) {
      debugPrint('Flash toggle error: $e');
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;

    final currentCamera = _cameraController!.description;
    final newCamera = _cameras.firstWhere(
      (camera) => camera.lensDirection != currentCamera.lensDirection,
      orElse: () => currentCamera,
    );

    if (newCamera == currentCamera) return;

    await _cameraController!.dispose();
    _cameraController = CameraController(
      newCamera,
      kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _cameraController!.initialize();
      await _applySettings();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Camera flip error: $e');
    }
  }

  void _onEquipmentTap() {
    if (_detectedEquipment != null) {
      _showExerciseRecommendations();
    }
  }

  void _showExerciseRecommendations() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ExerciseRecommendationsWidget(
        equipmentName: _detectedEquipment!,
        onClose: () => Navigator.pop(context),
        onAddToWorkout: _addExerciseToWorkout,
      ),
    );
  }

  void _addExerciseToWorkout(Map<String, dynamic> exercise) {
    Navigator.pop(context); // Close recommendations
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${exercise['name']} added to workout!'),
        backgroundColor: AppTheme.getSuccessColor(
            Theme.of(context).brightness == Brightness.light),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _resetScanning() {
    setState(() {
      _detectedEquipment = null;
      _confidenceScore = null;
      _capturedImage = null;
      _isScanning = true;
    });
    _scanningAnimationController.repeat();

    // Start new detection cycle
    Future.delayed(Duration(seconds: 2 + (DateTime.now().millisecond % 4)), () {
      if (mounted && _detectedEquipment == null) {
        _simulateEquipmentDetection();
      }
    });
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Camera Permission Required'),
        content: Text('Please grant camera permission to scan equipment.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Settings'),
          ),
        ],
      ),
    );
  }

  void _showNoCameraDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('No Camera Available'),
        content: Text('No camera was found on this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCameraErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Camera Error'),
        content: Text('Failed to initialize camera. Please try again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _initializeCamera();
            },
            child: Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.getAccentColor(
            Theme.of(context).brightness == Brightness.light),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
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
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.primaryColor,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Initializing camera...',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Scanning instructions
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ScanningInstructionsWidget(
              detectedEquipment: _detectedEquipment,
              isScanning: _isScanning,
            ),
          ),

          // Camera overlay with scanning reticle
          if (_isCameraInitialized)
            Positioned.fill(
              child: CameraOverlayWidget(
                detectedEquipment: _detectedEquipment,
                confidenceScore: _confidenceScore,
                isScanning: _isScanning,
                onEquipmentTap: _onEquipmentTap,
              ),
            ),

          // Scanner controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ScannerControlsWidget(
              onCapture: _capturePhoto,
              onGallery: _selectFromGallery,
              onFlashToggle: _toggleFlash,
              onCameraFlip: _flipCamera,
              isFlashOn: _isFlashOn,
              isProcessing: _isProcessing,
            ),
          ),

          // Reset button (when equipment is detected)
          if (_detectedEquipment != null)
            Positioned(
              top: 15.h,
              right: 4.w,
              child: GestureDetector(
                onTap: _resetScanning,
                child: Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: CustomIconWidget(
                    iconName: 'refresh',
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
