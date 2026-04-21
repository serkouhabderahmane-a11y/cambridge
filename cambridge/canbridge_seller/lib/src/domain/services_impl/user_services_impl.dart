import 'dart:developer';
import 'dart:io';

import 'package:canbridge_seller_clean/src/core/initilize.dart';
import 'package:canbridge_seller_clean/src/core/nattomain.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/routes/bottomnavbar.dart';
import 'package:flutter/material.dart';

import '../../../src/domain/services/common_services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../main.dart';
import '../../core/messages.dart';
import '../../data/repository/api_repository.dart';
import '../../presentation/screens/login/login.dart';
import '../../presentation/widgets/toast.dart';
import '../services/user_services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:dio/dio.dart';

class UserServicesImpl extends UserServices {
  String baseUrl = "https://canbridge.devarch-digital.com/api";

  final ApiRepository apiRepository;
  final CommonServices commonServices;
  final Messages _messages = Messages();
  GoogleSignInAccount? _user;

  UserServicesImpl({required this.apiRepository, required this.commonServices});

  Future<SharedPreferences> _getPrefs() async =>
      await SharedPreferences.getInstance();

  @override
  Future<bool> login({
    required String email,
    required String password,
    bool? pop,
    required BuildContext context,
  }) async {
    try {
      final response = await apiRepository.post(
        url: "/provider/auth/login",
        body: {"email": email, "password": password},
        haveToken: false,
      );
      print("---------------------------------");
      print(response);
      if (response != null) {
        constants.token = "${response['token']}";
        print(response['token']);
        final prefs = await _getPrefs();
       // await prefs.clear();
        await prefs.setString("token", constants.token);
        await prefs.setString("first_name", response['user']['first_name']);
        await prefs.setString("last_name", response['user']['last_name']);
        await prefs.setString("email", response['user']['email']);

        await prefs.setString("id", response['user']['id'].toString());
        await prefs.setString("user_id", response['user']['id'].toString());
        await prefs.setString("stored_email", email);
        await prefs.setString("stored_password", password);
        await commonServices.initialSetting();
        try {
          await UserService().updateUserData();
        } catch (e) {
          print('Error updating user data: $e');
          // Optionally, show an error notification or handle it accordingly
        }

        MainNavigationHelper.navigateToMain(context);
        if (pop == null) {
          //  toastWidget(message: _messages.successfulLogin, isError: false);
        }
        return true;
      } else {
        print("error");
      }
    } catch (error) {
      if (pop == null) {
        toastWidget(message: error.toString(), isError: true);
      }
      print(error);
      return false;
    }
    return false;
  }

  @override
  Future register({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phoneNumber,
    required File cvFilePath,
    required String cvFileExpiryDate,
    required File certificateFilePath,
    required String certificateFileExpiryDate,
    required File idFilePath,
    required String idFileExpiryDate,
    required String latitude,
    required String longitude,
    required String address,
    required List<String> languages,
    required BuildContext context,
  }) async {
    try {
      final dio = Dio();
      print(phoneNumber);
      // Construct FormData for multipart request
      final formData = FormData.fromMap({
        "first_name": firstname,
        "last_name": lastname,
        "email": email,
        "password": password,
        "password_confirmation": passwordConfirmation,
        "phone_number": phoneNumber,
        "documents[cv][exp_date]": cvFileExpiryDate,
        "documents[cv]": await MultipartFile.fromFile(cvFilePath.path),
        "documents[certificate][exp_date]": certificateFileExpiryDate,
        "documents[certificate]":
            await MultipartFile.fromFile(certificateFilePath.path),
        "documents[id][exp_date]": idFileExpiryDate,
        "documents[id]": await MultipartFile.fromFile(idFilePath.path),
        "location[latitude]": latitude,
        "location[longitude]": longitude,
        "location[address]": address,
        ...Map.fromEntries(
          List.generate(
            languages.length,
            (index) => MapEntry("language[$index]", languages[index]),
          ),
        ),
      });

      // Print form data for debugging
      print("Form Data:");
      formData.fields.forEach((field) {
        print("${field.key}: ${field.value}");
      });

      // Send POST request with the form data
      final response = await dio.post(
        "$baseUrl/provider/register",
        data: formData,
      );
      print("Response Data: ${response.data}");

      if (response.statusCode == 200) {
        print("Registration Successful");
        final data = response.data;

        // Check if the response contains valid data
        if (data is Map && data.containsKey('token')) {
          // Extract the token
          final token = "${data['token']}";

          // Store the token in constants
          constants.token = token;

          // Save the token in SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear();
          await prefs.setString("token", token);
          await prefs.setString("first_name", data['user']['first_name']);
          await prefs.setString("last_name", data['user']['last_name']);
          await prefs.setString("email", data['user']['email']);
          await prefs.setString("id", data['user']['id'].toString());

          print("Token stored successfully: $token");
        } else {
          print("Token not found in response.");
        }
        MainNavigationHelper.navigateToMain(context);
        toastWidget(message: _messages.successSignUpMessage, isError: false);
      } else {
        print("Failed with status code: ${response.data}");
      }
    } catch (error) {
      print("Error occurred: $error");

      if (error is DioException) {
        print("DioException occurred.");
        if (error.response != null) {
          // Detailed error response
          print("Error Response Status: ${error.response?.statusCode}");
          print("Error Response Data: ${error.response?.data}");
          print("Error Response Headers: ${error.response?.headers}");
          toastWidget(message: error.response?.data['message'], isError: false);
        } else {
          print("No response data available for this error.");
        }
      } else {
        print("Unexpected Error: $error");
      }
    }
  }

