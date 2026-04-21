import 'package:canbridge_seller_clean/main.dart';
import 'package:canbridge_seller_clean/src/presentation/provider/screen_provider.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/svg_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/color_constants.dart';
import '../../../widgets/text_field.dart';

class SignUpWidget extends StatelessWidget {
  SignUpWidget({
    super.key,
    required this.confirmPasswordController,
    required this.emailController,
    required this.phoneController,
    required this.lastnameController,
    required this.formKey,
    required this.nameController,
    required this.passwordController,
  }) {
    passwordController.addListener(() {
      getIt<PasswordStrengthService>().updatePassword(passwordController.text);
    });
  }
  final formKey;
  final TextEditingController nameController;
  final TextEditingController lastnameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;

  @override
  Widget build(BuildContext context) {
    // Adding a listener to the password controller to update the UI when the password changes

    return Form(
      key: formKey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextFieldWidget(
            hintText: "First name",
            controller: nameController,
            isPassword: false,
            validationFunction: (value) {
              if (value == null || value.isEmpty) {
                return 'Name is required';
              }
              return null;
            },
            textInputType: TextInputType.emailAddress,
            textFieldWidth: MediaQuery.of(context).size.width,
            onValueChange: (value) {},
            maxLines: 1,
            borderCircular: 10,
            icon: Icon(
              Icons.email_outlined,
              color: ColorConstants().primaryColor,
            ),
            showIcon: false,
            isEnabled: true,
            filledColor: ColorConstants().thirdColor,
          ),
          const SizedBox(
            height: 20,
          ),
          TextFieldWidget(
            hintText: "Last name",
            controller: lastnameController,
            isPassword: false,
            validationFunction: (value) {
              if (value == null || value.isEmpty) {
                return 'Name is required';
              }
              return null;
            },
            textInputType: TextInputType.emailAddress,
            textFieldWidth: MediaQuery.of(context).size.width,
            onValueChange: (value) {},
            maxLines: 1,
            borderCircular: 10,
            icon: Icon(
              Icons.email_outlined,
              color: ColorConstants().primaryColor,
            ),
            showIcon: false,
            isEnabled: true,
            filledColor: ColorConstants().thirdColor,
          ),
          const SizedBox(
            height: 20,
          ),
          TextFieldWidget(
            hintText: "Email",
            controller: emailController,
            isPassword: false,
            validationFunction: (value) {
              if (value == null || value.isEmpty) {
                return 'Email is required';
              } else if (value.length < 8) {
                return 'Email must have 8 characters';
              } else if (!value.contains("@") || !value.contains(".com")) {
                return 'Please enter correct email';
              }
              return null;
            },
            textInputType: TextInputType.emailAddress,
            textFieldWidth: MediaQuery.of(context).size.width,
            onValueChange: (value) {},
            maxLines: 1,
            borderCircular: 10,
            icon: Icon(
              Icons.email_outlined,
              color: ColorConstants().primaryColor,
            ),
            showIcon: false,
            isEnabled: true,
            filledColor: ColorConstants().thirdColor,
          ),
          const SizedBox(
            height: 20,
          ),
          PhoneFieldWidget(
            controller: phoneController,
            hintText: "Phone Number",
            initialCountryCode: "US",
            validationFunction: (value) {
              if (value == null || value.isEmpty) return 'Phone is required';
              return null;
            },
            onValueChange: (value) {
              print("Full phone: $value");
            },
            borderCircular: 10,
            isEnabled: true,
            filledColor: ColorConstants().thirdColor,
          ),
          const SizedBox(
            height: 20,
          ),
          TextFieldWidget(
            hintText: "Password",
            controller: passwordController,
            isPassword: true,
            validationFunction: (value) {
              if (value == null || value.isEmpty) {
                return 'Password is required';
              } else if (value.length < 8) {
                return 'Password must have 8 characters';
              }
              return null;
            },
            textInputType: TextInputType.text,
            textFieldWidth: MediaQuery.of(context).size.width,
            onValueChange: (value) {},
            maxLines: 1,
            borderCircular: 10,
            icon: const Icon(Icons.password),
            showIcon: false,
            isEnabled: true,
            filledColor: ColorConstants().thirdColor,
          ),
          SizedBox(
            height: 5,
          ),
          AnimatedBuilder(
            animation: getIt<PasswordStrengthService>(),
            builder: (context, child) {
              final passwordService = getIt<PasswordStrengthService>();
              return Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 20,
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.15,
                    height: 5,
                    color: _getLineColor(passwordService.password, 1),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.15,
                    height: 5,
                    color: _getLineColor(passwordService.password, 2),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.15,
                    height: 5,
                    color: _getLineColor(passwordService.password, 3),
                  ),
                ],
              );
            },
          ),
          const SizedBox(
            height: 20,
          ),
          TextFieldWidget(
            hintText: "Confirm Password",
            controller: confirmPasswordController,
            isPassword: true,
            validationFunction: (value) {
              if (value == null || value.isEmpty) {
                return 'Confirm Password is required';
              } else if (value.length < 8) {
                return 'Confirm Password must have 8 characters';
              }
              return null;
            },
            textInputType: TextInputType.text,
            textFieldWidth: MediaQuery.of(context).size.width,
            onValueChange: (value) {},
            maxLines: 1,
            borderCircular: 10,
            icon: const Icon(Icons.password),
            showIcon: false,
            isEnabled: true,
            filledColor: ColorConstants().thirdColor,
          ),
          const SizedBox(
            height: 20,
          ),
        ],
      ),
    );
  }

  Color _getLineColor(String password, int lineNumber) {
    int strength = _calculatePasswordStrength(password);

    if (strength == 0) {
      return _getWeakPasswordColor(lineNumber);
    } else if (strength == 1) {
      return _getMediumPasswordColor(lineNumber);
    } else {
      return _getStrongPasswordColor(lineNumber);
    }
  }

  int _calculatePasswordStrength(String password) {
    if (password.length >= 8 &&
        RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z\d])[A-Za-z\d\S]{8,}$')
            .hasMatch(password)) {
      return 2;
    } else if (password.length >= 6) {
      return 1;
    }
    return 0;
  }

  Color _getWeakPasswordColor(int lineNumber) {
    if (lineNumber == 1) return Colors.yellow;
    return Colors.grey;
  }

  Color _getMediumPasswordColor(int lineNumber) {
    if (lineNumber == 1 || lineNumber == 2) return Colors.orange;
    return Colors.grey;
  }

  Color _getStrongPasswordColor(int lineNumber) {
    return Colors.green;
  }
}

class PasswordStrengthService extends ChangeNotifier {
  String _password = '';

  String get password => _password;

  void updatePassword(String newPassword) {
    _password = newPassword;
    notifyListeners();
  }

  int calculateStrength() {
    if (_password.length >= 8 &&
        RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$').hasMatch(_password)) {
      return 2;
    } else if (_password.length >= 6) {
      return 1;
    }
    return 0;
  }
}
