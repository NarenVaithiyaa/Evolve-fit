import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AiInsightsSection extends StatefulWidget {
  final List<Map<String, dynamic>> insights;
  final bool isLoading;

  const AiInsightsSection({
    Key? key,
    required this.insights,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<AiInsightsSection> createState() => _AiInsightsSectionState();
}

class _AiInsightsSectionState extends State<AiInsightsSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkTheme.cardColor
            : AppTheme.lightTheme.cardColor,
        borderRadius: BorderRadius.circular(3.w),
        boxShadow: [
          BoxShadow(
            color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color:
                        AppTheme.getSuccessColor(isDark).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                  child: CustomIconWidget(
                    iconName: 'psychology',
                    color: AppTheme.getSuccessColor(isDark),
                    size: 5.w,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Insights',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppTheme.textHighEmphasisDark
                                      : AppTheme.textHighEmphasisLight,
                                ),
                      ),
                      Text(
                        'Powered by Gemini AI',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppTheme.textMediumEmphasisDark
                                  : AppTheme.textMediumEmphasisLight,
                            ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _isExpanded = !_isExpanded),
                  child: CustomIconWidget(
                    iconName: _isExpanded ? 'expand_less' : 'expand_more',
                    color: isDark
                        ? AppTheme.textMediumEmphasisDark
                        : AppTheme.textMediumEmphasisLight,
                    size: 6.w,
                  ),
                ),
              ],
            ),
          ),
          if (widget.isLoading)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 5.w,
                    height: 5.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark
                            ? AppTheme.darkTheme.primaryColor
                            : AppTheme.lightTheme.primaryColor,
                      ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    'Analyzing your progress...',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppTheme.textMediumEmphasisDark
                              : AppTheme.textMediumEmphasisLight,
                        ),
                  ),
                ],
              ),
            ),
          if (!widget.isLoading && _isExpanded)
            Padding(
              padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 4.w),
              child: Column(
                children: widget.insights
                    .map((insight) =>
                        _buildInsightCard(context, insight, isDark))
                    .toList(),
              ),
            ),
          if (!widget.isLoading && !_isExpanded && widget.insights.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 4.w),
              child: _buildInsightCard(context, widget.insights.first, isDark),
            ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(
      BuildContext context, Map<String, dynamic> insight, bool isDark) {
    final type = insight['type'] as String;
    Color accentColor;
    IconData iconData;

    switch (type) {
      case 'achievement':
        accentColor = AppTheme.getSuccessColor(isDark);
        iconData = Icons.emoji_events;
        break;
      case 'recommendation':
        accentColor = isDark
            ? AppTheme.darkTheme.primaryColor
            : AppTheme.lightTheme.primaryColor;
        iconData = Icons.lightbulb_outline;
        break;
      case 'warning':
        accentColor = AppTheme.getWarningColor(isDark);
        iconData = Icons.warning_amber_outlined;
        break;
      default:
        accentColor = isDark
            ? AppTheme.darkTheme.primaryColor
            : AppTheme.lightTheme.primaryColor;
        iconData = Icons.info_outline;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(1.5.w),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(1.5.w),
            ),
            child: Icon(
              iconData,
              color: accentColor,
              size: 4.w,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight['title'] as String,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.textHighEmphasisDark
                            : AppTheme.textHighEmphasisLight,
                      ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  insight['description'] as String,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppTheme.textMediumEmphasisDark
                            : AppTheme.textMediumEmphasisLight,
                        height: 1.4,
                      ),
                ),
                if (insight['action'] != null) ...[
                  SizedBox(height: 1.h),
                  GestureDetector(
                    onTap: () =>
                        _handleInsightAction(insight['action'] as String),
                    child: Text(
                      insight['action'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleInsightAction(String action) {
    // Handle insight action taps
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Action: $action'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
