import 'package:canbridge_seller_clean/src/core/questions.dart';
import 'package:canbridge_seller_clean/src/data/models/user_model.dart';
import 'package:canbridge_seller_clean/src/data/repository/api_repository.dart';
import 'package:canbridge_seller_clean/src/data/repository_impl/api_repository_impl.dart';
import 'package:canbridge_seller_clean/src/domain/services_impl/gig_services_impl.dart';
import 'package:canbridge_seller_clean/src/presentation/controllers/user_controller.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/create_gig/widgets/create_sub_service.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/profile/profile.dart';
import 'package:get_it/get_it.dart';

import '/main.dart';
import '/src/presentation/screens/home/widgets/gig.dart';
import '/src/presentation/widgets/cover.dart';
import '/src/presentation/widgets/heading.dart';
import '/src/presentation/widgets/text_button.dart';
import '/src/presentation/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/color_constants.dart';
import '../../widgets/drawer/drawer.dart';
import '../../widgets/overlay_loading.dart';
import '../create_gig/create_gig.dart';
import 'package:dio/dio.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  static const routeName = "/Home-Screen";

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GigServicesImpl gigServices =
      GigServicesImpl(apiRepository: ApiRepositoryImpl());

  String tab = "Home";
  bool isLoading = false;
  // Simple defaults for selectable lists (used by welcome/profile flow)
  final List<dynamic> countriesList = [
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
  ];
  final List<dynamic> languagesList = [
    {'id': 1, 'name': 'English'},
    {'id': 2, 'name': 'Spanish'},
    {'id': 3, 'name': 'French'},
    {'id': 4, 'name': 'German'},
    {'id': 5, 'name': 'Italian'},
    {'id': 6, 'name': 'Portuguese'},
    {'id': 7, 'name': 'Russian'},
    {'id': 8, 'name': 'Arabic'},
    {'id': 9, 'name': 'Chinese'},
    {'id': 10, 'name': 'Japanese'},
  ];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await fetchGigs(); // Load gigs when screen initializes
    await _ensureProfileComplete();
  }

  Future<void> _ensureProfileComplete() async {
    final prefs = await SharedPreferences.getInstance();
    final country = prefs.getString('country_origin') ?? '';
    final languages = prefs.getString('languages') ?? '';
   /* if (country.trim().isEmpty || languages.trim().isEmpty) {
      // delay to allow build to complete
    //  WidgetsBinding.instance.addPostFrameCallback((_) => _showWelcomeDialog());
    } else {*/
      fetchProfileData();
    //}
  }

  Future<void> fetchGigs() async {
    setState(() {
      isLoading = true;
    });
    try {
      await gigServices.getGigs();
      await gigServices.getGigCategories();
    } catch (e) {
      // Handle error if necessary
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  double calculateDistanceKm(
      double lat1, double lon1, double lat2, double lon2) {
    const double R = 6371; // Earth's radius in km
    final double dLat = _deg2rad(lat2 - lat1);
    final double dLon = _deg2rad(lon2 - lon1);
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _deg2rad(double deg) => deg * (pi / 180);

  updateTab(String newTab) {
    setState(() {
      tab = newTab;
    });
  }

  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6.0),
        child: Text(text,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      );

  void _showWelcomeDialog() {
    final tempPickupController = TextEditingController();
    final tempCityController = TextEditingController();
    final tempCountryController = TextEditingController();
    final tempLanguageController = TextEditingController();
    final tempPersonsController = TextEditingController();

    double? pickupLat;
    double? pickupLng;
    double? cityLat;
    double? cityLng;

    List<int> tempLanguageIds = [];
    List<String> tempLanguageNames = [];
    List<int> tempCategoryIds = [];

    List<int> tempCountryIds = [];
    List<String> tempCountryNames = [];

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Welcome Dialog",
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return StatefulBuilder(
          builder: (context, setState) {
            return GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Center(
                child: Material(
                  color: Colors.transparent,
                  child: AnimatedPadding(
                    duration: const Duration(milliseconds: 200),
                    padding: MediaQuery.of(context).viewInsets,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "Complete Your Information",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Please complete all fields before continuing.",
                              style: TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 16),

                            /// COUNTRY
                            _buildLabel("Country of origin"),
                            GestureDetector(
                              onTap: () => _showSelectableBottomSheet(
                                context,
                                countriesList,
                                "Select Country",
                                tempCountryIds,
                                tempCountryNames,
                                tempCountryController,
                                singleSelection: true,
                              ),
                              child: TextFieldWidget(
                                maxLines: 1,
                                textFieldWidth:
                                    MediaQuery.of(context).size.width,
                                validationFunction: (value) {},
                                hintText: "Select country",
                                controller: tempCountryController,
                                isEnabled: false,
                                showIcon: true,
                                icon: Icon(Icons.flag_outlined,
                                    color: ColorConstants().primaryColor),
                                borderCircular: 10,
                                filledColor: Colors.white,
                                isPassword: false,
                                textInputType: TextInputType.text,
                                onValueChange: (_) {},
                              ),
                            ),

                            const SizedBox(height: 16),

                            /// LANGUAGES
                            _buildLabel("Languages"),
                            GestureDetector(
                              onTap: () => _showSelectableBottomSheet(
                                context,
                                languagesList,
                                "Select Languages",
                                tempLanguageIds,
                                tempLanguageNames,
                                tempLanguageController,
                                singleSelection: false,
                              ),
                              child: TextFieldWidget(
                                maxLines: 1,
                                textFieldWidth:
                                    MediaQuery.of(context).size.width,
                                validationFunction: (value) {},
                                hintText: "Select languages",
                                controller: tempLanguageController,
                                isEnabled: false,
                                showIcon: true,
                                icon: Icon(Icons.language,
                                    color: ColorConstants().primaryColor),
                                borderCircular: 10,
                                filledColor: Colors.white,
                                isPassword: false,
                                textInputType: TextInputType.text,
                                onValueChange: (_) {},
                              ),
                            ),

                            const SizedBox(height: 16),

                            /// ACTIONS
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    fetchProfileData();
                                  },
                                  child: const Text("Cancel"),
                                ),
                                const SizedBox(width: 12),
                                TextButton(
                                  onPressed: () async {
                                    final prefs =
                                        await SharedPreferences.getInstance();

                                    // Save only country and languages
                                    await prefs.setString('country_origin',
                                        tempCountryController.text);
                                    await prefs.setString('languages',
                                        tempLanguageController.text);

                                    // Call preferences API
                                    try {
                                      final dio = Dio();
                                      final token = prefs.getString('token') ??
                                          constants.token;
                                      final url =
                                          'https://canbridge.devarch-digital.com/api/provider/user/preferences';

                                      final rawLangs = tempLanguageController
                                          .text
                                          .split(',')
                                          .map((s) => s.trim())
                                          .where((s) => s.isNotEmpty)
                                          .toList();

                                      final payload = {
                                        'country_of_origin':
                                            tempCountryController.text,
                                        'preferred_languages':
                                            rawLangs.isNotEmpty
                                                ? rawLangs
                                                : [tempLanguageController.text],
                                      };
                                      print(payload);
                                      final resp = await dio.put(
                                        url,
                                        data: payload,
                                        options: Options(
                                          headers: {
                                            'Authorization': 'Bearer $token',
                                            'Accept': 'application/json',
                                            'Content-Type':
                                                'application/json', // ensure JSON
                                          },
                                        ),
                                      );

                                      if (resp.statusCode == 200 ||
                                          resp.statusCode == 201) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content:
                                                  Text('Preferences saved')),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Failed to save preferences')),
                                        );
                                      }
                                      print(
                                          'Server response: ${resp.statusCode} - ${resp.data}');
                                    } on DioError catch (e) {
                                      // Dio-specific error
                                      if (e.response != null) {
                                        // Server responded with an error (like 400/500)
                                        print(
                                            'DioError response: ${e.response?.statusCode} - ${e.response?.data}');
                                      } else {
                                        // No response (network error, timeout, etc.)
                                        print(
                                            'DioError (no response): ${e.message}');
                                      }
                                    } catch (e) {
                                      // Any other unexpected error
                                      print('Unexpected error: $e');
                                    }

                                    Navigator.of(context).pop();
                                    fetchProfileData();
                                  },
                                  style: TextButton.styleFrom(
                                    backgroundColor:
                                        ColorConstants().primaryColor,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text("Save"),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showMissingDocumentsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: const [
              Icon(
                Icons.info_outline,
                color: Colors.blueAccent,
                size: 28,
              ),
              SizedBox(width: 10),
              Text("Profile incomplete"),
            ],
          ),
          content: const Text(
            "We couldn’t find any documents on your profile.\n\n"
            "To continue and create a package, please complete your profile first.",
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // close the dialog first

                // Push ProfileScreen and call _init() only after it returns
                Navigator.of(context)
                    .push(
                  MaterialPageRoute(
                    builder: (_) => const ProfileScreen(),
                  ),
                )
                    .then((_) {
                  _init(); // ✅ runs after ProfileScreen is popped
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text("Go to profile"),
            ),
          ],
        );
      },
    );
  }
