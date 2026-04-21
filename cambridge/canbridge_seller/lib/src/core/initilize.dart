import 'package:canbridge_seller_clean/main.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  final String baseUrl =
      "https://canbridge.devarch-digital.com/api/provider"; // Replace with your API base URL

  Future<void> updateUserData() async {
    String? fcmToken = await FirebaseMessaging.instance.getToken();

    try {
      await sendFcmToken(fcmToken!);
    } catch (e) {
      print("Error updating user data: $e");
    }
    try {
      // Check current permission status.
      LocationPermission permission = await Geolocator.checkPermission();

      // If permission is denied, request permission.
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          print("Location permission denied.");
          // Optionally, show a message to the user asking them to grant permission.
          return;
        }
      }

      // If permission is granted, get the current geolocation.
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      await sendGeolocation(position.latitude, position.longitude);
    } catch (e) {
      print("Error updating user data: $e");
    }
  }

  Future<void> sendFcmToken(String token) async {
    final prefs = await SharedPreferences.getInstance();

    // Retrieve the stored token from SharedPreferences
    String? storedToken = prefs.getString("token");

    if (storedToken == null || storedToken.isEmpty) {
      print("No token found in SharedPreferences.");
      return;
    }

    print("Token used: $storedToken");
    print("URL: $baseUrl/user/update/device-token");

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/update/device-token'),
        headers: {
          "Content-Type": "application/json",
          "Authorization":
              "Bearer $storedToken", // Ensure a space after 'Bearer'
          'Accept': 'application/json',
        },
        body: jsonEncode({"device_token": token, "_method": "PUT"}),
      );

      // Print the response
      print("FCM Token Response: ${response.body}");

      if (response.statusCode == 200) {
        print("FCM token updated successfully.");
      } else {
        print("Error: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("Error sending FCM token: $e");
    }
  }

  Future<void> sendGeolocation(double latitude, double longitude) async {
    final prefs = await SharedPreferences.getInstance();

    // Retrieve the stored token from SharedPreferences
    String? token = await prefs.getString("token");

    // Check if the token is null or empty
    if (token == null || token.isEmpty) {
      print("No token found in SharedPreferences.");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/update/coordinates'),
        headers: {
          "Content-Type": "application/json",
          "Authorization":
              "Bearer $token", // Ensure a space between 'Bearer' and token
          'Accept': 'application/json',
        },
        body: jsonEncode(
          {"latitude": latitude, "longitude": longitude, "_method": "PUT"},
        ),
      );

      print("Geolocation Response: ${response.body}");

      if (response.statusCode == 200) {
        print("Geolocation updated successfully.");
      } else {
        print("Error: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("Error sending geolocation: $e");
    }
  }

  // Function that calls both sendFcmToken and sendGeolocation
  Future<void> updateFCMAndLocation() async {
    await updateUserData();
  }
}
