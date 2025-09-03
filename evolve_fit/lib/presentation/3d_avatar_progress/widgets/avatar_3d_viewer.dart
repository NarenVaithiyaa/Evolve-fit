import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class Avatar3DViewer extends StatefulWidget {
  final Map<String, dynamic> currentAvatarData;
  final bool isComparisonMode;
  final Map<String, dynamic>? comparisonAvatarData;
  final bool showMeasurements;
  final Function(String) onViewAngleChanged;

  const Avatar3DViewer({
    Key? key,
    required this.currentAvatarData,
    this.isComparisonMode = false,
    this.comparisonAvatarData,
    this.showMeasurements = false,
    required this.onViewAngleChanged,
  }) : super(key: key);

  @override
  State<Avatar3DViewer> createState() => _Avatar3DViewerState();
}

class _Avatar3DViewerState extends State<Avatar3DViewer>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _morphController;
  double _rotationY = 0.0;
  double _rotationX = 0.0;
  double _scale = 1.0;
  String _currentAngle = 'front';

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );
    _morphController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _morphController.dispose();
    super.dispose();
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    setState(() {
      _rotationY += details.delta.dx * 0.01;
      _rotationX += details.delta.dy * 0.01;
      _rotationX = _rotationX.clamp(-1.5, 1.5);
    });
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      _scale = (_scale * details.scale).clamp(0.5, 3.0);
    });
  }

  void _setPresetAngle(String angle) {
    setState(() {
      _currentAngle = angle;
      switch (angle) {
        case 'front':
          _rotationY = 0.0;
          _rotationX = 0.0;
          break;
        case 'side':
          _rotationY = 1.57; // 90 degrees
          _rotationX = 0.0;
          break;
        case 'back':
          _rotationY = 3.14; // 180 degrees
          _rotationX = 0.0;
          break;
      }
    });
    widget.onViewAngleChanged(angle);
  }

  Widget _buildMeasurementOverlay() {
    if (!widget.showMeasurements) return SizedBox.shrink();

    final measurements =
        widget.currentAvatarData['measurements'] as Map<String, dynamic>? ?? {};

    return Positioned.fill(
      child: CustomPaint(
        painter: MeasurementOverlayPainter(
          measurements: measurements,
          rotationY: _rotationY,
          scale: _scale,
        ),
      ),
    );
  }

  Widget _build3DAvatar(Map<String, dynamic> avatarData,
      {bool isComparison = false}) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          // 3D Avatar representation using CustomImageWidget
          Center(
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(_rotationY)
                ..rotateX(_rotationX)
                ..scale(_scale),
              child: Container(
                width: 60.w,
                height: 70.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.lightTheme.colorScheme.primary
                          .withValues(alpha: 0.1),
                      AppTheme.lightTheme.colorScheme.secondary
                          .withValues(alpha: 0.1),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      // Avatar silhouette
                      CustomImageWidget(
                        imageUrl: avatarData['avatarImage'] as String? ??
                            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3',
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      // Body metrics overlay
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Weight: ${avatarData['weight'] ?? 'N/A'} lbs',
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Body Fat: ${avatarData['bodyFat'] ?? 'N/A'}%',
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Comparison indicator
                      if (isComparison)
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.secondary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Before',
                              style: AppTheme.lightTheme.textTheme.labelSmall
                                  ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _buildMeasurementOverlay(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: widget.isComparisonMode
          ? Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onPanUpdate: _handlePanUpdate,
                    onScaleUpdate: _handleScaleUpdate,
                    child: _build3DAvatar(
                      widget.comparisonAvatarData ?? {},
                      isComparison: true,
                    ),
                  ),
                ),
                Container(
                  width: 2,
                  color: AppTheme.lightTheme.colorScheme.outline,
                ),
                Expanded(
                  child: GestureDetector(
                    onPanUpdate: _handlePanUpdate,
                    onScaleUpdate: _handleScaleUpdate,
                    child: _build3DAvatar(widget.currentAvatarData),
                  ),
                ),
              ],
            )
          : GestureDetector(
              onPanUpdate: _handlePanUpdate,
              onScaleUpdate: _handleScaleUpdate,
              child: _build3DAvatar(widget.currentAvatarData),
            ),
    );
  }
}

class MeasurementOverlayPainter extends CustomPainter {
  final Map<String, dynamic> measurements;
  final double rotationY;
  final double scale;

  MeasurementOverlayPainter({
    required this.measurements,
    required this.rotationY,
    required this.scale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.lightTheme.colorScheme.primary
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Draw measurement lines based on rotation angle
    if (rotationY.abs() < 0.5) {
      // Front view measurements
      _drawMeasurementLine(canvas, size, paint, textPainter, 'Chest',
          measurements['chest'], 0.3, 0.35);
      _drawMeasurementLine(canvas, size, paint, textPainter, 'Waist',
          measurements['waist'], 0.45, 0.5);
      _drawMeasurementLine(canvas, size, paint, textPainter, 'Hips',
          measurements['hips'], 0.6, 0.65);
    } else if (rotationY.abs() > 1.0 && rotationY.abs() < 2.0) {
      // Side view measurements
      _drawMeasurementLine(canvas, size, paint, textPainter, 'Arms',
          measurements['arms'], 0.25, 0.3);
      _drawMeasurementLine(canvas, size, paint, textPainter, 'Thighs',
          measurements['thighs'], 0.7, 0.75);
    }
  }

  void _drawMeasurementLine(
      Canvas canvas,
      Size size,
      Paint paint,
      TextPainter textPainter,
      String label,
      dynamic value,
      double startY,
      double endY) {
    if (value == null) return;

    final startPoint = Offset(size.width * 0.1, size.height * startY);
    final endPoint = Offset(size.width * 0.9, size.height * endY);

    canvas.drawLine(startPoint, endPoint, paint);

    // Draw measurement text
    textPainter.text = TextSpan(
      text: '$label: ${value}"',
      style: TextStyle(
        color: AppTheme.lightTheme.colorScheme.primary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
    textPainter.layout();
    textPainter.paint(
        canvas,
        Offset(
          size.width * 0.5 - textPainter.width / 2,
          size.height * ((startY + endY) / 2) - textPainter.height / 2,
        ));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
