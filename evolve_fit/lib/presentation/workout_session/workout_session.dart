import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/exercise_header_widget.dart';
import './widgets/exercise_video_widget.dart';
import './widgets/pose_detection_widget.dart';
import './widgets/workout_action_buttons_widget.dart';
import './widgets/workout_timer_widget.dart';

class WorkoutSession extends StatefulWidget {
  const WorkoutSession({super.key});

  @override
  State<WorkoutSession> createState() => _WorkoutSessionState();
}

class _WorkoutSessionState extends State<WorkoutSession>
    with TickerProviderStateMixin {
  final GlobalKey<WorkoutTimerWidgetState> _timerKey =
      GlobalKey<WorkoutTimerWidgetState>();

  int _currentExerciseIndex = 0;
  int _currentSet = 1;
  bool _isRestActive = false;
  bool _isPoseDetectionActive = true;
  bool _isVideoPlaying = false;
  bool _showVideo = true;
  int _completedSets = 0;
  int _totalCaloriesBurned = 0;

  // Mock workout data
  final List<Map<String, dynamic>> _workoutExercises = [
    {
      "id": 1,
      "name": "Push-ups",
      "targetReps": "12-15",
      "totalSets": 3,
      "restTime": 60,
      "videoUrl": "https://example.com/pushups.mp4",
      "instructions":
          "Keep your body straight and lower yourself until your chest nearly touches the floor.",
      "muscleGroups": ["Chest", "Shoulders", "Triceps"],
      "difficulty": "Beginner",
      "caloriesPerSet": 8,
    },
    {
      "id": 2,
      "name": "Squats",
      "targetReps": "15-20",
      "totalSets": 3,
      "restTime": 90,
      "videoUrl": "https://example.com/squats.mp4",
      "instructions":
          "Keep your feet shoulder-width apart and lower your body as if sitting back into a chair.",
      "muscleGroups": ["Quadriceps", "Glutes", "Hamstrings"],
      "difficulty": "Beginner",
      "caloriesPerSet": 12,
    },
    {
      "id": 3,
      "name": "Plank",
      "targetReps": "30-60 sec",
      "totalSets": 3,
      "restTime": 45,
      "videoUrl": "https://example.com/plank.mp4",
      "instructions":
          "Hold your body in a straight line from head to heels, engaging your core.",
      "muscleGroups": ["Core", "Shoulders"],
      "difficulty": "Intermediate",
      "caloriesPerSet": 6,
    },
    {
      "id": 4,
      "name": "Lunges",
      "targetReps": "10-12 each leg",
      "totalSets": 3,
      "restTime": 75,
      "videoUrl": "https://example.com/lunges.mp4",
      "instructions":
          "Step forward with one leg and lower your hips until both knees are bent at 90 degrees.",
      "muscleGroups": ["Quadriceps", "Glutes", "Calves"],
      "difficulty": "Intermediate",
      "caloriesPerSet": 10,
    },
    {
      "id": 5,
      "name": "Mountain Climbers",
      "targetReps": "20-30",
      "totalSets": 3,
      "restTime": 60,
      "videoUrl": "https://example.com/mountain-climbers.mp4",
      "instructions":
          "Start in plank position and alternate bringing knees to chest in a running motion.",
      "muscleGroups": ["Core", "Shoulders", "Legs"],
      "difficulty": "Advanced",
      "caloriesPerSet": 15,
    },
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    _preventScreenLock();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _allowScreenLock();
    super.dispose();
  }

  void _preventScreenLock() {
    // Keep screen awake during workout
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  }

  void _allowScreenLock() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  Map<String, dynamic> get _currentExercise =>
      _workoutExercises[_currentExerciseIndex];

  void _completeSet() {
    HapticFeedback.heavyImpact();

    setState(() {
      _completedSets++;
      _totalCaloriesBurned += (_currentExercise["caloriesPerSet"] as int);

      if (_currentSet < (_currentExercise["totalSets"] as int)) {
        _currentSet++;
        _startRestTimer();
      } else {
        _moveToNextExercise();
      }
    });
  }

  void _startRestTimer() {
    setState(() {
      _isRestActive = true;
    });

    _timerKey.currentState?.startRestTimer();

    // Auto-advance after rest period
    Future.delayed(Duration(seconds: _currentExercise["restTime"] as int), () {
      if (mounted && _isRestActive) {
        setState(() {
          _isRestActive = false;
        });
        HapticFeedback.lightImpact();
      }
    });
  }

  void _skipExercise() {
    HapticFeedback.mediumImpact();
    _moveToNextExercise();
  }

  void _moveToNextExercise() {
    if (_currentExerciseIndex < _workoutExercises.length - 1) {
      setState(() {
        _currentExerciseIndex++;
        _currentSet = 1;
        _isRestActive = false;
      });
    } else {
      _completeWorkout();
    }
  }

  void _moveToPreviousExercise() {
    if (_currentExerciseIndex > 0) {
      setState(() {
        _currentExerciseIndex--;
        _currentSet = 1;
        _isRestActive = false;
      });
    }
  }

  void _completeWorkout() {
    HapticFeedback.heavyImpact();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'celebration',
              color: AppTheme.getSuccessColor(true),
              size: 28,
            ),
            SizedBox(width: 2.w),
            Text(
              'Workout Complete!',
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                color: AppTheme.getSuccessColor(true),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Great job! Here\'s your workout summary:',
              style: AppTheme.lightTheme.textTheme.bodyLarge,
            ),
            SizedBox(height: 2.h),
            _buildSummaryRow('Sets Completed', _completedSets.toString()),
            _buildSummaryRow('Exercises', '${_workoutExercises.length}'),
            _buildSummaryRow('Calories Burned', '~$_totalCaloriesBurned kcal'),
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primaryContainer
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Performance Insights',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Excellent form consistency! Your pose accuracy averaged 87%. Consider increasing weight for push-ups next session.',
                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/dashboard-home');
            },
            child: Text('View Progress'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/dashboard-home');
            },
            child: Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _endWorkout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'End Workout?',
          style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to end this workout session? Your progress will be saved.',
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Continue'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/dashboard-home');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.getAccentColor(true),
            ),
            child: Text('End Workout'),
          ),
        ],
      ),
    );
  }

  void _toggleView() {
    setState(() {
      _showVideo = !_showVideo;
    });
  }

  void _onPoseDetected(Map<String, dynamic> poseData) {
    // Handle pose detection feedback
    if (poseData['status'] == 'good_form') {
      HapticFeedback.lightImpact();
    } else if (poseData['status'] == 'poor_form') {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Status Bar
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _endWorkout,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: AppTheme.getAccentColor(true)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.getAccentColor(true),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomIconWidget(
                            iconName: 'stop',
                            color: AppTheme.getAccentColor(true),
                            size: 16,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            'End Workout',
                            style: AppTheme.lightTheme.textTheme.labelMedium
                                ?.copyWith(
                              color: AppTheme.getAccentColor(true),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        'Exercise ${_currentExerciseIndex + 1} of ${_workoutExercises.length}',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '$_completedSets sets completed',
                        style:
                            AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _toggleView,
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primaryContainer
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: CustomIconWidget(
                        iconName: _showVideo ? 'videocam' : 'camera_alt',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  children: [
                    // Exercise Header
                    ExerciseHeaderWidget(
                      exerciseName: _currentExercise["name"] as String,
                      targetReps: _currentExercise["targetReps"] as String,
                      currentSet: _currentSet.toString(),
                      totalSets:
                          (_currentExercise["totalSets"] as int).toString(),
                    ),
                    SizedBox(height: 3.h),

                    // Timer
                    WorkoutTimerWidget(
                      key: _timerKey,
                      isRestTimer: _isRestActive,
                      restDuration: _currentExercise["restTime"] as int,
                      onTimerComplete: () {
                        setState(() {
                          _isRestActive = false;
                        });
                      },
                    ),
                    SizedBox(height: 3.h),

                    // Video or Pose Detection
                    _showVideo
                        ? ExerciseVideoWidget(
                            videoUrl: _currentExercise["videoUrl"] as String,
                            exerciseName: _currentExercise["name"] as String,
                            isPlaying: _isVideoPlaying,
                            onPlayPause: () {
                              setState(() {
                                _isVideoPlaying = !_isVideoPlaying;
                              });
                            },
                          )
                        : PoseDetectionWidget(
                            isActive: _isPoseDetectionActive,
                            onPoseDetected: _onPoseDetected,
                          ),
                    SizedBox(height: 3.h),

                    // Exercise Instructions
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CustomIconWidget(
                                iconName: 'info_outline',
                                color: AppTheme.lightTheme.colorScheme.primary,
                                size: 20,
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'Instructions',
                                style: AppTheme.lightTheme.textTheme.titleSmall
                                    ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            _currentExercise["instructions"] as String,
                            style: AppTheme.lightTheme.textTheme.bodyMedium,
                          ),
                          SizedBox(height: 2.h),
                          Wrap(
                            spacing: 2.w,
                            runSpacing: 1.h,
                            children: (_currentExercise["muscleGroups"] as List)
                                .map((muscle) {
                              return Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 2.w, vertical: 0.5.h),
                                decoration: BoxDecoration(
                                  color: AppTheme.lightTheme.colorScheme.primary
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  muscle as String,
                                  style: AppTheme.lightTheme.textTheme.bodySmall
                                      ?.copyWith(
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h), // Space for bottom buttons
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Action Buttons
      bottomSheet: WorkoutActionButtonsWidget(
        onCompleteSet: _completeSet,
        onSkipExercise: _skipExercise,
        onStartRest: () {
          if (!_isRestActive) {
            _startRestTimer();
          }
        },
        onPreviousExercise: _moveToPreviousExercise,
        onNextExercise: _moveToNextExercise,
        isRestActive: _isRestActive,
        canGoBack: _currentExerciseIndex > 0,
        canGoNext: _currentExerciseIndex < _workoutExercises.length - 1,
      ),
    );
  }
}