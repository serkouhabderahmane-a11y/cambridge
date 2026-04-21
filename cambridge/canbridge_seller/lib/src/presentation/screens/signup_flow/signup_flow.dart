import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:canbridge_seller_clean/src/core/initilize.dart';
import 'package:canbridge_seller_clean/src/core/nattomain.dart';
import 'package:canbridge_seller_clean/src/presentation/controllers/user_controller.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/routes/bottomnavbar.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/errors.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/svg_icon.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/src/presentation/screens/signup_flow/widgets/details.dart';
import '/src/presentation/screens/signup_flow/widgets/document_submission.dart';
import '/src/presentation/screens/signup_flow/widgets/signup.dart';
import '/src/presentation/widgets/cover.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../provider/screen_provider.dart';
import '../../widgets/overlay_loading.dart';
import '../../widgets/text_button.dart';
import '../../widgets/toast.dart';
import '../login/login.dart';
import 'verificationemail.dart';

class SignUpFlowScreen extends StatefulWidget {
  SignUpFlowScreen({super.key});

  static const routeName = "/SignUp-Screen";

  @override
  State<SignUpFlowScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpFlowScreen> {
  String baseUrl = "https://canbridge.devarch-digital.com/api";
  Future<SharedPreferences> _getPrefs() async =>
      await SharedPreferences.getInstance();
  final _formKey = GlobalKey<FormState>();
  final UserController _userController = GetIt.I<UserController>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastnameController = TextEditingController();

  final TextEditingController phoneController = TextEditingController();

  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  final TextEditingController emailOtpController1 = TextEditingController();
  String? enteredPinCode;
  int activeStep = 0;

  DateTime cvExpiryDate = DateTime.now();
  DateTime certificateExpiryDate = DateTime.now();
  DateTime idExpiryDate = DateTime.now();
  bool cvExpiryDatePicked = false;
  bool idExpiryDatePicked = false;
  bool certificateExpiryDatePicked = false;
  File? cvFile;
  File? certificateFile;
  File? idFile;
  String lat = "";
  String long = "";
  String adress = "";
  List<String> languages = [""];

  addLanguage() {
    log("message");
    languages.add("");
    setState(() {});
  }

  removeLanguage(int index) {
    languages.removeAt(index);
    setState(() {});
  }

  selectLanguage(String lang, int index) {
    languages[index] = lang;
    setState(() {});
  }

  GetLat(String laet) {
    lat = laet;
    setState(() {});
  }

  GetLong(String longt) {
    long = longt;
    setState(() {});
  }

  Adress(String adressw) {
    adress = adressw;
    setState(() {});
  }

  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorConstants().screenColor,
      body: OverlayLoadingWidget(
        child: CoverWidget(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 10,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 30,
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back),
                      onPressed: () {
                        if (activeStep > 0) {
                          setState(() {
                            activeStep--;
                          });
                        } else {
                          navigatorKey.currentState
                              ?.pushReplacementNamed(LoginScreen.routeName);
                        }
                      },
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          activeStep == 0
                              ? "Create Account"
                              : activeStep == 2
                                  ? "Other details"
                                  : activeStep == 1
                                      ? "Enter code"
                                      : "Verification",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: ColorConstants().secondaryColor,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: Colors.transparent,
                      ),
                      onPressed: () {
                        navigatorKey.currentState
                            ?.pushReplacementNamed(LoginScreen.routeName);
                      },
                    ),
                  ],
                ),

                /* Container(
                  margin: EdgeInsets.only(
                      left: constants.responsivePadding20,
                      right: constants.responsivePadding20),
                  child: Text(
                    "Setup ${activeStep + 1}",
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: ColorConstants().primaryColor,
                        fontSize: constants.responsiveFontSize18),
                  ),
                ),*/
                const SizedBox(
                  height: 15,
                ),
                if (activeStep == 0)
                  SignUpWidget(
                    lastnameController: lastnameController,
                    confirmPasswordController: confirmPasswordController,
                    emailController: emailController,
                    formKey: _formKey,
                    nameController: nameController,
                    passwordController: passwordController,
                    phoneController: phoneController,
                  ),
                if (activeStep == 1)
                  EnterCodeScreen(onConfirm: (number) {
                    setState(() => activeStep = activeStep + 1);
                    MainNavigationHelper.navigateToMain(context);
                    print(activeStep);
                  }),
                if (activeStep == 3)
                  DocumentSubmissionWidget(
                    certificateExpiryDate: certificateExpiryDate,
                    cvExpiryDate: cvExpiryDate,
                    idExpiryDate: idExpiryDate,
                    onCertificateDateSelected: (dateTime) {
                      certificateExpiryDate = dateTime;
                      certificateExpiryDatePicked = true;
                      setState(() {});
                    },
                    onCvDateSelected: (dateTime) {
                      cvExpiryDate = dateTime;
                      cvExpiryDatePicked = true;
                      setState(() {});
                    },
                    onIdDateSelected: (dateTime) {
                      idExpiryDate = dateTime;
                      idExpiryDatePicked = true;
                      setState(() {});
                    },
                    isCertificatedDatePicked: certificateExpiryDatePicked,
                    isCvDatePicked: cvExpiryDatePicked,
                    isIdDatePicked: idExpiryDatePicked,
                    onCertificateFileSelected: (file) {
                      certificateFile = file;
                      setState(() {});
                    },
                    onCvFileSelected: (file) {
                      cvFile = file;
                      setState(() {});
                    },
                    onIdFileSelected: (file) {
                      idFile = file;
                      setState(() {});
                    },
                  ),
                if (activeStep == 2)
                  DetailsWidget(
                    Adress: Adress,
                    GetLat: GetLat,
                    GetLong: GetLong,
                    controller: controller,
                    languages: languages,
                    addLanguage: addLanguage,
                    removeLanguage: removeLanguage,
                    selectLanguage: selectLanguage,
                  ),
                if (activeStep == 3)
                  const SizedBox(
                    height: 30,
                  ),
                if (activeStep == 3)
                  Consumer(builder: (context, ref, child) {
                    return TextButtonWidget(
                      buttonWidth: MediaQuery.of(context).size.width,
                      function: () async {
                        FocusScope.of(context).unfocus();

                        final screenNotifier =
                            ref.watch(screenNotifierProvider.notifier);
                        screenNotifier.updateLoading(isLoading: true);
                        await _userController.handleRegister(
                            context: context,
                            firstname: nameController.text,
                            lastname: lastnameController.text,
                            email: emailController.text,
                            password: passwordController.text,
                            passwordConfirmation:
                                confirmPasswordController.text,
                            phoneNumber: phoneController.text,
                            cvFilePath: cvFile!,
                            cvFileExpiryDate:
                                cvExpiryDate.toString().substring(0, 10),
                            certificateFilePath: certificateFile!,
                            certificateFileExpiryDate: certificateExpiryDate
                                .toString()
                                .substring(0, 10),
                            idFilePath: idFile!,
                            idFileExpiryDate:
                                idExpiryDate.toString().substring(0, 10),
                            latitude: lat,
                            longitude: long,
                            address: adress,
                            languages: languages);
                        await UserService().updateUserData();

                        screenNotifier.updateLoading(isLoading: false);
                      },
                      text: 'Finish',
                      fontSize: constants.responsiveFontSize20,
                      padding: constants.responsivePadding15,
                      hasShadow: true,
                      isFilled: true,
                      buttonColor: ColorConstants().primaryColor,
                    );
                  }),
                /* const SizedBox(
                  height: 30,
                ),
                EasyStepper(
                  activeStep: activeStep,
                  stepBorderRadius: 15,
                  borderThickness: 2,
                  stepRadius: 20,
                  finishedStepBorderColor: ColorConstants().primaryColor,
                  finishedStepTextColor: ColorConstants().primaryColor,
                  finishedStepBackgroundColor: ColorConstants().primaryColor,
                  activeStepIconColor: ColorConstants().primaryColor,
                  showLoadingAnimation: false,
                  showStepBorder: false,
                  stepShape: StepShape.circle,
                  steps: [
                    EasyStep(
                      customStep: Container(
                          width: 80,
                          alignment: Alignment.center,
                          color: activeStep >= 0
                              ? ColorConstants().primaryColor
                              : ColorConstants()
                                  .secondaryColor
                                  .withOpacity(0.5),
                          child: Text(
                            "1",
                            style: TextStyle(
                                color: ColorConstants().screenColor,
                                fontSize: constants.responsiveFontSize15,
                                fontWeight: FontWeight.bold),
                          )),
                    ),
                    EasyStep(
                      customStep: Container(
                          width: 80,
                          alignment: Alignment.center,
                          color: activeStep >= 1
                              ? ColorConstants().primaryColor
                              : ColorConstants()
                                  .secondaryColor
                                  .withOpacity(0.5),
                          child: Text(
                            "2",
                            style: TextStyle(
                                color: ColorConstants().screenColor,
                                fontSize: constants.responsiveFontSize15,
                                fontWeight: FontWeight.bold),
                          )),
                    ),
                    EasyStep(
                      customStep: Container(
                          width: 80,
                          alignment: Alignment.center,
                          color: activeStep >= 2
                              ? ColorConstants().primaryColor
                              : ColorConstants()
                                  .secondaryColor
                                  .withOpacity(0.5),
                          child: Text(
                            "3",
                            style: TextStyle(
                                color: ColorConstants().screenColor,
                                fontSize: constants.responsiveFontSize15,
                                fontWeight: FontWeight.bold),
                          )),
                    ),
                  ],
                  onStepReached: (index) {
                    log("$index");
                    log("${_formKey.currentState != null && _formKey.currentState!.validate()}");
                    if (_formKey.currentState != null &&
                        _formKey.currentState!.validate()) {
                      setState(() => activeStep = index);
                    } else if (cvFile != null &&
                        idFile != null &&
                        certificateFile != null &&
                        cvExpiryDatePicked != false &&
                        idExpiryDatePicked != false &&
                        certificateExpiryDatePicked != false) {
                      setState(() => activeStep = index);
                    }
                  },
                ),*/
                if (activeStep != 3 && activeStep != 1)
                  TextButtonWidget(
                    buttonWidth: MediaQuery.of(context).size.width,
                    function: () async {
                      print("$activeStep");
                      print(
                          "${_formKey.currentState != null && _formKey.currentState!.validate()}");
                      if (activeStep == 0) {
                        await signUpUser();
                        //  setState(() => activeStep = activeStep + 1);
                      } else if (/*cvFile != null &&
                          idFile != null &&
                          certificateFile != null &&
                          cvExpiryDatePicked != false &&
                          idExpiryDatePicked != false &&
                          certificateExpiryDatePicked != false*/
                          true) {
                        //  setState(() => activeStep = activeStep + 1);
                      } else {
                        toastWidget(
                            message: "Please fill all fields", isError: true);
                      }

                      // if (_formKey.currentState!.validate()) {}
                    },
                    text: 'Next',
                    fontSize: constants.responsiveFontSize20,
                    padding: constants.responsivePadding15,
                    hasShadow: true,
                    isFilled: true,
                    buttonColor: ColorConstants().primaryColor,
                  ),
                const SizedBox(
                  height: 20,
                ),
                if (activeStep == 0)
                  Column(
                    children: [
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                        "Or continue with",
                        style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontWeight: FontWeight.w500,
                            fontSize: constants.responsiveFontSize14),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Consumer(builder: (context, ref, _) {
                        return ImageIconWidget(
                          onPressedFunction: () async {
                            final screenNotifier =
                                ref.watch(screenNotifierProvider.notifier);
                            screenNotifier.updateLoading(isLoading: true);
                            // await _userController.handleGoogleSignIn();
                            screenNotifier.updateLoading(isLoading: false);
                          },
                          imagePath:
                              "assets/images/9baefbe8f8feffab0fe67682e140e1b1.png",
                          text: "Sign-In with Google",
                        );
                      }),
                      const SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 12.0),
                  child: Text.rich(
                    TextSpan(
                      text: 'By creating an account, you agree to our ',
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                      children: [
                        TextSpan(
                          text: 'Privacy policy',
                          style: TextStyle(color: Colors.blue),
                        ),
                        TextSpan(
                          text: ' and ',
                        ),
                        TextSpan(
                          text: 'Terms of use',
                          style: TextStyle(color: Colors.blue),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                /*  Center(
                  child: InkWell(
                    onTap: () {
                      navigatorKey.currentState
                          ?.pushReplacementNamed(LoginScreen.routeName);
                    },
                    child: Text(
                      "Login",
                      style: TextStyle(
                          color: ColorConstants().secondaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: constants.responsiveFontSize15),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                )*/
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> signUpUser(
      /*  required BuildContext context,
   required TextEditingController nameController,
    required TextEditingController lastnameController,
    required TextEditingController emailController,
    required TextEditingController passwordController,
    required TextEditingController confirmPasswordController,
    required GlobalKey<FormState> formKey,*/
      ) async {
    print("callinggggggggggggggggggg");
    if (!_formKey.currentState!.validate()) return false;

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (password != confirmPasswordController.text.trim()) {
      GeneralController.ErrorNotif("Error", "Passwords do not match.", context);
      return false;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      var res = await http.post(
        Uri.parse('$baseUrl/provider/auth/register'),
        headers: {'Accept': 'application/json'},
        body: {
          "first_name": nameController.text.trim(),
          "last_name": lastnameController.text.trim(),
          "email": email,
          "password": password,
          "password_confirmation": confirmPasswordController.text.trim(),
          "phone_number": phoneController.text
        },
      );

      // Remove loading

      if (res.statusCode == 200) {
        final response = jsonDecode(res.body);

        constants.token = response['token'];
        print(response['token']);

        final prefs = await _getPrefs();
        await prefs.clear();
        await prefs.setString("token", constants.token);
        await prefs.setString("first_name", response['user']['first_name']);
        await prefs.setString("last_name", response['user']['last_name']);
        await prefs.setString("email", response['user']['email']);
        await prefs.setString("id", response['user']['id'].toString());
        await prefs.setString("stored_email", email);
        await prefs.setString("stored_password", password);

        // await commonServices.initialSetting();

        try {
          await UserService().updateUserData();
        } catch (e) {
          print('Error updating user data: $e');
        }

        /*navigatorKey.currentState
            ?.pushReplacementNamed(BottomNavWrapper.routeName);*/
        Navigator.pop(context);
        setState(() => activeStep = activeStep + 1);

        toastWidget(message: "Signup successfull", isError: false);

        return true;
      } else {
        Navigator.pop(context);
        final response = jsonDecode(res.body);
        print(response['message']);

        toastWidget(
            message: response['message'] ?? 'Unknown error', isError: true);

        return false;
      }
    } catch (e) {
      Navigator.pop(context);
      GeneralController.ErrorNotif("Error", "Connection error", context);
      print("Exception during registration: $e");
      return false;
    }
  }
}
