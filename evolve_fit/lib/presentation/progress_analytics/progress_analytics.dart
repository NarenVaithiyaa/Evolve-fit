import 'dart:convert';
import 'package:universal_html/html.dart' as html;
import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/achievement_badges_widget.dart';
import './widgets/ai_insights_section.dart';
import './widgets/goal_tracking_section.dart';
import './widgets/interactive_chart_widget.dart';
import './widgets/metric_category_tabs.dart';
import './widgets/metrics_summary_card.dart';
import './widgets/time_period_selector.dart';

class ProgressAnalytics extends StatefulWidget {
  const ProgressAnalytics({Key? key}) : super(key: key);

  @override
  State<ProgressAnalytics> createState() => _ProgressAnalyticsState();
}

class _ProgressAnalyticsState extends State<ProgressAnalytics>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedTimePeriod = 'Month';
  String _selectedCategory = 'Body Composition';
  bool _isLoadingInsights = false;
  bool _isRefreshing = false;

  final List<String> _timePeriods = ['Week', 'Month', 'Quarter', 'Year'];
  final List<String> _categories = [
    'Body Composition',
    'Strength Gains',
    'Cardio Performance',
    'Nutrition Compliance'
  ];

  // Mock data for analytics
  final List<Map<String, dynamic>> _summaryMetrics = [
    {
      'title': 'Weight Lost',
      'value': '8.5',
      'unit': 'lbs',
      'changePercentage': 12.3,
      'isPositive': true,
      'accentColor': AppTheme.getSuccessColor(false),
    },
    {
      'title': 'Workouts',
      'value': '24',
      'unit': 'sessions',
      'changePercentage': 15.8,
      'isPositive': true,
      'accentColor': AppTheme.primaryLight,
    },
    {
      'title': 'Avg Heart Rate',
      'value': '142',
      'unit': 'bpm',
      'changePercentage': -3.2,
      'isPositive': false,
      'accentColor': AppTheme.getWarningColor(false),
    },
    {
      'title': 'Calories Burned',
      'value': '12.4k',
      'unit': 'kcal',
      'changePercentage': 18.7,
      'isPositive': true,
      'accentColor': AppTheme.getAccentColor(false),
    },
  ];

  final Map<String, List<Map<String, dynamic>>> _chartData = {
    'Body Composition': [
      {'label': 'Week 1', 'value': 185.2},
      {'label': 'Week 2', 'value': 184.1},
      {'label': 'Week 3', 'value': 182.8},
      {'label': 'Week 4', 'value': 181.5},
      {'label': 'Week 5', 'value': 180.3},
      {'label': 'Week 6', 'value': 179.1},
    ],
    'Strength Gains': [
      {'label': 'Chest', 'value': 185},
      {'label': 'Back', 'value': 165},
      {'label': 'Legs', 'value': 225},
      {'label': 'Shoulders', 'value': 95},
      {'label': 'Arms', 'value': 75},
    ],
    'Cardio Performance': [
      {'label': 'Running', 'value': 35.5},
      {'label': 'Cycling', 'value': 28.3},
      {'label': 'Swimming', 'value': 15.2},
      {'label': 'HIIT', 'value': 21.0},
    ],
    'Nutrition Compliance': [
      {'label': 'Protein', 'value': 85.2},
      {'label': 'Carbs', 'value': 78.9},
      {'label': 'Fats', 'value': 92.1},
      {'label': 'Water', 'value': 67.8},
    ],
  };

  final List<Map<String, dynamic>> _aiInsights = [
    {
      'type': 'achievement',
      'title': 'Consistency Champion!',
      'description':
          'You\'ve maintained a 6-day workout streak this month. Your dedication is paying off with a 12% improvement in strength metrics.',
      'action': 'View detailed strength progress',
    },
    {
      'type': 'recommendation',
      'title': 'Optimize Recovery Time',
      'description':
          'Your workout intensity has increased 18% but recovery metrics suggest you need more rest days. Consider adding 1-2 active recovery sessions.',
      'action': 'Schedule recovery workouts',
    },
    {
      'type': 'warning',
      'title': 'Hydration Alert',
      'description':
          'Your water intake has dropped 15% below your target this week. Proper hydration is crucial for performance and recovery.',
      'action': 'Set hydration reminders',
    },
  ];

  final List<Map<String, dynamic>> _goals = [
    {
      'title': 'Weight Loss Goal',
      'description': 'Lose 15 pounds by summer',
      'current': 8.5,
      'target': 15.0,
      'unit': 'lbs',
      'targetDate': 'June 30, 2025',
    },
    {
      'title': 'Strength Training',
      'description': 'Complete 100 strength sessions',
      'current': 67,
      'target': 100,
      'unit': 'sessions',
      'targetDate': 'December 31, 2025',
    },
    {
      'title': 'Cardio Endurance',
      'description': 'Run 5K under 25 minutes',
      'current': 28.5,
      'target': 25.0,
      'unit': 'minutes',
      'targetDate': 'August 15, 2025',
    },
  ];

  final List<Map<String, dynamic>> _achievements = [
    {
      'title': 'First Milestone',
      'description': 'Completed your first workout',
      'icon': 'fitness_center',
      'unlocked': true,
      'date': 'Jan 15, 2025',
    },
    {
      'title': 'Week Warrior',
      'description': 'Worked out 7 days in a row',
      'icon': 'local_fire_department',
      'unlocked': true,
      'date': 'Feb 3, 2025',
    },
    {
      'title': 'Strength Beast',
      'description': 'Lifted 1000 lbs total in one session',
      'icon': 'emoji_events',
      'unlocked': true,
      'date': 'Feb 18, 2025',
    },
    {
      'title': 'Cardio King',
      'description': 'Burned 500+ calories in cardio',
      'icon': 'directions_run',
      'unlocked': false,
      'date': null,
    },
    {
      'title': 'Nutrition Master',
      'description': 'Hit macro targets for 30 days',
      'icon': 'restaurant',
      'unlocked': false,
      'date': null,
    },
    {
      'title': 'Transformation',
      'description': 'Lost 20 pounds total',
      'icon': 'trending_down',
      'unlocked': false,
      'date': null,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this, initialIndex: 5);
    _loadAiInsights();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      appBar: _buildAppBar(context, isDark),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: isDark
            ? AppTheme.darkTheme.primaryColor
            : AppTheme.lightTheme.primaryColor,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTabBar(isDark),
                  SizedBox(height: 2.h),
                  _buildTimePeriodSelector(),
                  SizedBox(height: 3.h),
                  _buildSummaryMetrics(),
                  SizedBox(height: 3.h),
                  _buildCategoryTabs(),
                  SizedBox(height: 2.h),
                  _buildMainChart(isDark),
                  SizedBox(height: 2.h),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: AiInsightsSection(
                insights: _aiInsights,
                isLoading: _isLoadingInsights,
              ),
            ),
            SliverToBoxAdapter(
              child: GoalTrackingSection(goals: _goals),
            ),
            SliverToBoxAdapter(
              child: AchievementBadgesWidget(achievements: _achievements),
            ),
            SliverToBoxAdapter(
              child: SizedBox(height: 10.h),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(isDark),
      floatingActionButton: _buildFloatingActionButton(isDark),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isDark) {
    return AppBar(
      title: Text(
        'Progress Analytics',
        style: Theme.of(context).appBarTheme.titleTextStyle,
      ),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: _showFilterOptions,
          icon: CustomIconWidget(
            iconName: 'tune',
            color: isDark
                ? AppTheme.darkTheme.appBarTheme.iconTheme!.color!
                : AppTheme.lightTheme.appBarTheme.iconTheme!.color!,
            size: 6.w,
          ),
        ),
        IconButton(
          onPressed: _exportData,
          icon: CustomIconWidget(
            iconName: 'file_download',
            color: isDark
                ? AppTheme.darkTheme.appBarTheme.iconTheme!.color!
                : AppTheme.lightTheme.appBarTheme.iconTheme!.color!,
            size: 6.w,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(bool isDark) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: isDark
            ? AppTheme.darkTheme.tabBarTheme.labelColor
            : AppTheme.lightTheme.tabBarTheme.labelColor,
        unselectedLabelColor: isDark
            ? AppTheme.darkTheme.tabBarTheme.unselectedLabelColor
            : AppTheme.lightTheme.tabBarTheme.unselectedLabelColor,
        indicatorColor: isDark
            ? AppTheme.darkTheme.tabBarTheme.indicatorColor
            : AppTheme.lightTheme.tabBarTheme.indicatorColor,
        labelStyle: isDark
            ? AppTheme.darkTheme.tabBarTheme.labelStyle
            : AppTheme.lightTheme.tabBarTheme.labelStyle,
        unselectedLabelStyle: isDark
            ? AppTheme.darkTheme.tabBarTheme.unselectedLabelStyle
            : AppTheme.lightTheme.tabBarTheme.unselectedLabelStyle,
        onTap: _handleTabChange,
        tabs: [
          Tab(text: 'Home'),
          Tab(text: 'Workout'),
          Tab(text: 'Meals'),
          Tab(text: 'Scanner'),
          Tab(text: '3D Avatar'),
          Tab(text: 'Progress'),
        ],
      ),
    );
  }

  Widget _buildTimePeriodSelector() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: TimePeriodSelector(
        periods: _timePeriods,
        selectedPeriod: _selectedTimePeriod,
        onPeriodChanged: (period) {
          setState(() {
            _selectedTimePeriod = period;
          });
          _updateChartsForPeriod(period);
        },
      ),
    );
  }

  Widget _buildSummaryMetrics() {
    return SizedBox(
      height: 20.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: _summaryMetrics.length,
        itemBuilder: (context, index) {
          final metric = _summaryMetrics[index];
          return Padding(
            padding: EdgeInsets.only(right: 3.w),
            child: MetricsSummaryCard(
              title: metric['title'] as String,
              value: metric['value'] as String,
              unit: metric['unit'] as String,
              changePercentage: metric['changePercentage'] as double,
              isPositive: metric['isPositive'] as bool,
              accentColor: metric['accentColor'] as Color,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return MetricCategoryTabs(
      categories: _categories,
      selectedCategory: _selectedCategory,
      onCategoryChanged: (category) {
        setState(() {
          _selectedCategory = category;
        });
        HapticFeedback.lightImpact();
      },
    );
  }

  Widget _buildMainChart(bool isDark) {
    final chartData = _chartData[_selectedCategory] ?? [];
    String chartType = 'line';

    switch (_selectedCategory) {
      case 'Body Composition':
        chartType = 'line';
        break;
      case 'Strength Gains':
        chartType = 'bar';
        break;
      case 'Cardio Performance':
        chartType = 'pie';
        break;
      case 'Nutrition Compliance':
        chartType = 'pie';
        break;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: InteractiveChartWidget(
        chartType: chartType,
        title: _selectedCategory,
        data: chartData,
        primaryColor: isDark
            ? AppTheme.darkTheme.primaryColor
            : AppTheme.lightTheme.primaryColor,
      ),
    );
  }

  Widget _buildBottomNavigationBar(bool isDark) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: isDark
          ? AppTheme.darkTheme.bottomNavigationBarTheme.backgroundColor
          : AppTheme.lightTheme.bottomNavigationBarTheme.backgroundColor,
      selectedItemColor: isDark
          ? AppTheme.darkTheme.bottomNavigationBarTheme.selectedItemColor
          : AppTheme.lightTheme.bottomNavigationBarTheme.selectedItemColor,
      unselectedItemColor: isDark
          ? AppTheme.darkTheme.bottomNavigationBarTheme.unselectedItemColor
          : AppTheme.lightTheme.bottomNavigationBarTheme.unselectedItemColor,
      currentIndex: 5,
      onTap: _handleBottomNavTap,
      items: [
        BottomNavigationBarItem(
          icon: CustomIconWidget(
              iconName: 'home',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.unselectedItemColor!
                  : AppTheme.lightTheme.bottomNavigationBarTheme
                      .unselectedItemColor!),
          activeIcon: CustomIconWidget(
              iconName: 'home',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.selectedItemColor!
                  : AppTheme
                      .lightTheme.bottomNavigationBarTheme.selectedItemColor!),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
              iconName: 'fitness_center',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.unselectedItemColor!
                  : AppTheme.lightTheme.bottomNavigationBarTheme
                      .unselectedItemColor!),
          activeIcon: CustomIconWidget(
              iconName: 'fitness_center',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.selectedItemColor!
                  : AppTheme
                      .lightTheme.bottomNavigationBarTheme.selectedItemColor!),
          label: 'Workout',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
              iconName: 'restaurant',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.unselectedItemColor!
                  : AppTheme.lightTheme.bottomNavigationBarTheme
                      .unselectedItemColor!),
          activeIcon: CustomIconWidget(
              iconName: 'restaurant',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.selectedItemColor!
                  : AppTheme
                      .lightTheme.bottomNavigationBarTheme.selectedItemColor!),
          label: 'Meals',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
              iconName: 'qr_code_scanner',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.unselectedItemColor!
                  : AppTheme.lightTheme.bottomNavigationBarTheme
                      .unselectedItemColor!),
          activeIcon: CustomIconWidget(
              iconName: 'qr_code_scanner',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.selectedItemColor!
                  : AppTheme
                      .lightTheme.bottomNavigationBarTheme.selectedItemColor!),
          label: 'Scanner',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
              iconName: 'view_in_ar',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.unselectedItemColor!
                  : AppTheme.lightTheme.bottomNavigationBarTheme
                      .unselectedItemColor!),
          activeIcon: CustomIconWidget(
              iconName: 'view_in_ar',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.selectedItemColor!
                  : AppTheme
                      .lightTheme.bottomNavigationBarTheme.selectedItemColor!),
          label: '3D Avatar',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
              iconName: 'analytics',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.unselectedItemColor!
                  : AppTheme.lightTheme.bottomNavigationBarTheme
                      .unselectedItemColor!),
          activeIcon: CustomIconWidget(
              iconName: 'analytics',
              size: 6.w,
              color: isDark
                  ? AppTheme
                      .darkTheme.bottomNavigationBarTheme.selectedItemColor!
                  : AppTheme
                      .lightTheme.bottomNavigationBarTheme.selectedItemColor!),
          label: 'Progress',
        ),
      ],
    );
  }

  Widget _buildFloatingActionButton(bool isDark) {
    return FloatingActionButton(
      onPressed: _shareProgress,
      backgroundColor: isDark
          ? AppTheme.darkTheme.floatingActionButtonTheme.backgroundColor
          : AppTheme.lightTheme.floatingActionButtonTheme.backgroundColor,
      foregroundColor: isDark
          ? AppTheme.darkTheme.floatingActionButtonTheme.foregroundColor
          : AppTheme.lightTheme.floatingActionButtonTheme.foregroundColor,
      child: CustomIconWidget(
        iconName: 'share',
        size: 6.w,
        color: isDark
            ? AppTheme.darkTheme.floatingActionButtonTheme.foregroundColor!
            : AppTheme.lightTheme.floatingActionButtonTheme.foregroundColor!,
      ),
    );
  }

  void _handleTabChange(int index) {
    final routes = [
      '/dashboard-home',
      '/workout-session',
      '/ai-meal-planner',
      '/equipment-scanner',
      '/3d-avatar-progress',
      '/progress-analytics',
    ];

    if (index != 5) {
      Navigator.pushReplacementNamed(context, routes[index]);
    }
  }

  void _handleBottomNavTap(int index) {
    final routes = [
      '/dashboard-home',
      '/workout-session',
      '/ai-meal-planner',
      '/equipment-scanner',
      '/3d-avatar-progress',
      '/progress-analytics',
    ];

    if (index != 5) {
      Navigator.pushReplacementNamed(context, routes[index]);
    }
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate data refresh
    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _isRefreshing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Analytics updated with latest data'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _updateChartsForPeriod(String period) {
    // Update chart data based on selected time period
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Updated charts for $period view'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _loadAiInsights() async {
    setState(() {
      _isLoadingInsights = true;
    });

    // Simulate AI processing time
    await Future.delayed(Duration(seconds: 3));

    setState(() {
      _isLoadingInsights = false;
    });
  }

  void _showFilterOptions() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 60.h,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(5.w)),
        ),
        child: Column(
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(1.w),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Text(
                'Filter Options',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            SizedBox(height: 3.h),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                children: [
                  _buildFilterSection('Date Range', [
                    'Last 7 days',
                    'Last 30 days',
                    'Last 3 months',
                    'Last year',
                    'Custom range'
                  ]),
                  SizedBox(height: 3.h),
                  _buildFilterSection('Metrics', [
                    'Weight',
                    'Body Fat %',
                    'Muscle Mass',
                    'BMI',
                    'All metrics'
                  ]),
                  SizedBox(height: 3.h),
                  _buildFilterSection('Workout Types', [
                    'Strength',
                    'Cardio',
                    'Flexibility',
                    'Sports',
                    'All types'
                  ]),
                  SizedBox(height: 5.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Reset'),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _applyFilters();
                          },
                          child: Text('Apply Filters'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection(String title, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(height: 1.h),
        ...options
            .map((option) => CheckboxListTile(
                  title: Text(option),
                  value: false,
                  onChanged: (value) {},
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ))
            .toList(),
      ],
    );
  }

  void _applyFilters() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Filters applied successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _exportData() async {
    try {
      final exportData = {
        'export_date': DateTime.now().toIso8601String(),
        'time_period': _selectedTimePeriod,
        'summary_metrics': _summaryMetrics,
        'chart_data': _chartData,
        'goals': _goals,
        'achievements':
            _achievements.where((a) => a['unlocked'] == true).toList(),
      };

      final jsonString = JsonEncoder.withIndent('  ').convert(exportData);
      final fileName =
          'evolve_fit_analytics_${DateTime.now().millisecondsSinceEpoch}.json';

      if (kIsWeb) {
        final bytes = utf8.encode(jsonString);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", fileName)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$fileName');
        await file.writeAsString(jsonString);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Analytics data exported successfully'),
          duration: Duration(seconds: 3),
          action: SnackBarAction(
            label: 'View',
            onPressed: () {},
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed. Please try again.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _shareProgress() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 35.h,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(5.w)),
        ),
        child: Column(
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(1.w),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Text(
                'Share Progress',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            SizedBox(height: 3.h),
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                children: [
                  _buildShareOption(
                      'Social Media', 'share', () => _handleShare('social')),
                  _buildShareOption(
                      'Trainer', 'person', () => _handleShare('trainer')),
                  _buildShareOption('PDF Report', 'picture_as_pdf',
                      () => _handleShare('pdf')),
                  _buildShareOption(
                      'Image', 'image', () => _handleShare('image')),
                  _buildShareOption(
                      'Email', 'email', () => _handleShare('email')),
                  _buildShareOption(
                      'Copy Link', 'link', () => _handleShare('link')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOption(String title, String iconName, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 15.w,
            height: 15.w,
            decoration: BoxDecoration(
              color: (isDark
                      ? AppTheme.darkTheme.primaryColor
                      : AppTheme.lightTheme.primaryColor)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(3.w),
            ),
            child: CustomIconWidget(
              iconName: iconName,
              color: isDark
                  ? AppTheme.darkTheme.primaryColor
                  : AppTheme.lightTheme.primaryColor,
              size: 7.w,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _handleShare(String type) {
    Navigator.pop(context);
    HapticFeedback.lightImpact();

    String message;
    switch (type) {
      case 'social':
        message = 'Progress shared to social media';
        break;
      case 'trainer':
        message = 'Progress sent to your trainer';
        break;
      case 'pdf':
        message = 'PDF report generated and shared';
        break;
      case 'image':
        message = 'Progress image created and shared';
        break;
      case 'email':
        message = 'Progress report sent via email';
        break;
      case 'link':
        message = 'Progress link copied to clipboard';
        break;
      default:
        message = 'Progress shared successfully';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
