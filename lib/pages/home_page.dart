import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../widgets/hero_banner.dart';
import '../widgets/procedure_card.dart';

class HomePage extends StatelessWidget {
  final String lang;
  final bool isDark;

  const HomePage({
    super.key,
    required this.lang,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Directionality(
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Banner
            HeroBanner(lang: lang, isDark: isDark),
            const SizedBox(height: 20),
            // Popular Procedures Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                AppStrings.get('popularProcedures', lang),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Cards Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.78,
                children: [
                  ProcedureCard(
                    titleKey: 'idCardRenewal',
                    descKey: 'idCardRenewalDesc',
                    icon: Icons.credit_card,
                    lang: lang,
                    isDark: isDark,
                  ),
                  ProcedureCard(
                    titleKey: 'businessRegistration',
                    descKey: 'businessRegistrationDesc',
                    icon: Icons.business_center,
                    lang: lang,
                    isDark: isDark,
                  ),
                  ProcedureCard(
                    titleKey: 'passportServices',
                    descKey: 'passportServicesDesc',
                    icon: Icons.menu_book,
                    lang: lang,
                    isDark: isDark,
                  ),
                  ProcedureCard(
                    titleKey: 'ministryDirectory',
                    descKey: 'ministryDirectoryDesc',
                    icon: Icons.account_balance,
                    lang: lang,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
