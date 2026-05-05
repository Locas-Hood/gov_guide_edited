import 'package:flutter/material.dart';
import 'constants/app_colors.dart';
import 'constants/app_strings.dart';
import 'theme/app_theme.dart';
import 'pages/home_page.dart';
import 'pages/ministries_page.dart';
import 'pages/services_page.dart';
import 'pages/assistant_page.dart';
import 'pages/about_page.dart';

void main() {
  runApp(const GovGuideApp());
}

class GovGuideApp extends StatefulWidget {
  const GovGuideApp({super.key});

  @override
  State<GovGuideApp> createState() => _GovGuideAppState();
}

class _GovGuideAppState extends State<GovGuideApp> {
  bool _isDarkMode = false;
  String _lang = 'en';

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _toggleLanguage() {
    setState(() {
      _lang = _lang == 'en' ? 'ar' : 'en';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GovGuide',
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? AppTheme.darkTheme() : AppTheme.lightTheme(),
      home: MainScreen(
        isDarkMode: _isDarkMode,
        lang: _lang,
        onToggleTheme: _toggleTheme,
        onToggleLanguage: _toggleLanguage,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final bool isDarkMode;
  final String lang;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;

  const MainScreen({
    super.key,
    required this.isDarkMode,
    required this.lang,
    required this.onToggleTheme,
    required this.onToggleLanguage,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  DateTime? _lastBackPress;
  OverlayEntry? _exitOverlay;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _exitOverlay?.remove();
    _animController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  void _showExitConfirmation(BuildContext context, bool isDark, String lang) {
    _exitOverlay?.remove();

    final overlay = OverlayEntry(
      builder: (context) {
        return Positioned(
          bottom: 80,
          left: 24,
          right: 24,
          child: Material(
            color: Colors.transparent,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.goldenWheat : AppColors.forest,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  AppStrings.get('confirmExitMessage', lang),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    _exitOverlay = overlay;
    Overlay.of(context)?.insert(overlay);
    Future.delayed(const Duration(seconds: 2), () {
      _exitOverlay?.remove();
      _exitOverlay = null;
    });
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return HomePage(lang: widget.lang, isDark: widget.isDarkMode);
      case 1:
        return MinistriesPage(lang: widget.lang, isDark: widget.isDarkMode);
      case 2:
        return ServicesPage(lang: widget.lang, isDark: widget.isDarkMode);
      case 3:
        return AssistantPage(lang: widget.lang, isDark: widget.isDarkMode);
      case 4:
        return AboutPage(
          lang: widget.lang,
          isDark: widget.isDarkMode,
          onFeatureTap: _onTabTapped,
        );
      default:
        return HomePage(lang: widget.lang, isDark: widget.isDarkMode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;
    final lang = widget.lang;
    final media = MediaQuery.of(context);

    return Directionality(
      textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: WillPopScope(
        onWillPop: () async {
          if (_currentIndex != 0) {
            setState(() {
              _currentIndex = 0;
            });
            return false;
          }

          final now = DateTime.now();
          if (_lastBackPress == null ||
              now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
            _lastBackPress = now;
            _showExitConfirmation(context, isDark, lang);
            return false;
          }

          return true;
        },
        child: Scaffold(
          backgroundColor: isDark
              ? AppColors.emeraldShadowDark
              : AppColors.ivoryMistLight,
          appBar: AppBar(
            backgroundColor: isDark
                ? AppColors.emeraldShadow
                : AppColors.forest,
            elevation: 0,
            toolbarHeight: 60,
            title: Row(
              children: [
                // Logo icon
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.shield_outlined,
                    color: isDark ? AppColors.goldenWheat : Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  AppStrings.get('appName', lang),
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextPrimary : Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            actions: [
              // Theme toggle
              GestureDetector(
                onTap: widget.onToggleTheme,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isDark ? Icons.light_mode : Icons.dark_mode,
                    color: isDark ? AppColors.goldenWheat : Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Language toggle
              GestureDetector(
                onTap: widget.onToggleLanguage,
                child: Container(
                  width: 40,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.goldenWheat
                        : Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      lang == 'en' ? 'EN' : 'AR',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.emeraldShadowDark
                            : Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _buildBody(),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.emeraldShadow : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      0,
                      Icons.home_rounded,
                      AppStrings.get('home', lang),
                      isDark,
                    ),
                    _buildNavItem(
                      1,
                      Icons.account_balance_rounded,
                      AppStrings.get('ministries', lang),
                      isDark,
                    ),
                    _buildNavItem(
                      2,
                      Icons.description_rounded,
                      AppStrings.get('services', lang),
                      isDark,
                    ),
                    _buildNavItem(
                      3,
                      Icons.smart_toy_rounded,
                      AppStrings.get('smartAssistant', lang),
                      isDark,
                    ),
                    _buildNavItem(
                      4,
                      Icons.info_rounded,
                      AppStrings.get('about', lang),
                      isDark,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, bool isDark) {
    final isSelected = _currentIndex == index;
    final selectedColor = isDark ? AppColors.goldenWheat : AppColors.forest;
    final unselectedColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return GestureDetector(
      onTap: () => _onTabTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                color: isSelected ? selectedColor : unselectedColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? selectedColor : unselectedColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
