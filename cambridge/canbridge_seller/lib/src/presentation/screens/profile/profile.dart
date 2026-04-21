import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:canbridge_seller_clean/src/presentation/screens/signup_flow/widgets/pick_document.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/controllersmaper.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/drawer/drawer.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/languages/languages_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/permissions/permissions_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/theme/theme_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/payout/payout_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // <--- NEW IMPORT
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geocoding/geocoding.dart'; // For reverse geocoding

import '../../../data/models/user_model.dart';
import '../../controllers/user_controller.dart';
import '/src/presentation/screens/profile/widgets/document.dart';
import '/src/presentation/screens/profile/widgets/verification_item.dart';
import 'package:flutter/material.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/cover.dart';
import '../../widgets/heading.dart';
import '../../widgets/languages.dart';
import '../../widgets/location_search_text_field.dart';
import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';
import 'package:dio/dio.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = "/Profile-Screen";
  @override
  State<StatefulWidget> createState() {
    return _ProfileScreenState();
  }
}

class _ProfileScreenState extends State<ProfileScreen> {
  // --- STATE VARIABLES ---
  List<String> languages = [""];
  String? errorMessage;
  bool hasError = false;

  // Edit Toggles
  bool _isEditingFullName = false;
  bool _isEditingEmail = false;
  bool _isEditingPhone = false;
  bool _isEditingCountry = false;

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController countryOfOriginController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  final List<Map<String, dynamic>> countriesList = [
    {'id': 1, 'name': 'Morocco'},
    {'id': 2, 'name': 'France'},
    {'id': 3, 'name': 'Spain'},
    {'id': 4, 'name': 'Germany'},
    {'id': 5, 'name': 'United States'},
    {'id': 6, 'name': 'Canada'},
    {'id': 7, 'name': 'Italy'},
    {'id': 8, 'name': 'Brazil'},
    {'id': 9, 'name': 'Japan'},
    {'id': 10, 'name': 'China'},
    {'id': 11, 'name': 'United Kingdom'},
    {'id': 12, 'name': 'Australia'},
    {'id': 13, 'name': 'Netherlands'},
    {'id': 14, 'name': 'Belgium'},
    {'id': 15, 'name': 'Switzerland'},
    {'id': 16, 'name': 'Portugal'},
    {'id': 17, 'name': 'Poland'},
    {'id': 18, 'name': 'Romania'},
    {'id': 19, 'name': 'Ukraine'},
    {'id': 20, 'name': 'Russia'},
  ];

  // Location Data
  String? _address;
  String? _latitude;
  String? _longitude;

