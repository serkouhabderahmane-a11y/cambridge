import 'dart:io';

import 'package:flutter/material.dart';

abstract class UserServices {
  Future<bool> login({
    required String email,
    required String password,
    required BuildContext context,
  });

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
  });

  Future logout();

  Future<Map<String, dynamic>?> profile();

  Future updateProfileImage({required String imagePath});

  Future updateProfile({required dynamic body});

  Future googleSignIn();
}
