import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class ServicesPage extends StatefulWidget {
  final String lang;
  final bool isDark;

  const ServicesPage({super.key, required this.lang, required this.isDark});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _allCategories = [];
  List<Map<String, dynamic>> _filteredCategories = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _loadServices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    try {
      final jsonString = await rootBundle.loadString('lib/json/services.json');
      final data = json.decode(jsonString) as Map<String, dynamic>;
      final categories = data['digital_services_syria'] as List<dynamic>;
      setState(() {
        _allCategories = categories.cast<Map<String, dynamic>>();
        _filteredCategories = List.from(_allCategories);
        _isLoading = false;
      });
      _fadeController.forward();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterServices(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredCategories = List.from(_allCategories);
      });
      return;
    }

    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredCategories = _allCategories
          .map((category) {
            final categoryNameAr = (category['category_ar'] as String)
                .toLowerCase();
            final categoryNameEn = (category['category_en'] as String)
                .toLowerCase();
            final filteredServices = (category['services'] as List<dynamic>)
                .where((service) {
                  final serviceMap = service as Map<String, dynamic>;
                  final nameAr = (serviceMap['name_ar'] as String)
                      .toLowerCase();
                  final nameEn = (serviceMap['name_en'] as String)
                      .toLowerCase();
                  final descAr = (serviceMap['description_ar'] as String)
                      .toLowerCase();
                  final descEn = (serviceMap['description_en'] as String)
                      .toLowerCase();
                  return nameAr.contains(lowerQuery) ||
                      nameEn.contains(lowerQuery) ||
                      descAr.contains(lowerQuery) ||
                      descEn.contains(lowerQuery);
                })
                .toList();
            if (filteredServices.isEmpty &&
                !categoryNameAr.contains(lowerQuery) &&
                !categoryNameEn.contains(lowerQuery)) {
              return null;
            }
            return {
              'category_ar': category['category_ar'],
              'category_en': category['category_en'],
              'services': filteredServices,
            };
          })
          .whereType<Map<String, dynamic>>()
          .toList();
    });
  }

  IconData _categoryIcon(String categoryName) {
    if (categoryName.contains('سجل') || categoryName.contains('Civil')) {
      return Icons.badge;
    }
    if (categoryName.contains('جواز') || categoryName.contains('Passport')) {
      return Icons.travel_explore;
    }
    if (categoryName.contains('عقاري') ||
        categoryName.contains('Real Estate')) {
      return Icons.apartment;
    }
    if (categoryName.contains('تعليم') || categoryName.contains('Education')) {
      return Icons.school;
    }
    if (categoryName.contains('اتصالات') || categoryName.contains('Telecom')) {
      return Icons.phonelink;
    }
    return Icons.article;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final lang = widget.lang;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Directionality(
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Text(
                AppStrings.get('servicesPageTitle', lang),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ),
            // Search Bar
            _buildSearchBar(isDark, lang),
            // Content
            _isLoading
                ? _buildLoadingState(isDark)
                : _filteredCategories.isEmpty
                    ? _buildEmptyState(isDark, lang)
                    : FadeTransition(
                        opacity: _fadeAnimation,
                        child: _buildCategoriesList(isDark, lang),
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, String lang) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.emeraldShadowLight.withValues(alpha: 0.8)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
          width: 1.5,
        ),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterServices,
        style: TextStyle(
          color: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: AppStrings.get('searchServices', lang),
          hintStyle: TextStyle(
            color: isDark
                ? AppColors.darkTextSecondary.withValues(alpha: 0.7)
                : AppColors.lightTextSecondary.withValues(alpha: 0.7),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isDark ? AppColors.goldenWheat : AppColors.forest,
            size: 22,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    _filterServices('');
                  },
                  child: Icon(
                    Icons.close_rounded,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildCategoriesList(bool isDark, String lang) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: _filteredCategories.length,
        itemBuilder: (context, index) {
          final category = _filteredCategories[index];
          final services = category['services'] as List<dynamic>;
          final categoryName = lang == 'ar'
              ? category['category_ar'] as String
              : category['category_en'] as String;

          return _buildCategoryCard(category, services, categoryName, isDark, lang);
        },
      ),
    );
  }

  Widget _buildCategoryCard(
    Map<String, dynamic> category,
    List<dynamic> services,
    String categoryName,
    bool isDark,
    String lang,
  ) {
    return GestureDetector(
      onTap: () => _showServicesSheet(category, services, categoryName, isDark, lang),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [AppColors.emeraldShadowLight, AppColors.emeraldShadow]
                        : [AppColors.forest, AppColors.forestDark],
                  ),
                ),
                child: Icon(
                  _categoryIcon(categoryName),
                  color: isDark ? AppColors.goldenWheat : Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                categoryName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                '${services.length} ${AppStrings.get('servicesCount', lang)}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.goldenWheat : AppColors.forest,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showServicesSheet(
    Map<String, dynamic> category,
    List<dynamic> services,
    String categoryName,
    bool isDark,
    String lang,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Directionality(
          textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.emeraldShadowDark
                      : AppColors.ivoryMistLight,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Drag handle
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkTextSecondary.withValues(alpha: 0.4)
                            : AppColors.lightTextSecondary
                                .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isDark
                                    ? [
                                        AppColors.emeraldShadowLight,
                                        AppColors.emeraldShadow,
                                      ]
                                    : [
                                        AppColors.forest,
                                        AppColors.forestDark,
                                      ],
                              ),
                            ),
                            child: Icon(
                              _categoryIcon(categoryName),
                              color: isDark
                                  ? AppColors.goldenWheat
                                  : Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${AppStrings.get('servicesOf', lang)} $categoryName',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.lightTextPrimary,
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${services.length} ${AppStrings.get('servicesCount', lang)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? AppColors.goldenWheat
                                        : AppColors.forest,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDark
                                    ? AppColors.emeraldShadowLight
                                    : AppColors.lightCardBg,
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 20,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Divider
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      child: Divider(
                        height: 1,
                        color: isDark
                            ? AppColors.darkCardBorder
                            : AppColors.lightCardBorder,
                      ),
                    ),
                    // Services List
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: services.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _buildServiceItem(
                            services[index] as Map<String, dynamic>,
                            isDark,
                            lang,
                            index,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildServiceItem(
    Map<String, dynamic> service,
    bool isDark,
    String lang,
    int index,
  ) {
    final title = lang == 'ar'
        ? service['name_ar'] as String
        : service['name_en'] as String;
    final description = lang == 'ar'
        ? service['description_ar'] as String
        : service['description_en'] as String;
    final requirements = (lang == 'ar'
            ? service['requirements_ar'] as List<dynamic>
            : service['requirements_en'] as List<dynamic>)
        .cast<String>();

    return GestureDetector(
      onTap: () => _showServiceDetails(service, lang, isDark),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service Title Row
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: isDark
                          ? AppColors.goldenWheat.withValues(alpha: 0.15)
                          : AppColors.forest.withValues(alpha: 0.1),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.goldenWheat : AppColors.forest,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Description
              Text(
                description,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              // Requirements Section
              Row(
                children: [
                  Icon(
                    Icons.checklist_rounded,
                    size: 16,
                    color: isDark ? AppColors.goldenWheat : AppColors.forest,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppStrings.get('requirements', lang),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.goldenWheat
                          : AppColors.forest,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Requirements list
              ...requirements.map((req) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? AppColors.goldenWheatLight
                                  : AppColors.forestLight,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            req,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showServiceDetails(
    Map<String, dynamic> service,
    String lang,
    bool isDark,
  ) async {
    final title = lang == 'ar'
        ? service['name_ar'] as String
        : service['name_en'] as String;
    final description = lang == 'ar'
        ? service['description_ar'] as String
        : service['description_en'] as String;
    final requirements =
        (lang == 'ar'
                ? service['requirements_ar'] as List<dynamic>
                : service['requirements_en'] as List<dynamic>)
            .cast<String>();
    final url = service['official_url'] as String?;

    await showModalBottomSheet(
      context: context,
      backgroundColor: isDark
          ? AppColors.emeraldShadowDark
          : AppColors.ivoryMistWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.lightTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: isDark
                          ? AppColors.lightTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                description,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.get('requirements', lang),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.lightTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ...requirements.map(
                (requirement) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '• $requirement',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
              ),
              if (url != null && url.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  AppStrings.get('officialWebsite', lang),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.lightTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  url,
                  style: TextStyle(
                    color: AppColors.forestLight,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    AppStrings.get('close', lang),
                    style: TextStyle(
                      color: isDark
                          ? AppColors.lightTextPrimary
                          : AppColors.forest,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool isDark, String lang) {
    return SizedBox(
      height: 400,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                size: 50,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.get('noResults', lang),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.lightTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.get('tryDifferentSearch', lang),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return SizedBox(
      height: 400,
      child: Center(
        child: CircularProgressIndicator(
          color: isDark ? AppColors.forestLight : AppColors.forest,
        ),
      ),
    );
  }
}
