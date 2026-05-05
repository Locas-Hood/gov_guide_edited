import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class ProcedureCard extends StatelessWidget {
  final String titleKey;
  final String descKey;
  final IconData icon;
  final String lang;
  final bool isDark;
  final VoidCallback? onTap;

  const ProcedureCard({
    super.key,
    required this.titleKey,
    required this.descKey,
    required this.icon,
    required this.lang,
    required this.isDark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: lang == 'ar'
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.emeraldShadow
                        : AppColors.forest.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : AppColors.forest.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: isDark
                        ? AppColors.goldenWheat
                        : AppColors.forest,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 10),
                // Title
                Text(
                  AppStrings.get(titleKey, lang),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                  textDirection:
                      lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Description
                Text(
                  AppStrings.get(descKey, lang),
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    height: 1.3,
                  ),
                  textDirection:
                      lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                // Learn More button
                Align(
                  alignment: lang == 'ar'
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.goldenWheat
                          : AppColors.forest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      AppStrings.get('learnMore', lang),
                      style: TextStyle(
                        color: isDark ? AppColors.emeraldShadowDark : Colors.white,
                        fontSize: 11,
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
    );
  }
}
