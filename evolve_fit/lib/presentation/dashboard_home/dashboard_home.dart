import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';
import './widgets/ai_insights_card.dart';
import './widgets/avatar_preview_card.dart';
import './widgets/quick_actions_card.dart';
import './widgets/recent_activity_card.dart';
import './widgets/today_stats_card.dart';
import './widgets/upcoming_section.dart';

class DashboardHome extends StatefulWidget {
  const DashboardHome({Key? key}) : super(key: key);

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isRefreshing = false;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;

  // Mock data
  final Map<String, dynamic> _todayStats = {
    'steps': 8542,
    'stepsGoal': 10000,
    'calories': 420,
    'caloriesGoal': 600,
    'water': 2.1,
    'waterGoal': 3.0,
  };

  final List<Map<String, dynamic>> _recentActivities = [
    {
      'id': 1,
      'type': 'workout',
      'title': 'Upper Body Strength',
      'subtitle': '45 min • 320 calories burned',
      'time': '2h ago',
    },
    {
      'id': 2,
      'type': 'meal',
      'title': 'Protein Smoothie',
      'subtitle': '280 calories • Post-workout',
      'time': '3h ago',
    },
    {
      'id': 3,
      'type': 'water',
      'title': 'Water Intake',
      'subtitle': '500ml logged',
      'time': '4h ago',
    },
    {
      'id': 4,
      'type': 'workout',
      'title': 'Morning Cardio',
      'subtitle': '30 min • 250 calories burned',
      'time': '6h ago',
    },
  ];

  final Map<String, dynamic> _aiInsights = {
    'summary':
        'Great progress this week! You\'ve maintained consistent workout frequency and improved your strength training performance by 12%. Your nutrition timing has been excellent, especially post-workout meals.',
    'score': 8.4,
    'details': [
      'Workout consistency increased by 15% compared to last week',
      'Average workout intensity improved from 7.2 to 8.1',
      'Protein intake is well-distributed throughout the day',
      'Sleep quality correlation with performance is strong at 0.85',
      'Consider adding 2 more rest days for optimal recovery',
    ],
  };

  final Map<String, dynamic> _avatarData = {
    'progressPercentage': 68.5,
    'lastUpdate': 'Yesterday',
    'bodyFatPercentage': 18.2,
    'muscleMass': 42.8,
  };

  final List<Map<String, dynamic>> _upcomingItems = [
    {
      'type': 'workout',
      'title': 'Leg Day Workout',
      'time': '6:00 PM',
      'description': 'Squats, deadlifts, and leg press routine',
    },
    {
      'type': 'meal',
      'title': 'Dinner Reminder',
      'time': '7:30 PM',
      'description': 'Grilled salmon with quinoa and vegetables',
    },
    {
      'type': 'reminder',
      'title': 'Bedtime Routine',
      'time': '10:00 PM',
      'description': 'Wind down and prepare for quality sleep',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeInOut),
    );
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Haptic feedback
    HapticFeedback.mediumImpact();

    // Simulate API call
    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _isRefreshing = false;
    });

    // Show success feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Data refreshed successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _onDeleteActivity(int index) {
    setState(() {
      _recentActivities.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Activity removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            // Implement undo functionality
          },
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                elevation: 0,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getGreeting()}, Alex',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    Text(
                      _getCurrentDate(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      // Navigate to notifications
                    },
                    icon: CustomIconWidget(
                      iconName: 'notifications_outlined',
                      color: Theme.of(context).colorScheme.onSurface,
                      size: 24,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // Navigate to settings
                    },
                    icon: CustomIconWidget(
                      iconName: 'settings_outlined',
                      color: Theme.of(context).colorScheme.onSurface,
                      size: 24,
                    ),
                  ),
                ],
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    SizedBox(height: 8),

                    // Today's Stats Card
                    TodayStatsCard(statsData: _todayStats),

                    SizedBox(height: 16),

                    // Quick Actions Card
                    QuickActionsCard(
                      onStartWorkout: () =>
                          Navigator.pushNamed(context, '/workout-session'),
                      onLogMeal: () =>
                          Navigator.pushNamed(context, '/ai-meal-planner'),
                      onScanEquipment: () =>
                          Navigator.pushNamed(context, '/equipment-scanner'),
                      onBodyCheckin: () =>
                          Navigator.pushNamed(context, '/3d-avatar-progress'),
                    ),

                    SizedBox(height: 16),

                    // Recent Activity Card
                    RecentActivityCard(
                      activities: _recentActivities,
                      onDeleteActivity: _onDeleteActivity,
                    ),

                    SizedBox(height: 16),

                    // AI Insights Card
                    AiInsightsCard(insightsData: _aiInsights),

                    SizedBox(height: 16),

                    // 3D Avatar Preview Card
                    AvatarPreviewCard(
                      avatarData: _avatarData,
                      onTapToView: () =>
                          Navigator.pushNamed(context, '/3d-avatar-progress'),
                    ),

                    SizedBox(height: 16),

                    // Upcoming Section
                    UpcomingSection(upcomingItems: _upcomingItems),

                    SizedBox(height: 100), // Space for FAB
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, '/workout-session'),
          icon: CustomIconWidget(
            iconName: 'play_arrow',
            color: Colors.white,
            size: 24,
          ),
          label: Text(
            'Start Workout',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppTheme.lightTheme.primaryColor,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          // Navigate to different screens based on index
          switch (index) {
            case 0:
              // Already on home
              break;
            case 1:
              Navigator.pushNamed(context, '/workout-session');
              break;
            case 2:
              Navigator.pushNamed(context, '/ai-meal-planner');
              break;
            case 3:
              Navigator.pushNamed(context, '/progress-analytics');
              break;
            case 4:
              // Navigate to profile
              break;
          }
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'home_outlined',
              color: _currentIndex == 0
                  ? AppTheme.lightTheme.primaryColor
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'home',
              color: AppTheme.lightTheme.primaryColor,
              size: 24,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'fitness_center_outlined',
              color: _currentIndex == 1
                  ? AppTheme.lightTheme.primaryColor
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'fitness_center',
              color: AppTheme.lightTheme.primaryColor,
              size: 24,
            ),
            label: 'Workouts',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'restaurant_outlined',
              color: _currentIndex == 2
                  ? AppTheme.lightTheme.primaryColor
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'restaurant',
              color: AppTheme.lightTheme.primaryColor,
              size: 24,
            ),
            label: 'Nutrition',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'analytics_outlined',
              color: _currentIndex == 3
                  ? AppTheme.lightTheme.primaryColor
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'analytics',
              color: AppTheme.lightTheme.primaryColor,
              size: 24,
            ),
            label: 'Progress',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'person_outlined',
              color: _currentIndex == 4
                  ? AppTheme.lightTheme.primaryColor
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'person',
              color: AppTheme.lightTheme.primaryColor,
              size: 24,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
