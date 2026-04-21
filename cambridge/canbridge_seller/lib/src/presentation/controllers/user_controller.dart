import 'dart:io';

import 'package:canbridge_seller_clean/src/data/models/user_model.dart';
import 'package:flutter/material.dart';

import '../../domain/services/user_services.dart';

class UserController {
  final UserServices userServices;
  UserModel? _user;
  UserModel? get user => _user;
  UserController({required this.userServices});

  Future<bool> handleLogin({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    return await userServices.login(
        email: email, password: password, context: context);
  }

  Future handleRegister({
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
    await userServices.register(
        firstname: firstname,
        lastname: lastname,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        phoneNumber: phoneNumber,
        address: address,
        certificateFileExpiryDate: certificateFileExpiryDate,
        certificateFilePath: certificateFilePath,
        cvFileExpiryDate: cvFileExpiryDate,
        cvFilePath: cvFilePath,
        idFileExpiryDate: idFileExpiryDate,
        idFilePath: idFilePath,
        languages: languages,
        latitude: latitude,
        longitude: longitude,
        context: context);
  }

  Future handleLogout() async {
    await userServices.logout();
  }

  Future<Map<String, dynamic>?> handleProfile() async {
    Map<String, dynamic>? userData = await userServices.profile();
    if (userData != null) {
      return userData['data'];
    }
    return null;
  }

  Future handleUpdateProfile({required dynamic body}) async {
    await userServices.updateProfile(body: body);
  }

  Future handleUpdateProfileImage({required String imagePath}) async {
    await userServices.updateProfileImage(imagePath: imagePath);
  }

  Future handleGoogleSignIn() async {
    await userServices.googleSignIn();
  }

  Future<void> setUserProfile() async {
    Map<String, dynamic>? data = await handleProfile();
    UserModel um = UserModel.fromJson(data!);
    _user = um;
  }
}
