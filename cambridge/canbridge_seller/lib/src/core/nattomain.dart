import 'dart:convert';
import 'package:canbridge_seller_clean/main.dart';
import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/data/models/order_history_model.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/order_details/order_details.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/routes/bottomnavbar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MainNavigationHelper {
  MainNavigationHelper._(); // no instance

  /// Call this whenever you want to go to the main screen.
  /// Always navigates to the bottom nav bar (with 5 screens).
  static Future<void> navigateToMain(BuildContext context) async {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const BottomNavWrapper(
          initialIndex: 0,
        ),
      ),
    );
  }
}
