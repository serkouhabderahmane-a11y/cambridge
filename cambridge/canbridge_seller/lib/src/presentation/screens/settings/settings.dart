import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../../core/translations.dart';
import '../../controllers/user_controller.dart';
import '../../provider/screen_provider.dart';
import '../login/login.dart';
import '../profile/profile.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  static const routeName = "/Settings-Screen";

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isDarkModeState = false;
  bool _isNotificationsEnabled = true;
  String _selectedLanguage = 'English';
  bool _isLoading = true;

  bool get _isDarkMode => Theme.of(context).brightness == Brightness.dark;

  final List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'fr', 'name': 'French'},
    {'code': 'ar', 'name': 'Arabic'},
  ];

  String _tr(String key) {
    final lang = ref.watch(languageNotifierProvider);
    return AppTranslations.get(key, lang);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSettings();
    });
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final currentTheme = ref.read(themeNotifierProvider);
    final currentLanguage = ref.read(languageNotifierProvider);
    setState(() {
      _isDarkModeState = currentTheme == ThemeMode.dark;
      _isNotificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      switch (currentLanguage) {
        case 'fr':
          _selectedLanguage = 'French';
          break;
        case 'ar':
          _selectedLanguage = 'Arabic';
          break;
        default:
          _selectedLanguage = 'English';
      }
      _isLoading = false;
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    final themeNotifier = ref.read(themeNotifierProvider.notifier);
    await themeNotifier.setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> _toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    setState(() {
      _isNotificationsEnabled = value;
    });
  }

  Future<void> _changeLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', languageCode);
    await ref.read(languageNotifierProvider.notifier).setLanguage(languageCode);
    String langName;
    switch (languageCode) {
      case 'fr':
        langName = 'French';
        break;
      case 'ar':
        langName = 'Arabic';
        break;
      default:
        langName = 'English';
    }
    setState(() {
      _selectedLanguage = langName;
    });
  }

  Future<void> _makeSupportCall() async {
    final Uri phoneUri = Uri.parse('tel:+639983225273');
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  void _showLanguageDialog() {
    String currentCode = 'en';
    if (_selectedLanguage == 'French') currentCode = 'fr';
    if (_selectedLanguage == 'Arabic') currentCode = 'ar';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_tr('select_language')),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _languages.length,
            itemBuilder: (context, index) {
              final language = _languages[index];
              return RadioListTile<String>(
                title: Text(language['name']!),
                value: language['code']!,
                groupValue: currentCode,
                onChanged: (value) {
                  if (value != null) {
                    _changeLanguage(value);
                    Navigator.pop(context);
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_tr('cancel')),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_tr('logout')),
        content: Text(_tr('are_you_sure')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_tr('cancel')),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final screenNotifier = ref.watch(screenNotifierProvider.notifier);
              screenNotifier.updateLoading(isLoading: true);
              final userController = GetIt.I<UserController>();
              await userController.handleLogout();
              screenNotifier.updateLoading(isLoading: false);
              if (mounted) {
                navigatorKey.currentState?.pushNamed(LoginScreen.routeName);
              }
            },
            child: Text(_tr('logout'), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageNotifierProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0.5,
        title: Text(
          _tr('settings'),
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: theme.appBarTheme.foregroundColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildSectionHeader(_tr('account'), isDark),
                const SizedBox(height: 10),
                _buildSettingsCard(isDark, [
                  _buildSettingsTile(
                    icon: Icons.person_outline,
                    title: _tr('profile'),
                    subtitle: _tr('edit_profile'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    },
                    isDark: isDark,
                  ),
                ]),
                const SizedBox(height: 25),
                _buildSectionHeader("Appearance", isDark),
                const SizedBox(height: 10),
                _buildSettingsCard(isDark, [
                  _buildSettingsTile(
                    icon: Icons.dark_mode_outlined,
                    title: _tr('dark_mode'),
                    subtitle: isDark ? _tr('active') : _tr('inactive'),
                    trailing: Switch(
                      value: isDark,
                      onChanged: _toggleDarkMode,
                      activeColor: ColorConstants().primaryColor,
                    ),
                    isDark: isDark,
                  ),
                ]),
                const SizedBox(height: 25),
                _buildSectionHeader("Preferences", isDark),
                const SizedBox(height: 10),
                _buildSettingsCard(isDark, [
                  _buildSettingsTile(
                    icon: Icons.notifications_outlined,
                    title: _tr('notifications'),
                    subtitle: _isNotificationsEnabled ? _tr('active') : _tr('inactive'),
                    trailing: Switch(
                      value: _isNotificationsEnabled,
                      onChanged: _toggleNotifications,
                      activeColor: ColorConstants().primaryColor,
                    ),
                    isDark: isDark,
                  ),
                  _buildDivider(isDark: isDark),
                  _buildSettingsTile(
                    icon: Icons.language_outlined,
                    title: _tr('language'),
                    subtitle: _selectedLanguage,
                    onTap: _showLanguageDialog,
                    isDark: isDark,
                  ),
                ]),
                const SizedBox(height: 25),
                _buildSectionHeader(_tr('support'), isDark),
                const SizedBox(height: 10),
                _buildSettingsCard(isDark, [
                  _buildSettingsTile(
                    icon: Icons.phone_in_talk_outlined,
                    title: _tr('support'),
                    subtitle: "+63 998 322 5273",
                    onTap: _makeSupportCall,
                    isDark: isDark,
                  ),
                ]),
                const SizedBox(height: 25),
                _buildSectionHeader("", isDark),
                const SizedBox(height: 10),
                _buildSettingsCard(isDark, [
                  _buildSettingsTile(
                    icon: Icons.logout,
                    title: _tr('logout'),
                    subtitle: _tr('logout'),
                    titleColor: Colors.red,
                    onTap: _showLogoutDialog,
                    isDark: isDark,
                  ),
                ]),
                const SizedBox(height: 40),
                Center(
                  child: Text(
                    "Version 1.0.0",
                    style: TextStyle(
                      color: isDark ? Colors.grey[500] : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    if (title.isEmpty) return const SizedBox.shrink();
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.grey[400] : Colors.grey[500],
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildSettingsCard(bool isDark, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
    Color? titleColor,
    required bool isDark,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorConstants().primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 22,
          color: titleColor ?? ColorConstants().primaryColor,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: titleColor ?? (isDark ? Colors.white : Colors.black87),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
      trailing: trailing ?? Icon(
        Icons.chevron_right,
        color: isDark ? Colors.grey[500] : Colors.grey,
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider({required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: Divider(
        height: 1,
        thickness: 0.8,
        color: isDark ? Colors.grey[700] : Colors.grey[300],
      ),
    );
  }
}
