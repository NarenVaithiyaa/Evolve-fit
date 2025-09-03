import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AchievementBadgesWidget extends StatefulWidget {
  final List<Map<String, dynamic>> achievements;

  const AchievementBadgesWidget({
    Key? key,
    required this.achievements,
  }) : super(key: key);

  @override
  State<AchievementBadgesWidget> createState() =>
      _AchievementBadgesWidgetState();
}

class _AchievementBadgesWidgetState extends State<AchievementBadgesWidget>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  int _selectedBadgeIndex = -1;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Achievements',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.textHighEmphasisDark
                            : AppTheme.textHighEmphasisLight,
                      ),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color:
                        AppTheme.getSuccessColor(isDark).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                  child: Text(
                    '${widget.achievements.where((a) => a['unlocked'] == true).length}/${widget.achievements.length}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.getSuccessColor(isDark),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          SizedBox(
            height: 25.h,
            child: GridView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 1.w),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 2.h,
                mainAxisSpacing: 3.w,
              ),
              itemCount: widget.achievements.length,
              itemBuilder: (context, index) {
                final achievement = widget.achievements[index];
                return _buildAchievementBadge(
                    context, achievement, index, isDark);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(BuildContext context,
      Map<String, dynamic> achievement, int index, bool isDark) {
    final isUnlocked = achievement['unlocked'] as bool;
    final isSelected = _selectedBadgeIndex == index;

    return GestureDetector(
      onTap: () => _handleBadgeTap(index, achievement),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: isSelected ? _scaleAnimation.value : 1.0,
            child: Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.darkTheme.cardColor
                    : AppTheme.lightTheme.cardColor,
                borderRadius: BorderRadius.circular(3.w),
                border: Border.all(
                  color: isUnlocked
                      ? AppTheme.getSuccessColor(isDark)
                      : (isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                  width: isUnlocked ? 2 : 1,
                ),
                boxShadow: [
                  if (isUnlocked)
                    BoxShadow(
                      color: AppTheme.getSuccessColor(isDark)
                          .withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: BoxDecoration(
                          color: isUnlocked
                              ? AppTheme.getSuccessColor(isDark)
                                  .withValues(alpha: 0.1)
                              : (isDark
                                      ? AppTheme.dividerDark
                                      : AppTheme.dividerLight)
                                  .withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                      ),
                      CustomIconWidget(
                        iconName: achievement['icon'] as String,
                        color: isUnlocked
                            ? AppTheme.getSuccessColor(isDark)
                            : (isDark
                                ? AppTheme.textDisabledDark
                                : AppTheme.textDisabledLight),
                        size: 6.w,
                      ),
                      if (isUnlocked)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            width: 3.w,
                            height: 3.w,
                            decoration: BoxDecoration(
                              color: AppTheme.getSuccessColor(isDark),
                              shape: BoxShape.circle,
                            ),
                            child: CustomIconWidget(
                              iconName: 'check',
                              color: isDark
                                  ? AppTheme.darkTheme.cardColor
                                  : AppTheme.lightTheme.cardColor,
                              size: 2.w,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    achievement['title'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isUnlocked
                              ? (isDark
                                  ? AppTheme.textHighEmphasisDark
                                  : AppTheme.textHighEmphasisLight)
                              : (isDark
                                  ? AppTheme.textDisabledDark
                                  : AppTheme.textDisabledLight),
                          fontWeight:
                              isUnlocked ? FontWeight.w600 : FontWeight.w400,
                        ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (achievement['date'] != null) ...[
                    SizedBox(height: 0.5.h),
                    Text(
                      achievement['date'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppTheme.textDisabledDark
                                : AppTheme.textDisabledLight,
                            fontSize: 2.5.sp,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleBadgeTap(int index, Map<String, dynamic> achievement) {
    setState(() {
      _selectedBadgeIndex = index;
    });

    _animationController.forward().then((_) {
      _animationController.reverse();
    });

    // Show achievement details
    _showAchievementDetails(achievement);
  }

  void _showAchievementDetails(Map<String, dynamic> achievement) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 40.h,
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
              child: Column(
                children: [
                  Container(
                    width: 20.w,
                    height: 20.w,
                    decoration: BoxDecoration(
                      color: (achievement['unlocked'] as bool)
                          ? AppTheme.getSuccessColor(isDark)
                              .withValues(alpha: 0.1)
                          : (isDark
                                  ? AppTheme.dividerDark
                                  : AppTheme.dividerLight)
                              .withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: CustomIconWidget(
                      iconName: achievement['icon'] as String,
                      color: (achievement['unlocked'] as bool)
                          ? AppTheme.getSuccessColor(isDark)
                          : (isDark
                              ? AppTheme.textDisabledDark
                              : AppTheme.textDisabledLight),
                      size: 10.w,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    achievement['title'] as String,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    achievement['description'] as String,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppTheme.textMediumEmphasisDark
                              : AppTheme.textMediumEmphasisLight,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  if (achievement['unlocked'] as bool &&
                      achievement['date'] != null) ...[
                    SizedBox(height: 2.h),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: AppTheme.getSuccessColor(isDark)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(2.w),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomIconWidget(
                            iconName: 'emoji_events',
                            color: AppTheme.getSuccessColor(isDark),
                            size: 5.w,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Unlocked on ${achievement['date']}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppTheme.getSuccessColor(isDark),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (!(achievement['unlocked'] as bool)) ...[
                    SizedBox(height: 2.h),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: (isDark
                                ? AppTheme.textDisabledDark
                                : AppTheme.textDisabledLight)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(2.w),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomIconWidget(
                            iconName: 'lock',
                            color: isDark
                                ? AppTheme.textDisabledDark
                                : AppTheme.textDisabledLight,
                            size: 5.w,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Keep working to unlock this!',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: isDark
                                      ? AppTheme.textDisabledDark
                                      : AppTheme.textDisabledLight,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
