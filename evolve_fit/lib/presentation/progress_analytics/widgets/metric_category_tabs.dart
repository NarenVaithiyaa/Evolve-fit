import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class MetricCategoryTabs extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final Function(String) onCategoryChanged;

  const MetricCategoryTabs({
    Key? key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 6.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;

          return GestureDetector(
            onTap: () => onCategoryChanged(category),
            child: Container(
              margin: EdgeInsets.only(right: 3.w),
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark
                        ? AppTheme.darkTheme.primaryColor
                        : AppTheme.lightTheme.primaryColor)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6.w),
                border: Border.all(
                  color: isSelected
                      ? (isDark
                          ? AppTheme.darkTheme.primaryColor
                          : AppTheme.lightTheme.primaryColor)
                      : (isDark ? AppTheme.dividerDark : AppTheme.dividerLight),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  category,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isSelected
                            ? (isDark
                                ? AppTheme.darkTheme.colorScheme.onPrimary
                                : AppTheme.lightTheme.colorScheme.onPrimary)
                            : (isDark
                                ? AppTheme.textMediumEmphasisDark
                                : AppTheme.textMediumEmphasisLight),
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
