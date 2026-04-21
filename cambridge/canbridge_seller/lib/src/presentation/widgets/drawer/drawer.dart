import 'package:canbridge_seller_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/login/login.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../controllers/user_controller.dart';
import '../../provider/screen_provider.dart';
import '../../screens/chat_contacts/chat_contacts.dart';
import '../../screens/order_details/order_details.dart';
import '../../screens/order_history/order_history.dart';
import '../../screens/profile/profile.dart';
import '../../screens/statistics/statistics.dart';
import '../../screens/urgent_order/urgent_order.dart';
import '../../screens/work_calender/work_calender.dart';
import 'drawer_item.dart';

class DrawerWidget extends StatefulWidget {
  DrawerWidget({super.key, required this.tab, required this.updateTab});

  String tab;
  Function(String) updateTab;

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  final UserController _userController = GetIt.I<UserController>();

  String firstName = "";
  String lastName = "";
  String email = "";

  // Function to fetch user data from SharedPreferences
  Future<void> fetchUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      firstName = prefs.getString("first_name") ?? "Unknown";
      lastName = prefs.getString("last_name") ?? "Unknown";
      email = prefs.getString("email") ?? "Unknown";
    });
  }

  @override
  void initState() {
    super.initState();
    fetchUserData(); // Fetch user data when the widget is initialized
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.6,
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.all(20), // Adjust padding as needed
        decoration: BoxDecoration(
            color: ColorConstants().primaryColor, // Example primary color
            borderRadius: const BorderRadius.only(
                topRight: Radius.circular(15),
                bottomRight: Radius.circular(15))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox.fromSize(
                  size: const Size.fromRadius(25),
                  child: Image.network(
                    'https://ui-avatars.com/api/?name=${Uri.encodeComponent('$firstName $lastName')}&background=random&color=fff&size=100',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$firstName $lastName", // Display the first and last name
                    style: TextStyle(
                        color: Colors.white, // Adjust text color as needed
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                  Text(
                    email, // Display the email
                    style: TextStyle(
                        color: Colors.white, // Adjust text color as needed
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  )
                ],
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          DrawerItemWidget(
            iconData: Icons.home,
            text: "Home",
            isSelected: widget.tab == "Home",
            haveCount: false,
            count: "2",
            onPressedFunction: () {
              widget.updateTab("Home");
              widget.tab = "Home";
              setState(() {});
              Navigator.pop(context);
              navigatorKey.currentState
                  ?.pushReplacementNamed(HomeScreen.routeName);
            },
          ),
          DrawerItemWidget(
            iconData: Icons.history,
            text: "Order History",
            isSelected: widget.tab == "Order History",
            haveCount: false,
            count: "2",
            onPressedFunction: () {
              widget.updateTab("Order History");
              widget.tab = "Order History";
              setState(() {});
              Navigator.pop(context);
              navigatorKey.currentState?.pushReplacementNamed(OrderHistoryScreen
                  .routeName); // Changed to pushReplacementNamed
            },
          ),
          DrawerItemWidget(
            iconData: Icons.find_in_page_outlined,
            text: "Urgent Order",
            isSelected: widget.tab == "Urgent Order",
            haveCount: false,
            count: "2",
            onPressedFunction: () {
              widget.updateTab("Urgent Order");
              widget.tab = "Urgent Order";
              setState(() {});
              Navigator.pop(context);
              navigatorKey.currentState?.pushReplacementNamed(UrgentOrderScreen
                  .routeName); // Changed to pushReplacementNamed
            },
          ),
          DrawerItemWidget(
            iconData: Icons.calendar_month,
            text: "Work Calender",
            isSelected: widget.tab == "Work Calender",
            haveCount: false,
            count: "2",
            onPressedFunction: () {
              widget.updateTab("Work Calender");
              widget.tab = "Work Calender";
              setState(() {});
              Navigator.pop(context);
              navigatorKey.currentState?.pushReplacementNamed(WorkCalenderScreen
                  .routeName); // Changed to pushReplacementNamed
            },
          ),
          DrawerItemWidget(
            iconData: Icons.chat,
            text: "Chat",
            isSelected: widget.tab == "Chat",
            haveCount: false,
            count: "2",
            onPressedFunction: () {
              widget.updateTab("Chat");
              widget.tab = "Chat";
              setState(() {});
              Navigator.pop(context);
              navigatorKey.currentState?.pushReplacementNamed(ChatContactsScreen
                  .routeName); // Changed to pushReplacementNamed
            },
          ),
          DrawerItemWidget(
            iconData: Icons.chat,
            text: "Statistics",
            isSelected: widget.tab == "Statistics",
            haveCount: false,
            count: "2",
            onPressedFunction: () {
              widget.updateTab("Statistics");
              widget.tab = "Statistics";
              setState(() {});
              Navigator.pop(context);
              navigatorKey.currentState?.pushReplacementNamed(StatisticsScreen
                  .routeName); // Changed to pushReplacementNamed
            },
          ),
          DrawerItemWidget(
            iconData: Icons.person,
            text: "Profile",
            isSelected: widget.tab == "Profile",
            haveCount: false,
            count: "2",
            onPressedFunction: () {
              widget.updateTab("Profile");
              widget.tab = "Profile";
              setState(() {});
              Navigator.pop(context);
              navigatorKey.currentState?.pushReplacementNamed(
                  ProfileScreen.routeName);
            },
          ),
          DrawerItemWidget(
            iconData: Icons.settings,
            text: "Settings",
            isSelected: widget.tab == "Settings",
            haveCount: false,
            count: "0",
            onPressedFunction: () {
              widget.updateTab("Settings");
              widget.tab = "Settings";
              setState(() {});
              Navigator.pop(context);
              navigatorKey.currentState?.pushReplacementNamed(
                  SettingsScreen.routeName);
            },
          ),
          const Spacer(),
          Consumer(builder: (context, ref, _) {
            return DrawerItemWidget(
              iconData: Icons.logout,
              text: "Logout",
              isSelected: true,
              count: "0",
              haveCount: false,
              onPressedFunction: () async {
                Navigator.pop(context);
                final screenNotifier =
                    ref.watch(screenNotifierProvider.notifier);
                screenNotifier.updateLoading(isLoading: true);

                await _userController.handleLogout();
                screenNotifier.updateLoading(isLoading: false);
                navigatorKey.currentState?.pushNamed(LoginScreen.routeName);
              },
            );
          })
        ]),
      ),
    );
  }
}