  // --- GOOGLE MAPS STATE ---
  final Completer<GoogleMapController> _mapController = Completer();
  Set<Marker> _markers = {};
  // Default position (e.g., Tangier, Morocco) - change as needed
  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(35.7595, -5.8340),
    zoom: 12,
  );

  List<TextEditingController> languageControllers = [TextEditingController()];

  final UserController _userController = GetIt.I<UserController>();
  UserModel? _user;
  bool isLoading = false;

  // Documents & Files
  File? profilePictureFile;
  File? idFile;
  String? idExp;
  File? cvFile;
  String? cvExp;
  File? certificateFile;
  String? certificateExp;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    fetchProfileData();
    fetchProfileData2();
  }

  // --- API LOGIC ---

  Future<void> fetchProfileData2() async {
    try {
      setState(() {
        isLoading = true;
        hasError = false;
        errorMessage = null;
      });

      final dio = Dio();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await dio.get(
        "https://canbridge.devarch-digital.com/api/provider/user",
        options: Options(
          headers: {"Authorization": "Bearer $token"},
        ),
      );

      final data = response.data["data"];

      // Fill Text Fields
      nameController.text = "${data["first_name"] ?? ""} ${data["last_name"] ?? ""}".trim();
      emailController.text = data["email"] ?? "";
      // Initialize Location from API if available
      _latitude = data["latitude"];
      _longitude = data["longitude"];
      _locationController.text = data["address"] ?? "";
      await prefs.setString(
        'user_profile_picture',
        data["profile_picture"]?.toString() ?? '',
      );
      // Update Map if we have coordinates
      if (_latitude != null && _longitude != null) {
        _updateMapPosition(double.tryParse(_latitude!) ?? 0.0,
            double.tryParse(_longitude!) ?? 0.0);
      }

      // Handle Languages
      languageControllers.clear();
      final langs = data["languages"];

      if (langs != null && langs is List && langs.isNotEmpty) {
        final List<String> cleaned = langs
            .map((lang) {
              final trimmed = lang.toString().trim();
              return trimmed;
            })
            .where((l) => l.isNotEmpty)
            .map((l) {
              return l[0].toUpperCase() + l.substring(1);
            })
            .toList();

        final String combined = cleaned.join(", ");

        if (languages.isEmpty) {
          languages.add(combined);
        } else {
          languages[0] = combined;
        }
        setState(() {});
      } else {
        languageControllers.add(TextEditingController());
      }

      setState(() {
        _user = UserModel.fromJson(data);
      });

      setState(() => isLoading = false);
    } catch (e) {
      print("FETCH PROFILE ERROR: $e");
      setState(() {
        isLoading = false;
        hasError = true;
        errorMessage = "Unable to load profile data. Please check your internet connection and try again.";
      });
    }
  }

  Future<void> fetchProfileData() async {
    try {
      setState(() {
        isLoading = true;
        hasError = false;
        errorMessage = null;
      });
      await _userController.setUserProfile();
      
      final prefs = await SharedPreferences.getInstance();
      final savedCountry = prefs.getString("country_of_origin") ?? "";
      
      setState(() {
        _user = _userController.user;
        if (_user != null) {
          nameController.text = "${_user!.firstName ?? ""} ${_user!.lastName ?? ""}".trim();
          emailController.text = _user!.email ?? "";
          phoneNumberController.text = _user!.phoneNumber ?? "";
          final apiCountry = _user!.countryOfOrigin ?? "";
          if (countryOfOriginController.text.isEmpty) {
            countryOfOriginController.text = savedCountry.isNotEmpty ? savedCountry : apiCountry;
          }
          
          idExp = _user?.documents?.id?.expDate;
          cvExp = _user?.documents?.cv?.expDate;
          certificateExp = _user?.documents?.certificate?.expDate;
        }
        isLoading = false;
      });
    } catch (e) {
      print("fetchProfileData error: $e");
      setState(() {
        isLoading = false;
        hasError = true;
        errorMessage = "Unable to load profile data. Please check your internet connection and try again.";
      });
    }
  }

  // --- MAP HELPER LOGIC ---
  Future<void> _updateMapPosition(double lat, double lng) async {
    final GoogleMapController controller = await _mapController.future;

    // 1. Move Camera
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: LatLng(lat, lng), zoom: 15),
    ));

    // 2. Add/Update Marker
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId("selected-location"),
          position: LatLng(lat, lng),
        )
      };
    });
  }

  // --- FILE PICKING LOGIC ---
  Future<File?> pickDocument({bool fromCamera = false}) async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 85,
    );

    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  Future<File?> pickDocumentWithDialog() async {
    final result = await showModalBottomSheet<File?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF4A90E2),
                  child: Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: const Text('Take Photo'),
                subtitle: const Text('Use camera to capture a new photo'),
                onTap: () async {
                  final picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 85,
                  );
                  if (image != null && ctx.mounted) {
                    Navigator.pop(ctx, File(image.path));
                  } else if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF4A90E2),
                  child: Icon(Icons.photo_library, color: Colors.white),
                ),
                title: const Text('Choose from Gallery'),
                subtitle: const Text('Select an existing photo'),
                onTap: () async {
                  final picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 85,
                  );
                  if (image != null && ctx.mounted) {
                    Navigator.pop(ctx, File(image.path));
                  } else if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
    return result;
  }

  Future<String?> pickExpirationDate() async {
  final DateTime now = DateTime.now();

  final DateTime? selected = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: now,          // Prevent selecting past dates
    lastDate: DateTime(2100),
  );

  if (selected != null) {
    return "${selected.year}-"
        "${selected.month.toString().padLeft(2, '0')}-"
        "${selected.day.toString().padLeft(2, '0')}";
  }
  return null;
}

  void openDocumentPicker({
    required String title,
    required Function(File file) onDocumentSelected,
    required Function(String expDate) onExpirationSelected,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.upload_file, size: 28),
                title: const Text("Choose Document"),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await pickDocumentWithDialog();
                  if (picked != null) onDocumentSelected(picked);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month, size: 28),
                title: const Text("Select Expiration Date"),
                onTap: () async {
                  final date = await pickExpirationDate();
                  if (date != null) onExpirationSelected(date);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  // --- SAVE & UPDATE LOGIC ---

  Future<bool> uploadProfilePictureIfNeeded() async {
    if (profilePictureFile == null) return true;
    try {
      setState(() => isLoading = true);
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? constants.token;
      final dio = Dio();
      final form = FormData.fromMap({
        '_method': 'PUT',
        'profile_picture': await MultipartFile.fromFile(
          profilePictureFile!.path,
          filename: profilePictureFile!.path.split('/').last,
        ),
      });

      final resp = await dio.post(
        "https://canbridge.devarch-digital.com/api/provider/profile/picture",
        data: form,
        options: Options(headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
        }),
      );
      setState(() => isLoading = false);
      return resp.statusCode == 200 || resp.statusCode == 201;
    } catch (e) {
      setState(() => isLoading = false);
      return false;
    }
  }

  Future<bool> updateProfileInfo() async {
    try {
      print("🔹 Starting updateProfileInfo...");
      setState(() => isLoading = true);

      // Get token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? constants.token;
      print("Token: $token");

      final dio = Dio();

      // Process languages
      final List<String> languagesList = languages[0]
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      print("Languages list: $languagesList");

      // Split full name into first and last name
      final fullName = nameController.text.trim();
      final nameParts = fullName.split(' ');
      final firstName = nameParts.isNotEmpty ? nameParts.first : '';
      final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

      // Build form data
      final Map<String, dynamic> formMap = {
        "_method": "PUT",
        "first_name": firstName,
        "last_name": lastName,
        "email": emailController.text,
        "phone_number": phoneNumberController.text,
        "country_of_origin": countryOfOriginController.text,
        "location[latitude]": _latitude,
        "location[longitude]": _longitude,
        "location[address]": _locationController.text,
      };
      
      await prefs.setString("country_of_origin", countryOfOriginController.text);

      // Add languages dynamically
      for (int i = 0; i < languagesList.length; i++) {
        formMap["languages[$i]"] = languagesList[i].toLowerCase();
      }

      print("FormMap to send: $formMap");

      final form = FormData.fromMap(formMap);

      // Send request
      final response = await dio.post(
        "https://canbridge.devarch-digital.com/api/provider/profile/update",
        data: form,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
            'Accept': 'application/json',
          },
          validateStatus: (status) {
            // Accept all status codes so we can handle them manually
            return true;
          },
        ),
        onSendProgress: (sent, total) {
          print("📤 Upload progress: $sent/$total");
        },
      );

      print("Response received!");
      print("Status code: ${response.statusCode}");
      print("Response body: ${response.data}");

      setState(() => isLoading = false);

      final success = response.statusCode == 200 || response.statusCode == 201;
      print("Update successful: $success");

      return success;
    } on DioError catch (dioError) {
      print("❌ DioError occurred: ${dioError.message}");
      if (dioError.response != null) {
        print("Server status code: ${dioError.response?.statusCode}");
        print("Server response body: ${dioError.response?.data}");
      } else {
        print("No response received from server.");
      }
      setState(() => isLoading = false);
      return false;
    } catch (e, stackTrace) {
      print("❌ Unexpected Exception: $e");
      print(stackTrace);
      setState(() => isLoading = false);
      return false;
    }
  }

