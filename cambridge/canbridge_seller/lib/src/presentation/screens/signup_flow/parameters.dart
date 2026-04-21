import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:canbridge_seller_clean/src/core/translations.dart';
import 'package:canbridge_seller_clean/src/data/models/user_model.dart';
import 'package:canbridge_seller_clean/src/presentation/controllers/user_controller.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/login/login.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/payout/payout_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/profile/profile.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/languages/languages_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/permissions/permissions_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/theme/theme_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/settings/security_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/settings/report_problem_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/settings/support_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/settings/faq_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/settings/lets_connect_screen.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/appbatcustom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:canbridge_seller_clean/src/presentation/provider/screen_provider.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool editName = false;
  bool editlastName = false;

  String _tr(String key) {
    final lang = ref.watch(languageNotifierProvider);
    return AppTranslations.get(key, lang);
  }
  bool editEmail = false;
  bool editPhoneNumber = false;
  bool editLocation = false;
  String latitude = "";
  String lontitude = "";
  final TextEditingController nameController =
      TextEditingController(text: "Sid");
  final TextEditingController lastnameController =
      TextEditingController(text: "Sid");
  final TextEditingController emailController =
      TextEditingController(text: "zaidahmed@gmail.com");
  final TextEditingController phoneNumberController =
      TextEditingController(text: "123123123123");
  List<TextEditingController> languageControllers = [TextEditingController()];
  final TextEditingController locationController =
      TextEditingController(text: "morroco tanger");
  final UserController _userController = GetIt.I<UserController>();
  UserModel? _user;
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    fetchProfileData();
    fetchProfileDataNew();
  }

  Future<void> fetchProfileData() async {
    try {
      setState(() {
        isLoading = true;
      });
      await _userController.setUserProfile();
      print("+++++++++++++++++++++++++++++++++");
      setState(() {
        _user = _userController.user;
        if (_user != null) {
          print("1");

          nameController.text = "${_userController.user!.firstName!}";
          print("2");
          lastnameController.text = "${_userController.user!.lastName!}";
          emailController.text = _userController.user!.email!;
          print("3");

          phoneNumberController.text = _userController.user!.phoneNumber!;
          print("4");

          locationController.text = _userController.user?.location ?? "";
          print("5");
          latitude = _userController.user?.Latitude ?? "";
          lontitude = _userController.user?.lontitude ?? "";

          languageControllers.clear();
          print("////////////////////////////");
          print(_userController.user!.languages);
          if (_userController.user!.languages != null) {
            for (String language in _userController.user!.languages!) {
              languageControllers.add(TextEditingController(
                text: language[0].toUpperCase() + language.substring(1),
              ));
            }
          }
        }
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchProfileDataNew() async {
    try {
      setState(() => isLoading = true);

      final dio = Dio();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await dio.get(
        "https://canbridge.devarch-digital.com/api/provider/user",
        options: Options(
          headers: {"Authorization": "Bearer $token"},
        ),
      );

      print("===== API /provider/user RESPONSE =====");
      print(response.data);

      final data = response.data["data"];

      // -----------------------------
      // FILL TEXT FIELDS
      // -----------------------------

      // -----------------------------
      // LANGUAGES
      // -----------------------------
      languageControllers.clear();
      final langs = data["languages"];

      if (langs != null && langs is List && langs.isNotEmpty) {
        for (String lang in langs) {
          languageControllers.add(
            TextEditingController(
              text: lang[0].toUpperCase() + lang.substring(1),
            ),
          );
        }
      } else {
        languageControllers.add(TextEditingController());
      }

      // -----------------------------
      // DOCUMENTS (CV, ID, Certificate)
      // -----------------------------
      final docs = data["documents"] ?? {};
      setState(() {
        _user = UserModel.fromJson(data); // If your model exists
      });

      setState(() => isLoading = false);
    } catch (e) {
      print("FETCH PROFILE ERROR: $e");
      setState(() => isLoading = false);
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String tab = "Profile";

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5FB),
      appBar: CustomAppBar(
        title: "Settings",
      ),
      body: isLoading || _user == null
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Profile Card
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _navigateTo(context, ProfileScreen()),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 16,
                            ),
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.grey.shade300,
                              child: ClipOval(
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: _user!.profilePicture == null || _user!.profilePicture!.isEmpty
                                      ? Image.network(
                                          'https://ui-avatars.com/api/?name=${Uri.encodeComponent('${_user!.firstName ?? ''} ${_user!.lastName ?? ''}'.trim().isEmpty ? 'User' : '${_user!.firstName ?? ''} ${_user!.lastName ?? ''}'.trim())}&background=random&color=fff&size=120',
                                          fit: BoxFit.cover,
                                        )
                                      : Image.network(_user!.profilePicture!,
                                          fit: BoxFit.cover),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Name + arrow
                            Expanded(
                              child: Text(
                                nameController.text,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 16),
                            const SizedBox(width: 16),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  // First Group
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      children: [
                        _buildSettingsTile(context, Icons.language, 'Language',
                            const LanguagesScreen()),
                        _buildDivider(),
                        _buildSettingsTile(context, Icons.lock_outline,
                            'Permissions', const PermissionsScreen()),
                        _buildDivider(),
                        _buildSettingsTile(context, Icons.brightness_6_outlined,
                            'Light/Dark Mode', const ThemeScreen()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Second Group
                  Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      children: [
                        _buildSettingsTile(context, Icons.security,
                            'Security and Confidentiality', const SecurityScreen()),
                        _buildDivider(),
                        _buildSettingsTile(context, Icons.flag_outlined,
                            'Report a problem', const ReportProblemScreen()),
                        _buildDivider(),
                        _buildSettingsTile(
                          context,
                          Icons.account_balance_wallet_outlined,
                          'Payout',
                          const PayoutScreen(),
                        ),
                        _buildDivider(),
                        _buildSettingsTile(context, Icons.headset_mic_outlined,
                            'Support', const SupportScreen()),
                        _buildDivider(),
                        _buildSettingsTile(
                            context,
                            Icons.question_answer_outlined,
                            'FAQ',
                            const FaqScreen()),
                        _buildDivider(),
                        _buildSettingsTile(
                            context,
                            Icons.connect_without_contact_outlined,
                            "Let's connect",
                            const LetsConnectScreen()),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.clear();

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => LoginScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color.fromARGB(255, 192, 39, 28),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                          side: const BorderSide(
                            color:
                                Color.fromARGB(255, 192, 39, 28), // Red border
                            width: 2, // Border thickness
                          ),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text('Sign out'),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // ⚠️ Add confirmation dialog before actual delete
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Delete Account"),
                            content: const Text(
                                "Are you sure you want to delete your account? This action cannot be undone."),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text("Cancel"),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () {
                                  // Perform delete account action
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => LoginScreen()),
                                  );
                                },
                                child: const Text("Delete"),
                              ),
                            ],
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          'Delete Account',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSettingsTile(
      BuildContext context, IconData icon, String title, Widget page) {
    return GestureDetector(
      onTap: () => _navigateTo(context, page),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.only(left: 8, top: 6, bottom: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.black87),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 16, color: Colors.black87),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.only(left: 70),
      child: Divider(
        height: 1,
        color: ColorConstants().borderColor,
      ),
    );
  }
}

class DummyPage extends StatelessWidget {
  final String title;

  const DummyPage({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text('This is the $title page'),
      ),
    );
  }
}
