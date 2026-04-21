import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/color_constants.dart';
import '../../../core/translations.dart';
import '../../provider/screen_provider.dart';

class ThemeScreen extends ConsumerStatefulWidget {
  const ThemeScreen({super.key});

  static const routeName = "/Theme-Screen";

  @override
  ConsumerState<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends ConsumerState<ThemeScreen> {
  bool _isLoading = true;
  ThemeMode _selectedTheme = ThemeMode.system;

  String _tr(String key) {
    final lang = ref.watch(languageNotifierProvider);
    return AppTranslations.get(key, lang);
  }

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final useSystem = prefs.getBool('use_system_theme') ?? true;
    final isDark = prefs.getBool('dark_mode') ?? false;

    setState(() {
      if (useSystem) {
        _selectedTheme = ThemeMode.system;
      } else if (isDark) {
        _selectedTheme = ThemeMode.dark;
      } else {
        _selectedTheme = ThemeMode.light;
      }
      _isLoading = false;
    });
  }

  Future<void> _setTheme(ThemeMode theme) async {
    setState(() {
      _selectedTheme = theme;
    });

   /* final themeNotifier = ref.read(themeNotifierProvider.notifier);
    await themeNotifier.setThemeMode(theme);*/
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text(_tr('dark_mode'), style: const TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 8),
                Text(
                  _tr('select_language'),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                _buildThemeOption(
                  icon: Icons.brightness_auto,
                  title: "System Default",
                  subtitle: "Follow device settings",
                  value: ThemeMode.system,
                ),
                const SizedBox(height: 12),
                _buildThemeOption(
                  icon: Icons.light_mode,
                  title: _tr('light_mode'),
                  subtitle: "Bright and clean interface",
                  value: ThemeMode.light,
                ),
                const SizedBox(height: 12),
                _buildThemeOption(
                  icon: Icons.dark_mode,
                  title: _tr('dark_mode'),
                  subtitle: "Easy on the eyes",
                  value: ThemeMode.dark,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ColorConstants().primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.palette,
                        color: ColorConstants().primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _tr('dark_mode'),
                          style: TextStyle(
                            color: ColorConstants().primaryColor,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildThemeOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required ThemeMode value,
  }) {
    final isSelected = _selectedTheme == value;
    return GestureDetector(
      onTap: () => _setTheme(value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? ColorConstants().primaryColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? ColorConstants().primaryColor.withValues(alpha: 0.1)
                    : Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? ColorConstants().primaryColor
                    : Colors.grey[600],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: ColorConstants().primaryColor,
              ),
          ],
        ),
      ),
    );
  }
}