Future<bool> updateDocuments() async {
  List<String> missingDocs = [];

  final hasExistingId =
      _user?.documents?.id?.expDate != null &&
      _user!.documents!.id!.expDate!.isNotEmpty;

  final hasExistingCv =
      _user?.documents?.cv?.expDate != null &&
      _user!.documents!.cv!.expDate!.isNotEmpty;

  final hasExistingCertificate =
      _user?.documents?.certificate?.expDate != null &&
      _user!.documents!.certificate!.expDate!.isNotEmpty;

  // 🔍 ID DOCUMENT
  if (!hasExistingId && (idFile == null || idExp == null || idExp!.isEmpty)) {
    missingDocs.add("ID document");
  }

  // 🔍 CV DOCUMENT
  if (!hasExistingCv && (cvFile == null || cvExp == null || cvExp!.isEmpty)) {
    missingDocs.add("CV document");
  }

  // 🔍 CERTIFICATE DOCUMENT
  if (!hasExistingCertificate &&
      (certificateFile == null ||
          certificateExp == null ||
          certificateExp!.isEmpty)) {
    missingDocs.add("Certificate document");
  }

  // ❌ IF ANY MISSING → SHOW ERROR
  if (missingDocs.isNotEmpty) {
    print("Missing documents: $missingDocs");
    toastWidget(
      message: "Document(s) missing:\n• ${missingDocs.join("\n• ")}",
      isError: true,
    );
    return false;
  }

  // ✅ All documents valid
  setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? constants.token;
    final dio = Dio();

    Future<bool> uploadSingleDocument({
      required String docName,
      File? file,
      String? expDate,
      required String apiKey,
    }) async {
      if (file == null && expDate == null) return true;

      final map = <String, dynamic>{};
      if (file != null) {
        map["documents[$apiKey]"] = await MultipartFile.fromFile(
          file.path,
          filename: file.path.split("/").last,
        );
      }
      if (expDate != null) map["documents[$apiKey][exp_date]"] = expDate;
      map["_method"] = "PUT";

      try {
        final resp = await dio.post(
          "https://canbridge.devarch-digital.com/api/provider/profile/documents",
          data: FormData.fromMap(map),
          options: Options(headers: {
            "Authorization": "Bearer $token",
            "Accept": "application/json",
            "Content-Type": "multipart/form-data",
          }),
        );
        return resp.statusCode == 200 || resp.statusCode == 201;
      } catch (e) {
        return false;
      }
    }

    bool idResult = await uploadSingleDocument(
        docName: "ID", file: idFile, expDate: idExp, apiKey: "id");
    bool cvResult = await uploadSingleDocument(
        docName: "CV", file: cvFile, expDate: cvExp, apiKey: "cv");
    bool certResult = await uploadSingleDocument(
        docName: "Certificate",
        file: certificateFile,
        expDate: certificateExp,
        apiKey: "certificate");

    setState(() => isLoading = false);
    return idResult && cvResult && certResult;
  }

  Future<void> saveAllChanges() async {
    try {
      setState(() => isLoading = true);
      // 1. Picture
      if (profilePictureFile != null) {
        final ok = await uploadProfilePictureIfNeeded();
        if (!ok) {
          await fetchProfileData();
          toastWidget(
              message: "Failed to upload profile picture", isError: true);
          setState(() => isLoading = false);
          return;
        }
      }
      // 2. Info (Name, Loc, Langs)
      if (validateProfileInfo()) {
        final profileOk = await updateProfileInfo();
        if (!profileOk) {
          await fetchProfileData();
          toastWidget(
            message: "Failed to update profile",
            isError: true,
          );
          return;
        }
      } else {
        return;
      }
      // 3. Documents
      final docsOk = await updateDocuments();
      if (!docsOk) {
        await fetchProfileData();
        setState(() => isLoading = false);
        //  toastWidget(message: "Failed to update documents", isError: true);
        return;
      }
      await fetchProfileData();
      toastWidget(message: "Profile updated successfully", isError: false);
    } catch (e) {
      print("Unexpected error $e");
      toastWidget(message: "$e", isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  bool validateProfileInfo() {
    if (nameController.text.trim().isEmpty) {
      toastWidget(message: "Full name is required", isError: true);
      return false;
    }

    if (emailController.text.trim().isEmpty) {
      toastWidget(message: "Email is required", isError: true);
      return false;
    }

    if (!emailController.text.contains("@")) {
      toastWidget(message: "Invalid email address", isError: true);
      return false;
    }

    if (phoneNumberController.text.trim().isEmpty) {
      toastWidget(message: "Phone number is required", isError: true);
      return false;
    }

    if (_latitude == null || _longitude == null) {
      toastWidget(message: "Location is required", isError: true);
      return false;
    }

    if (_locationController.text.trim().isEmpty) {
      toastWidget(message: "Address is required", isError: true);
      return false;
    }

    if (languages.isEmpty || languages[0].trim().isEmpty) {
      toastWidget(message: "At least one language is required", isError: true);
      return false;
    }

    return true;
  }

  // --- BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("Settings", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hasError
              ? _buildErrorState()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 25),

                  // 1. PERSONAL INFORMATION
                  _buildSectionHeader("Personal Information"),
                  const SizedBox(height: 10),
                  _buildSettingCard(children: [
                    _EditableTile(
                      label: "Full Name",
                      icon: Icons.person_outline,
                      controller: nameController,
                      isEditing: _isEditingFullName,
                      onToggle: () => setState(
                          () => _isEditingFullName = !_isEditingFullName),
                    ),
                    _EditableTile(
                      label: "Email",
                      icon: Icons.email_outlined,
                      controller: emailController,
                      isEditing: _isEditingEmail,
                      onToggle: () =>
                          setState(() => _isEditingEmail = !_isEditingEmail),
                    ),
                    _EditableTile(
                      label: "Phone Number",
                      icon: Icons.phone_outlined,
                      controller: phoneNumberController,
                      isEditing: _isEditingPhone,
                      onToggle: () =>
                          setState(() => _isEditingPhone = !_isEditingPhone),
                    ),
                    _CountrySelectorTile(
                      label: "Country of Origin",
                      icon: Icons.flag_outlined,
                      controller: countryOfOriginController,
                      countriesList: countriesList,
                      isEditing: _isEditingCountry,
                      onToggle: () =>
                          setState(() => _isEditingCountry = !_isEditingCountry),
                    ),
                    _EditableTile(
                      label: "Password",
                      icon: Icons.lock_outline,
                      controller: TextEditingController(text: "••••••••••••"),
                      isEditing: false,
                      hideEditIcon: true,
                    ),
                  ]),

                  const SizedBox(height: 25),

                  // 2. LOCALIZATION (Linked Map)
                  _buildSectionHeader("Localization"),
                  const SizedBox(height: 10),
                  _buildLocalizationCard(),

                  const SizedBox(height: 25),

                  // 3. LANGUAGES
                  _buildSectionHeader("Languages"),
                  const SizedBox(height: 10),
                  /*  _buildSettingCard(
                    children: [*/
                 Container(
    padding: const EdgeInsets.only(bottom: 16,top: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child:  LanguagesWidget(
                    onLanguageSelected: (value) {
                      languages[0] = value;
                    },
                    value: languages[0],
                  )),
                  /*   ],
                  ),*/

                  const SizedBox(height: 25),

                  // 4. DOCUMENTS
                  _buildSectionHeader("Documents"),
                  const SizedBox(height: 10),
                  _buildDocumentGroupWithNetwork(),

                  const SizedBox(height: 25),

                  // 5. VERIFICATION
                  _buildSectionHeader("Verification"),
                  const SizedBox(height: 10),
                  _buildSettingCard(children: [
                    _verifyTile("Email", _user?.emailVerified ?? false),
                    _divider(),
                    _verifyTile(
                        "Phone Number", _user?.phoneNumberVerified ?? false),
                  ]),

                  const SizedBox(height: 25),
/*
                  // 6. APP SETTINGS
                  _buildSectionHeader("App Settings"),
                  const SizedBox(height: 10),
                  _buildSettingCard(children: [
                    _settingsTile(
                      icon: Icons.language,
                      label: "Languages",
                      onTap: () => Navigator.pushNamed(context, LanguagesScreen.routeName),
                    ),
                    _divider(),
                    _settingsTile(
                      icon: Icons.security,
                      label: "Permissions",
                      onTap: () => Navigator.pushNamed(context, PermissionsScreen.routeName),
                    ),
                    _divider(),
                    _settingsTile(
                      icon: Icons.dark_mode,
                      label: "Theme",
                      onTap: () => Navigator.pushNamed(context, ThemeScreen.routeName),
                    ),
                    _divider(),
                    _settingsTile(
                      icon: Icons.account_balance_wallet,
                      label: "Payout Settings",
                      onTap: () => Navigator.pushNamed(context, PayoutScreen.routeName),
                    ),
                  ]),
*/
                  const SizedBox(height: 40),

                  // SAVE BUTTON
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.55,
                    child: TextButtonWidget(
                      hasShadow: false,
                      buttonWidth: MediaQuery.of(context).size.width * 0.55,
                      function: () async {
                        await saveAllChanges();
                        FocusScope.of(context).unfocus();
                      },
                      text: 'Save',
                      isFilled: true,
                      buttonColor: ColorConstants().primaryColor,
                      fontSize: 16,
                      padding: constants.responsivePadding10,
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 64,
                color: ColorConstants().errorColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Error Loading Profile",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage ?? "Please check your internet connection and try again.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  hasError = false;
                  errorMessage = null;
                });
                fetchProfileData();
                fetchProfileData2();
              },
              icon: const Icon(Icons.refresh),
              label: const Text("Try Again"),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstants().primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildProfileHeader() {
    ImageProvider avatar;
    if (profilePictureFile != null) {
      avatar = FileImage(profilePictureFile!);
    } else if (_user?.profilePicture != null &&
        _user!.profilePicture!.isNotEmpty) {
      avatar = NetworkImage(_user!.profilePicture!);
    } else {
      final name = '${_user?.firstName ?? ''} ${_user?.lastName ?? ''}'.trim();
      avatar = NetworkImage('https://ui-avatars.com/api/?name=${Uri.encodeComponent(name.isEmpty ? 'User' : name)}&background=random&color=fff&size=200');
    }

    return Column(
      children: [
        Center(
          child: GestureDetector(
            onTap: () async {
              final picked = await pickDocument();
              if (picked != null) {
                setState(() => profilePictureFile = picked);
                await uploadProfilePictureIfNeeded();
              }
            },
            child: Stack(
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: ColorConstants().primaryColor, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    image: DecorationImage(image: avatar, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ColorConstants().primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          nameController.text.trim(),
          style: const TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        Text(
          emailController.text,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

Widget _buildLocalizationCard() {
  return Container(
    padding: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 📍 Address Input
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Address",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),

              /// ✅ NEW WIDGET
              LocationSearchTextFieldWidget2(
                controller: _locationController,
                filledColor: Colors.grey.shade50,
                onLocationSelected: (location) {
                  setState(() {
                    _address = location.address;
                    _latitude = location.latitude?.toString();
                    _longitude = location.longitude?.toString();
                  });

                  /// update map + marker
                  _updateMapFromStrings();
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),

      ],
    ),
  );
}


  /// Helper function to update map from nullable string coordinates
  Future<void> _updateMapFromStrings() async {
    if (_latitude != null &&
        _longitude != null &&
        double.tryParse(_latitude!) != null &&
        double.tryParse(_longitude!) != null) {
      final lat = double.parse(_latitude!);
      final lng = double.parse(_longitude!);
      _updateMapPosition(lat, lng);
    }
  }

  /// Update marker and animate camera
  Future<void> _updateMapPosition2(double lat, double lng) async {
    final GoogleMapController controller = await _mapController.future;
    setState(() {
      _markers = {
        Marker(markerId: const MarkerId("selected"), position: LatLng(lat, lng))
      };
    });
    controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(lat, lng), zoom: 15)));
  }

  Widget _buildDocumentGroupWithNetwork() {
    return Column(
      children: [
        _documentTile(
          "ID Card",
          idFile,
          idExp,
          networkUrl: _user?.documents?.id?.url,
          onTap: () {
            openDocumentPicker(
              title: "Upload ID Card",
              onDocumentSelected: (file) => setState(() => idFile = file),
              onExpirationSelected: (date) => setState(() => idExp = date),
            );
          },
        ),
        const SizedBox(height: 14),
        _documentTile(
          "CV",
          cvFile,
          cvExp,
          networkUrl: _user?.documents?.cv?.url,
          onTap: () {
            openDocumentPicker(
              title: "Upload CV",
              onDocumentSelected: (file) => setState(() => cvFile = file),
              onExpirationSelected: (date) => setState(() => cvExp = date),
            );
          },
        ),
        const SizedBox(height: 14),
        _documentTile(
          "Certificate",
          certificateFile,
          certificateExp,
          networkUrl: _user?.documents?.certificate?.url,
          onTap: () {
            openDocumentPicker(
              title: "Upload Certificate",
              onDocumentSelected: (file) =>
                  setState(() => certificateFile = file),
              onExpirationSelected: (date) =>
                  setState(() => certificateExp = date),
            );
          },
        ),
      ],
    );
  }

  Widget _documentTile(String title, File? localFile, String? localExpDate,
      {required VoidCallback onTap, String? networkUrl}) {
    ImageProvider imageProvider;
    if (localFile != null) {
      imageProvider = FileImage(localFile);
    } else if (networkUrl != null && networkUrl.isNotEmpty) {
      imageProvider = NetworkImage(networkUrl);
    } else {
      imageProvider = const AssetImage("assets/images/file-placeholder.png");
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  image:
                      DecorationImage(image: imageProvider, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    localExpDate == null
                        ? "No expiration date"
                        : "Expires: $localExpDate",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _verifyTile(String label, bool verified) {
    return ListTile(
      title: Text(label,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: verified ? Colors.green : Colors.orange,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          verified ? "Verified" : "Verify now",
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: Divider(
          height: 1, thickness: 0.8, color: Colors.grey.withOpacity(0.25)),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ColorConstants().primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: ColorConstants().primaryColor, size: 20),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(children: children),
    );
  }
}

// --- HELPER CLASSES ---

class _CustomDivider extends StatelessWidget {
  const _CustomDivider();
  @override
  Widget build(BuildContext context) {
    return Divider(
        height: 1,
        thickness: 1,
        color: Colors.grey[100],
        indent: 60,
        endIndent: 20);
  }
}

class _EditableTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool isEditing;
  final VoidCallback? onToggle; // optional toggle for pen icon
  final bool hideEditIcon;

  const _EditableTile({
    required this.label,
    required this.icon,
    required this.controller,
    this.isEditing = true,
    this.onToggle,
    this.hideEditIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon Box
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ColorConstants().primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 22, color: ColorConstants().primaryColor),
          ),
          const SizedBox(width: 16),

          // Label + TextField
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[500]),
                ),
                SizedBox(
                  height: 35,
                  child: TextField(
                    controller: controller,
                    enabled: isEditing,
                    autofocus: true,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 0, vertical: 8),
                      border: isEditing
                          ? UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: ColorConstants().primaryColor))
                          : InputBorder.none,
                      enabledBorder: isEditing
                          ? UnderlineInputBorder(
                              borderSide: BorderSide(
                                  color: ColorConstants().primaryColor))
                          : InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                    onChanged: (val) {
                      // controller is automatically updated
                      // optional: debug print
                      print("$label updated: $val");
                    },
                  ),
                ),
              ],
            ),
          ),

          // Optional edit/check icon
          if (!hideEditIcon)
            IconButton(
              onPressed: onToggle,
              icon: Icon(
                isEditing
                    ? Icons.check_circle
                    : Icons.mode_edit_outline_outlined,
                color: isEditing
                    ? ColorConstants().primaryColor
                    : Colors.grey[400],
                size: 22,
              ),
              splashRadius: 20,
            ),
        ],
      ),
    );
  }
}

