import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class AboutPage extends StatelessWidget {
  final String lang;
  final bool isDark;
  final void Function(int pageIndex) onFeatureTap;

  const AboutPage({
    super.key,
    required this.lang,
    required this.isDark,
    required this.onFeatureTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Directionality(
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.get('aboutPageTitle', lang),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                AppStrings.get('aboutIntroDesc', lang),
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(AppStrings.get('aboutPurposeTitle', lang)),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.track_changes_rounded,
                title: AppStrings.get('aboutPurposeHeading', lang),
                description: AppStrings.get('aboutPurposeDesc', lang),
              ),
              const SizedBox(height: 16),
              _buildSectionTitle(AppStrings.get('aboutFeaturesTitle', lang)),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.search_rounded,
                title: AppStrings.get('aboutFeature1Title', lang),
                description: AppStrings.get('aboutFeature1Desc', lang),
                onTap: () => onFeatureTap(1),
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.notifications_active_rounded,
                title: AppStrings.get('aboutFeature2Title', lang),
                description: AppStrings.get('aboutFeature2Desc', lang),
                onTap: () => onFeatureTap(2),
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.account_tree_rounded,
                title: AppStrings.get('aboutFeature3Title', lang),
                description: AppStrings.get('aboutFeature3Desc', lang),
                onTap: () => onFeatureTap(3),
              ),
              const SizedBox(height: 24),
              const SizedBox(height: 28),
              _buildSectionTitle(AppStrings.get('contactSupportTitle', lang)),
              const SizedBox(height: 12),
              Text(
                AppStrings.get('contactSupportDesc', lang),
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.email_outlined,
                    color: isDark ? AppColors.goldenWheat : AppColors.forest,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    AppStrings.get('supportEmail', lang),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.goldenWheat : AppColors.forest,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  AppStrings.get('aboutFooter', lang),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.goldenWheat : AppColors.forest,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.emeraldShadowDark.withValues(alpha: 0.18)
              : AppColors.ivoryMistLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? AppColors.darkCardBorder
                : AppColors.forest.withValues(alpha: 0.18),
          ),
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.goldenWheat.withValues(alpha: 0.2)
                    : AppColors.forest.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 24,
                color: isDark ? AppColors.goldenWheat : AppColors.forest,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: isDark ? AppColors.goldenWheat : AppColors.forest,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.emeraldShadowDark.withValues(alpha: 0.18)
            : AppColors.ivoryMistLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.darkCardBorder
              : AppColors.forest.withValues(alpha: 0.18),
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.goldenWheat.withValues(alpha: 0.2)
                  : AppColors.forest.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              size: 24,
              color: isDark ? AppColors.goldenWheat : AppColors.forest,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
