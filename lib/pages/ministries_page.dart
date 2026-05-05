import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../widgets/ministry_card.dart';

/// Icon mapping from string icon names in data.json to Flutter Material Icons
IconData _mapIcon(String iconName) {
  const iconMap = <String, IconData>{
    'architecture': Icons.architecture,
    'gavel': Icons.gavel,
    'phone': Icons.phone,
    'feedback': Icons.feedback,
    'domain': Icons.domain,
    'swap_horiz': Icons.swap_horiz,
    'newspaper': Icons.newspaper,
    'badge': Icons.badge,
    'shopping_cart': Icons.shopping_cart,
    'description': Icons.description,
    'mosque': Icons.mosque,
    'business': Icons.business,
    'school': Icons.school,
    'translate': Icons.translate,
    'workspace_premium': Icons.workspace_premium,
    'app_registration': Icons.app_registration,
    'work': Icons.work,
    'model_training': Icons.model_training,
    'menu_book': Icons.menu_book,
    'theater_comedy': Icons.theater_comedy,
    'history_edu': Icons.history_edu,
    'assignment': Icons.assignment,
    'auto_stories': Icons.auto_stories,
    'verified_user': Icons.verified_user,
    'military_tech': Icons.military_tech,
    'assignment_ind': Icons.assignment_ind,
    'directions_car': Icons.directions_car,
    'payments': Icons.payments,
    'article': Icons.article,
    'electric_bolt': Icons.electric_bolt,
    'receipt_long': Icons.receipt_long,
    'local_pharmacy': Icons.local_pharmacy,
    'medication': Icons.medication,
    'accessible': Icons.accessible,
    'groups': Icons.groups,
    'hotel': Icons.hotel,
    'explore': Icons.explore,
    'fitness_center': Icons.fitness_center,
    'sports_soccer': Icons.sports_soccer,
    'water_drop': Icons.water_drop,
    'grass': Icons.grass,
    'factory': Icons.factory,
    'copyright': Icons.copyright,
    'solar_power': Icons.solar_power,
    'oil_barrel': Icons.oil_barrel,
    'emergency': Icons.emergency,
    'volunteer_activism': Icons.volunteer_activism,
    'assignment_turned_in': Icons.assignment_turned_in,
  };
  return iconMap[iconName] ?? Icons.account_balance;
}

class MinistriesPage extends StatefulWidget {
  final String lang;
  final bool isDark;

  const MinistriesPage({
    super.key,
    required this.lang,
    required this.isDark,
  });

  @override
  State<MinistriesPage> createState() => _MinistriesPageState();
}

class _MinistriesPageState extends State<MinistriesPage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _allMinistries = [];
  List<Map<String, dynamic>> _filteredMinistries = [];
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
    _loadMinistries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadMinistries() async {
    try {
      final String jsonString =
          await rootBundle.loadString('lib/json/data.json');
      final data = json.decode(jsonString);
      final List<dynamic> ministries = data['ministries'];
      setState(() {
        _allMinistries = ministries.cast<Map<String, dynamic>>();
        _filteredMinistries = List.from(_allMinistries);
        _isLoading = false;
      });
      _fadeController.forward();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterMinistries(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredMinistries = List.from(_allMinistries);
      });
      return;
    }

    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredMinistries = _allMinistries.where((ministry) {
        final nameAr = (ministry['name_ar'] as String).toLowerCase();
        final nameEn = (ministry['name_en'] as String).toLowerCase();
        return nameAr.contains(lowerQuery) || nameEn.contains(lowerQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final lang = widget.lang;

    return Directionality(
      textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        children: [
          // Search Bar
          _buildSearchBar(isDark, lang),
          // Content
          Expanded(
            child: _isLoading
                ? _buildLoadingState(isDark)
                : _filteredMinistries.isEmpty
                    ? _buildEmptyState(isDark, lang)
                    : _buildMinistriesGrid(isDark, lang),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, String lang) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.emeraldShadowLight.withValues(alpha: 0.8)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? AppColors.darkCardBorder
              : AppColors.lightCardBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterMinistries,
        style: TextStyle(
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          fontSize: 14,
        ),
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        decoration: InputDecoration(
          hintText: AppStrings.get('searchMinistries', lang),
          hintStyle: TextStyle(
            color: isDark
                ? AppColors.darkTextSecondary.withValues(alpha: 0.7)
                : AppColors.lightTextSecondary.withValues(alpha: 0.7),
            fontSize: 14,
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
                    _filterMinistries('');
                  },
                  child: Icon(
                    Icons.close_rounded,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    size: 20,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                isDark ? AppColors.goldenWheat : AppColors.forest,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '...',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, String lang) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.emeraldShadowLight
                  : AppColors.forest.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.search_off_rounded,
              size: 40,
              color: isDark ? AppColors.goldenWheat : AppColors.forest,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.get('noResults', lang),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.get('tryDifferentSearch', lang),
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinistriesGrid(bool isDark, String lang) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        physics: const BouncingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: _filteredMinistries.length,
        itemBuilder: (context, index) {
          final ministry = _filteredMinistries[index];
          final services = ministry['services'] as List<dynamic>;
          // Pick a representative icon from the first service
          final firstServiceIcon =
              services.isNotEmpty ? (services[0]['icon'] as String?) : null;
          final icon =
              firstServiceIcon != null ? _mapIcon(firstServiceIcon) : Icons.account_balance;

          return MinistryCard(
            nameAr: ministry['name_ar'] as String,
            nameEn: ministry['name_en'] as String,
            serviceCount: services.length,
            icon: icon,
            lang: lang,
            isDark: isDark,
            services: services.cast<Map<String, dynamic>>(),
          );
        },
      ),
    );
  }
}
