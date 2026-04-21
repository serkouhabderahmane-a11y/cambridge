import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:canbridge_clean/src/presentation/screens/login/login.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<bool> handleUnauthorizedResponse({
  required int statusCode,
  required BuildContext context,
}) async {
  print("🔐 handleUnauthorizedResponse called → statusCode: $statusCode");

  if (statusCode != 401) {
    print("ℹ️ Status is not 401 — no logout needed");
    return false;
  }

  print("❌ 401 Unauthorized — logging out user");

  final prefs = await SharedPreferences.getInstance();

  final welcomeData = prefs.getString(StorageKeys.welcomeScreenKey);
  final welcomeAddress = prefs.getString("pickup_address");
  final welcomeLat = prefs.getDouble("pickup_lat");
  final welcomeLng = prefs.getDouble("pickup_lng");
  final welcomeCity = prefs.getString("city_destination");
  final welcomeCityLat = prefs.getDouble("city_lat");
  final welcomeCityLng = prefs.getDouble("city_lng");
  final welcomeCountry = prefs.getString("country_name");
  final welcomeLanguages = prefs.getStringList("language_names");
  final welcomePersons = prefs.getInt("persons_count2");

  await prefs.clear();

  print("🧹 SharedPreferences cleared (welcome data preserved)");

  if (welcomeData != null) {
    await prefs.setString(StorageKeys.welcomeScreenKey, welcomeData);
    print("✅ WelcomeFullScreen consolidated data restored");
  }
  if (welcomeAddress != null) {
    await prefs.setString("pickup_address", welcomeAddress);
  }
  if (welcomeLat != null) {
    await prefs.setDouble("pickup_lat", welcomeLat);
  }
  if (welcomeLng != null) {
    await prefs.setDouble("pickup_lng", welcomeLng);
  }
  if (welcomeCity != null) {
    await prefs.setString("city_destination", welcomeCity);
  }
  if (welcomeCityLat != null) {
    await prefs.setDouble("city_lat", welcomeCityLat);
  }
  if (welcomeCityLng != null) {
    await prefs.setDouble("city_lng", welcomeCityLng);
  }
  if (welcomeCountry != null) {
    await prefs.setString("country_name", welcomeCountry);
  }
  if (welcomeLanguages != null) {
    await prefs.setStringList("language_names", welcomeLanguages);
  }
  if (welcomePersons != null) {
    await prefs.setInt("persons_count2", welcomePersons);
  }

  print("✅ Welcome screen individual data restored");

  if (!context.mounted) {
    print("⚠️ Context not mounted — abort navigation");
    return true;
  }

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );

  return true;
}