class _CountrySelectorTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final List<Map<String, dynamic>> countriesList;
  final bool isEditing;
  final VoidCallback? onToggle;

  const _CountrySelectorTile({
    required this.label,
    required this.icon,
    required this.controller,
    required this.countriesList,
    this.isEditing = true,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ColorConstants().primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 22, color: ColorConstants().primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[500]),
                ),
                const SizedBox(height: 4),
                isEditing
                    ? DropdownButtonFormField<String>(
                        value: controller.text.isNotEmpty ? controller.text : null,
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                          border: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xFF1DBAB5)),
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xFF1DBAB5)),
                          ),
                        ),
                        hint: const Text("Select country"),
                        isExpanded: true,
                        items: countriesList.map((country) {
                          return DropdownMenuItem<String>(
                            value: country['name'] as String,
                            child: Text(
                              country['name'] as String,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            controller.text = value;
                          }
                        },
                      )
                    : Text(
                        controller.text.isNotEmpty
                            ? controller.text
                            : "Not set",
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87),
                      ),
              ],
            ),
          ),
          IconButton(
            onPressed: onToggle,
            icon: Icon(
              isEditing
                  ? Icons.check_circle
                  : Icons.mode_edit_outline_outlined,
              color: isEditing
                  ? ColorConstants().primaryColor
                  : Colors.grey[400],
              size: 22,
            ),
            splashRadius: 20,
          ),
        ],
      ),
    );
  }
}
