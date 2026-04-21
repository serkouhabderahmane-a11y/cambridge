import 'package:canbridge_seller_clean/src/core/initilize.dart';
import 'package:canbridge_seller_clean/src/core/nattomain.dart';
import 'package:canbridge_seller_clean/src/presentation/controllers/user_controller.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/login/login.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/routes/bottomnavbar.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../controllers/common_controller.dart';

import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final CommonController _commonController = GetIt.I<CommonController>();
  final UserController _userController = GetIt.I<UserController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initialize();
    });
  }

  Future<void> _navigateAfterLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final pendingNotification = prefs.getString('pending_notification');
    
    if (pendingNotification != null && pendingNotification.isNotEmpty) {
      await prefs.remove('pending_notification');
      navigateFromNotification(pendingNotification);
    } else {
      await MainNavigationHelper.navigateToMain(context);
    }
  }

  Future<void> initialize() async {
    try {
      await _commonController.handleInitialSetting();

      final prefs = await SharedPreferences.getInstance();
      final storedEmail = prefs.getString("stored_email");
      final storedPassword = prefs.getString("stored_password");

      if (storedEmail != null && storedPassword != null) {
        bool success = await _userController.handleLogin(
          email: storedEmail,
          context: context,
          password: storedPassword,
        );

        if (success) {
          await _navigateAfterLogin();
        } else {
          navigatorKey.currentState
              ?.pushReplacementNamed(LoginScreen.routeName);
        }
      } else {
        navigatorKey.currentState?.pushReplacementNamed(LoginScreen.routeName);
      }
    } catch (e) {
      navigatorKey.currentState?.pushReplacementNamed(LoginScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    constants.updateResponsiveVariables(context);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorConstants().screenColor,
      body: Container(
        padding: EdgeInsets.all(constants.responsivePadding20),
        color: ColorConstants().screenColor,
        alignment: Alignment.center,
        child: Column(
          children: [
            const Spacer(),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.7,
              child: Image.asset("assets/images/logo.png"),
            ),
            const Spacer(),
            SizedBox(
              child: CircularProgressIndicator(
                color: ColorConstants().primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
