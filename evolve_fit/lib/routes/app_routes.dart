import 'package:flutter/material.dart';
import '../presentation/progress_analytics/progress_analytics.dart';
import '../presentation/equipment_scanner/equipment_scanner.dart';
import '../presentation/ai_meal_planner/ai_meal_planner.dart';
import '../presentation/3d_avatar_progress/3d_avatar_progress.dart';
import '../presentation/workout_session/workout_session.dart';
import '../presentation/dashboard_home/dashboard_home.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String progressAnalytics = '/progress-analytics';
  static const String equipmentScanner = '/equipment-scanner';
  static const String aiMealPlanner = '/ai-meal-planner';
  static const String avatarProgress3d = '/3d-avatar-progress';
  static const String workoutSession = '/workout-session';
  static const String dashboardHome = '/dashboard-home';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const ProgressAnalytics(),
    progressAnalytics: (context) => const ProgressAnalytics(),
    equipmentScanner: (context) => const EquipmentScanner(),
    aiMealPlanner: (context) => const AiMealPlanner(),
    avatarProgress3d: (context) => const ThreeDAvatarProgress(),
    workoutSession: (context) => const WorkoutSession(),
    dashboardHome: (context) => const DashboardHome(),
    // TODO: Add your other routes here
  };
}
