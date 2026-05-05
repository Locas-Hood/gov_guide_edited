import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class PlaceholderPage extends StatelessWidget {
  final String titleKey;
  final IconData icon;
  final String lang;
  final bool isDark;

  const PlaceholderPage({
    super.key,
    required this.titleKey,
    required this.icon,
    required this.lang,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon container with gradient
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [AppColors.emeraldShadowLight, AppColors.emeraldShadow]
                      : [
                          AppColors.forest.withValues(alpha: 0.1),
                          AppColors.forest.withValues(alpha: 0.2),
                        ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : AppColors.forest.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                size: 48,
                color: isDark ? AppColors.goldenWheat : AppColors.forest,
              ),
            ),
            const SizedBox(height: 24),
            // Title
            Text(
              AppStrings.get(titleKey, lang),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 12),
            // Coming Soon badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.goldenWheat.withValues(alpha: 0.2)
                    : AppColors.goldenWheat.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.goldenWheat.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                AppStrings.get('comingSoon', lang),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.goldenWheat
                      : AppColors.goldenWheatDark,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                AppStrings.get('comingSoonDesc', lang),
                style: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