bool documentgot = false;
  bool _hasNoDocuments() {
    final docs = _user?.documents;
    return docs == null ||
        (docs.id == null && docs.cv == null && docs.certificate == null);
  }

  final UserController _userController = GetIt.I<UserController>();
  UserModel? _user;

  Future<void> fetchProfileData() async {
    final TextEditingController nameController = TextEditingController();

    try {
      setState(() => isLoading = true);
      await _userController.setUserProfile();

      setState(() {
        _user = _userController.user;

        if (_user != null) {
          nameController.text = _user!.firstName ?? "";
        }

        isLoading = false;
      });

      // ✅ Redirect automatically if no documents
      if (_hasNoDocuments()) {
        _showMissingDocumentsDialog();
      }else{documentgot = true;}
    } catch (e) {
      print("fetchProfileData error: $e");
      setState(() => isLoading = false);
    }
  }

  void _showSelectableBottomSheet(
    BuildContext context,
    List<dynamic> items,
    String title,
    List<int> selectedIds,
    List<String> selectedNames,
    TextEditingController controller, {
    bool singleSelection = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.5,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: items.map((item) {
                            int itemId = 0;
                            String itemName = item?.toString() ?? '';

                            if (item is String) {
                              itemId = item.hashCode;
                              itemName = item;
                            } else if (item is int) {
                              itemId = item;
                              itemName = item.toString();
                            } else if (item is Map) {
                              final rawId = item['id'] ?? item['value'];
                              if (rawId is int) {
                                itemId = rawId;
                              } else if (rawId != null) {
                                itemId = int.tryParse(rawId.toString()) ?? 0;
                              }
                              itemName = (item['name'] ??
                                      item['label'] ??
                                      item['text'] ??
                                      item['value'] ??
                                      '')
                                  .toString();
                            } else {
                              try {
                                final dyn = item as dynamic;
                                final rawId = dyn.id ?? dyn.value;
                                itemId = rawId is int
                                    ? rawId
                                    : int.tryParse((rawId ?? '').toString()) ??
                                        0;
                                itemName = (dyn.name ??
                                        dyn.label ??
                                        dyn.text ??
                                        dyn.value ??
                                        '')
                                    .toString();
                              } catch (_) {
                                itemId = 0;
                                itemName = item?.toString() ?? '';
                              }
                            }

                            final isSelected = selectedIds.contains(itemId);

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (singleSelection) {
                                    selectedIds.clear();
                                    selectedNames.clear();
                                  }
                                  if (isSelected) {
                                    selectedIds.remove(itemId);
                                    selectedNames.remove(itemName);
                                  } else {
                                    selectedIds.add(itemId);
                                    selectedNames.add(itemName);
                                  }
                                  controller.text = selectedNames
                                      .join(singleSelection ? "" : ", ");
                                });
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(itemName,
                                        style: TextStyle(
                                            fontSize: constants
                                                .responsiveFontSize15)),
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSelected
                                            ? ColorConstants()
                                                .primaryColor
                                                .withOpacity(0.2)
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: isSelected
                                              ? ColorConstants().primaryColor
                                              : Colors.grey.shade400,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Icon(Icons.check,
                                              size: 16,
                                              color:
                                                  ColorConstants().primaryColor)
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButtonWidget(
                      buttonWidth: MediaQuery.of(context).size.width,
                      function: () async {
                        controller.text =
                            selectedNames.join(singleSelection ? "" : ", ");
                        // Persist selection for country or languages
                        final prefs = await SharedPreferences.getInstance();
                        final lowerTitle = title.toLowerCase();
                        if (lowerTitle.contains('country')) {
                          await prefs.setString(
                              'country_origin', controller.text);
                          await prefs.setStringList('country_ids',
                              selectedIds.map((e) => e.toString()).toList());
                        }
                        if (lowerTitle.contains('language')) {
                          await prefs.setString('languages', controller.text);
                          await prefs.setStringList('language_ids',
                              selectedIds.map((e) => e.toString()).toList());
                        }
                        Navigator.pop(context);
                      },
                      text: 'Confirm',
                      fontSize: 20,
                      padding: constants.responsivePadding15,
                      hasShadow: false,
                      isFilled: true,
                      buttonColor: ColorConstants().primaryColor,
                    ),
                  ],
                ),
              ));
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      backgroundColor: ColorConstants().screenColor,
      body: OverlayLoadingWidget(
        child: CoverWidget(
          child: RefreshIndicator(
            onRefresh: fetchGigs, // Pull to refresh feature
            child: isLoading
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 200),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Container(
                      margin: EdgeInsets.all(constants.responsivePadding20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () {
                                  _scaffoldKey.currentState?.openDrawer();
                                },
                                child: SvgPicture.asset(
                                    "assets/svgs/menu_icon.svg"),
                              ),
                              HeadingWidget(
                                title: "My Services",
                                color: ColorConstants().secondaryColor,
                              ),
                              QuestionMarkFAB(),
                            ],
                          ),
                          const SizedBox(height: 20),
                          constants.gigs.isEmpty
                              ? Container(
                                  height:
                                      MediaQuery.of(context).size.height * 0.7,
                                  alignment: Alignment.center,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        "assets/images/no data.png",
                                        width: 150,
                                      ),
                                      const SizedBox(height: 20),
                                      Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Text(
                                          "No service packages available.",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  children: List.generate(constants.gigs.length,
                                      (index) {
                                    return GigWidget(
                                      updategigs: fetchGigs,
                                      gigDetails: constants.gigs[index],
                                    );
                                  }),
                                ),
                          SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 300),
          child: OutlinedButton(
            onPressed: () {if(documentgot)
             { Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => CreateGigScreen(
                    updategigs: () {
                      fetchGigs();
                    },
                    maindata: null,
                  ),
                ),
              );}
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: BorderSide(color: Colors.blue, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Add new',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: 10),
                Icon(Icons.add, color: Colors.blue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
