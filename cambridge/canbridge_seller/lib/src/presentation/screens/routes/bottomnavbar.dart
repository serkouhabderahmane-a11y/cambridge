import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:canbridge_seller_clean/src/core/translations.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/calender/Clendernew.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/chat_contacts/chat_contacts.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/order_history/order_history.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/signup_flow/parameters.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/urgent_order/urgent_order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:canbridge_seller_clean/src/presentation/provider/screen_provider.dart';

class BottomNavWrapper extends ConsumerStatefulWidget {
  static const routeName = "/Navbar";

  final int? initialIndex;

  const BottomNavWrapper({Key? key, this.initialIndex}) : super(key: key);

  @override
  ConsumerState<BottomNavWrapper> createState() => _BottomNavWrapperState();
}

class _BottomNavWrapperState extends ConsumerState<BottomNavWrapper> {
  late int _currentIndex;

  final List<Widget> _pages = [
    HomeScreen(),
    OrdersPage(),
    CalendarPage(),
    ChatContactsScreen(),
    SettingsPage(),
  ];

  final List<String> _images = [
    'assets/images/home10.png',
    'assets/images/orders.png',
    'assets/images/akar-icons_calendar.png',
    'assets/images/chat.png',
    'assets/images/settings.png',
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageNotifierProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final labels = [
      AppTranslations.get('home', lang),
      AppTranslations.get('orders', lang),
      AppTranslations.get('statistics', lang),
      AppTranslations.get('chat', lang),
      AppTranslations.get('settings', lang),
    ];
    
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: theme.bottomNavigationBarTheme.backgroundColor ?? (isDark ? const Color(0xFF1E1E1E) : Colors.white),
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: ColorConstants().primaryColor,
        unselectedItemColor: isDark ? Colors.white70 : Colors.black,
        items: List.generate(labels.length, (index) {
          return BottomNavigationBarItem(
            icon: Image.asset(
              _images[index],
              color: _currentIndex == index
                  ? ColorConstants().primaryColor
                  : (isDark ? Colors.white70 : Colors.black),
              width: 20,
              height: 20,
            ),
            label: labels[index],
          );
        }),
      ),
    );
  }
}