  @override
  Future logout() async {
    try {
      final response = await apiRepository.post(
        url: "/provider/logout",
        body: {},
        haveToken: true,
      );

      if (response != null) {
        final prefs = await _getPrefs();
        await prefs.remove("token");
        constants.token = "";
        navigatorKey.currentState?.pushReplacementNamed(LoginScreen.routeName);
        toastWidget(message: _messages.userSignedOutMessage, isError: false);
      }
    } catch (error) {
      toastWidget(message: error.toString(), isError: true);
    }
  }

  @override
  Future<Map<String, dynamic>?> profile() async {
    try {
      return await apiRepository.get(url: "/provider/user", haveToken: true);
    } catch (error) {
      toastWidget(message: error.toString(), isError: true);
      return null;
    }
  }

  @override
  Future updateProfileImage({required String imagePath}) async {
    try {
      final response =
          await apiRepository.saveProfileImage(fileName: imagePath);
      if (response != null) {
        toastWidget(message: _messages.profileUpdatedMessage, isError: false);
      }
    } catch (error) {
      toastWidget(message: error.toString(), isError: true);
    }
  }

  @override
  Future updateProfile({required dynamic body}) async {
    try {
      final response = await apiRepository.post(
        url: "/customer/provider/update-profile",
        body: body,
        haveToken: true,
      );

      if (response != null) {
        toastWidget(message: _messages.profileUpdatedMessage, isError: false);
      }
    } catch (error) {
      toastWidget(message: error.toString(), isError: true);
    }
  }

  @override
  Future googleSignIn() async {
   /* try {
      final googleUser = await _googleSignIn.signIn();

      if (googleUser != null) {
        // Prepare the POST request body
        final Map<String, String> body = {
          "display_name": googleUser.displayName ?? 'No Name',
          "email": googleUser.email,
          "google_id": googleUser.id,
        };

        // Send the POST request
        final response = await http.post(
          Uri.parse("$baseUrl/provider/google/login"),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: json.encode(body),
        );

        print(response.body);
        if (response.statusCode == 200) {
          final responseBody = json.decode(response.body);
          constants.token = "${responseBody['token']}";

          final prefs = await _getPrefs();
          await prefs.setString("token", constants.token);
          await prefs.setString(
              "first_name", responseBody['user']['first_name']);
          await prefs.setString("last_name", responseBody['user']['last_name']);
          await prefs.setString("email", responseBody['user']['email']);
          await prefs.setString("id", responseBody['user']['id'].toString());

          await commonServices.initialSetting();
          //  MainNavigationHelper.navigateToMain(context);
          toastWidget(message: _messages.successfulLogin, isError: false);
        } else {
          toastWidget(message: "Login failed", isError: true);
        }
      } else {
        toastWidget(
            message: _messages.googleSignupCancelledMessage, isError: true);
        // debugPrint('User cancelled the sign-in process');
      }
    } catch (error) {
      toastWidget(message: error.toString(), isError: true);
    }*/
  }
}
