import 'dart:convert';
import 'package:universal_html/html.dart' as html;
import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/app_export.dart';
import './widgets/avatar_3d_viewer.dart';
import './widgets/progress_metrics_sheet.dart';
import './widgets/timeline_slider.dart';
import './widgets/view_controls_toolbar.dart';

class ThreeDAvatarProgress extends StatefulWidget {
  const ThreeDAvatarProgress({Key? key}) : super(key: key);

  @override
  State<ThreeDAvatarProgress> createState() => _ThreeDAvatarProgressState();
}

class _ThreeDAvatarProgressState extends State<ThreeDAvatarProgress>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _timelineController;
  
  String _currentViewAngle = 'front';
  bool _showMeasurements = false;
  bool _isComparisonMode = false;
  bool _isTimelinePlaying = false;
  int _currentTimelineIndex = 0;
  bool _showMetricsSheet = false;

  // Mock progress data
  final List<Map<String, dynamic>> _progressData = [
{ "id": 1,
"date": "2024-06-01T00:00:00.000Z",
"weight": 175.0,
"bodyFat": 22.5,
"muscleMass": 135.0,
"avatarImage": "https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
"measurements": { "chest": 42.0,
"waist": 34.0,
"hips": 38.0,
"arms": 15.5,
"thighs": 24.0 } },
{ "id": 2,
"date": "2024-06-15T00:00:00.000Z",
"weight": 173.5,
"bodyFat": 21.8,
"muscleMass": 136.2,
"avatarImage": "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
"measurements": { "chest": 42.2,
"waist": 33.5,
"hips": 37.8,
"arms": 15.7,
"thighs": 23.8 } },
{ "id": 3,
"date": "2024-07-01T00:00:00.000Z",
"weight": 172.0,
"bodyFat": 21.0,
"muscleMass": 137.5,
"avatarImage": "https://images.unsplash.com/photo-1594381898411-846e7d193883?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
"measurements": { "chest": 42.5,
"waist": 33.0,
"hips": 37.5,
"arms": 16.0,
"thighs": 23.5 } },
{ "id": 4,
"date": "2024-07-15T00:00:00.000Z",
"weight": 170.5,
"bodyFat": 20.2,
"muscleMass": 138.8,
"avatarImage": "https://images.unsplash.com/photo-1605296867304-46d5465a13f1?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
"measurements": { "chest": 42.8,
"waist": 32.5,
"hips": 37.2,
"arms": 16.2,
"thighs": 23.2 } },
{ "id": 5,
"date": "2024-07-31T00:00:00.000Z",
"weight": 169.8,
"bodyFat": 19.5,
"muscleMass": 140.2,
"avatarImage": "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
"measurements": { "chest": 43.0,
"waist": 32.0,
"hips": 37.0,
"arms": 16.5,
"thighs": 23.0 } }
];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _timelineController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    );
    _currentTimelineIndex = _progressData.length - 1;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timelineController.dispose();
    super.dispose();
  }

  void _onViewAngleChanged(String angle) {
    setState(() {
      _currentViewAngle = angle;
    });
    _animationController.forward(from: 0);
  }

  void _onMeasurementToggle(bool show) {
    setState(() {
      _showMeasurements = show;
    });
  }

  void _onComparisonToggle(bool compare) {
    setState(() {
      _isComparisonMode = compare;
    });
  }

  void _onTimelineIndexChanged(int index) {
    setState(() {
      _currentTimelineIndex = index;
    });
  }

  void _onPlayTimelineAnimation() {
    setState(() {
      _isTimelinePlaying = !_isTimelinePlaying;
    });
    
    if (_isTimelinePlaying) {
      _playTimelineAnimation();
    } else {
      _timelineController.stop();
    }
  }

  void _playTimelineAnimation() async {
    for (int i = 0; i < _progressData.length; i++) {
      if (!_isTimelinePlaying) break;
      
      setState(() {
        _currentTimelineIndex = i;
      });
      
      await Future.delayed(Duration(milliseconds: 800));
    }
    
    setState(() {
      _isTimelinePlaying = false;
    });
  }

  Future<void> _exportProgress() async {
    try {
      final progressSummary = {
        "exportDate": DateTime.now().toIso8601String(),
        "totalEntries": _progressData.length,
        "weightChange": _progressData.isNotEmpty 
          ? ((_progressData.last['weight'] as double) - (_progressData.first['weight'] as double))
          : 0.0,
        "bodyFatChange": _progressData.isNotEmpty 
          ? ((_progressData.last['bodyFat'] as double) - (_progressData.first['bodyFat'] as double))
          : 0.0,
        "progressData": _progressData,
      };

      final jsonString = JsonEncoder.withIndent('  ').convert(progressSummary);
      final filename = 'evolve_fit_progress_${DateTime.now().millisecondsSinceEpoch}.json';

      if (kIsWeb) {
        final bytes = utf8.encode(jsonString);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", filename)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$filename');
        await file.writeAsString(jsonString);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Progress data exported successfully!'),
          backgroundColor: AppTheme.getSuccessColor(true),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed. Please try again.'),
          backgroundColor: AppTheme.getAccentColor(true),
        ),
      );
    }
  }

  void _shareProgress() {
    final currentData = _progressData[_currentTimelineIndex];
    final initialData = _progressData.first;
    final weightLoss = (initialData['weight'] as double) - (currentData['weight'] as double);
    
    final shareText = """
🎯 My Evolve-Fit Progress Update!

📊 Results so far:
• Weight: ${weightLoss.toStringAsFixed(1)} lbs lost
• Body Fat: ${((initialData['bodyFat'] as double) - (currentData['bodyFat'] as double)).toStringAsFixed(1)}% reduced
• Muscle: ${((currentData['muscleMass'] as double) - (initialData['muscleMass'] as double)).toStringAsFixed(1)} lbs gained

💪 Tracking my transformation with 3D avatar visualization!

#EvolveFit #FitnessJourney #ProgressTracking
    """.trim();

    if (kIsWeb) {
      html.window.navigator.clipboard?.writeText(shareText);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Progress copied to clipboard!'),
          backgroundColor: AppTheme.getSuccessColor(true),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Share functionality available on mobile'),
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        ),
      );
    }
  }

  void _updateAvatar() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Update Avatar',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Ready to update your 3D avatar with new measurements?',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primaryContainer.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'camera_alt',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Use camera-assisted body scanning for accurate measurements',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Avatar update feature coming soon!'),
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                ),
              );
            },
            child: Text('Start Scan'),
          ),
        ],
      ),
    );
  }

  void _toggleMetricsSheet() {
    setState(() {
      _showMetricsSheet = !_showMetricsSheet;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentData = _progressData.isNotEmpty 
      ? _progressData[_currentTimelineIndex]
      : <String, dynamic>{};
    
    final comparisonData = _isComparisonMode && _progressData.length > 1
      ? _progressData.first
      : null;

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          '3D Avatar Progress',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _toggleMetricsSheet,
            icon: CustomIconWidget(
              iconName: 'analytics',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24,
            ),
          ),
          PopupMenuButton<String>(
            icon: CustomIconWidget(
              iconName: 'more_vert',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
            onSelected: (value) {
              switch (value) {
                case 'dashboard':
                  Navigator.pushNamed(context, '/dashboard-home');
                  break;
                case 'workout':
                  Navigator.pushNamed(context, '/workout-session');
                  break;
                case 'meal_planner':
                  Navigator.pushNamed(context, '/ai-meal-planner');
                  break;
                case 'scanner':
                  Navigator.pushNamed(context, '/equipment-scanner');
                  break;
                case 'analytics':
                  Navigator.pushNamed(context, '/progress-analytics');
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'dashboard',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'dashboard',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Text('Dashboard'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'workout',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'fitness_center',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Text('Workout Session'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'meal_planner',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'restaurant',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Text('AI Meal Planner'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'scanner',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'camera_alt',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Text('Equipment Scanner'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'analytics',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'analytics',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Text('Progress Analytics'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // View controls toolbar
              ViewControlsToolbar(
                currentViewAngle: _currentViewAngle,
                showMeasurements: _showMeasurements,
                isComparisonMode: _isComparisonMode,
                onViewAngleChanged: _onViewAngleChanged,
                onMeasurementToggle: _onMeasurementToggle,
                onComparisonToggle: _onComparisonToggle,
                onExport: _exportProgress,
                onShare: _shareProgress,
              ),
              // 3D Avatar viewer
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Avatar3DViewer(
                      currentAvatarData: currentData,
                      isComparisonMode: _isComparisonMode,
                      comparisonAvatarData: comparisonData,
                      showMeasurements: _showMeasurements,
                      onViewAngleChanged: _onViewAngleChanged,
                    ),
                  ),
                ),
              ),
              // Timeline slider
              TimelineSlider(
                progressData: _progressData,
                currentIndex: _currentTimelineIndex,
                onIndexChanged: _onTimelineIndexChanged,
                onPlayAnimation: _onPlayTimelineAnimation,
                isPlaying: _isTimelinePlaying,
              ),
            ],
          ),
          // Progress metrics bottom sheet
          if (_showMetricsSheet)
            Positioned.fill(
              child: GestureDetector(
                onTap: _toggleMetricsSheet,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.5),
                ),
              ),
            ),
          if (_showMetricsSheet)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {}, // Prevent closing when tapping on sheet
                child: ProgressMetricsSheet(
                  currentData: currentData,
                  historicalData: _progressData,
                  onUpdateAvatar: _updateAvatar,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _updateAvatar,
        icon: CustomIconWidget(
          iconName: 'add_a_photo',
          color: Colors.white,
          size: 20,
        ),
        label: Text(
          'Update Avatar',
          style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }
}