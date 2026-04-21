import 'dart:convert';
import 'dart:developer';

import 'package:canbridge_seller_clean/src/core/constants.dart';
import 'package:canbridge_seller_clean/src/core/questions.dart';
import 'package:canbridge_seller_clean/src/data/models/gig_model.dart';
import 'package:canbridge_seller_clean/src/data/models/sub_service_model.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/create_gig/widgets/edit_subservice.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants.dart';
import '/src/presentation/controllers/gig_controller.dart';
import '/src/presentation/screens/create_gig/widgets/create_sub_service.dart';
import '/src/presentation/widgets/cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../provider/screen_provider.dart';
import '../../widgets/card.dart';
import '../../widgets/heading.dart';
import '../../widgets/icon_button.dart';
import '../../widgets/overlay_loading.dart';
import '../../widgets/text_button.dart';
import '../../widgets/text_field.dart';
import 'package:dio/dio.dart';

class CreateGigScreen extends StatefulWidget {
  CreateGigScreen({
    super.key,
    required this.maindata,
    required this.updategigs,
  });
  GigModel? maindata;
  final Function updategigs;

  static const routeName = "/Create-Gig-Screen";

  @override
  State<CreateGigScreen> createState() => _CreateGigScreenState();
}

class _CreateGigScreenState extends State<CreateGigScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _init = true;
  List subServices = [];
  List<ServiceModelbeta> subServicestosend = [];
  String? gigId;
  int activeStep = 0;
  int? packageId;
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController thirdcontroller =
      TextEditingController(text: "wa shaybi");
  final GigController _gigController = GetIt.I<GigController>();
  Future<GigModel?> fetchGigPackage(int packageId) async {
    final Dio dio = Dio();
    final String url =
        'https://canbridge.devarch-digital.com/api/provider/packages/$packageId';

    try {
      // Set Authorization header
      final Map<String, String> headers = {
        'Authorization':
            'Bearer ${constants.token}', // Make sure `constants.token` is defined
        'Accept': 'application/json',
      };

      final response = await dio.get(
        url,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data['data']; // extract "data" object
        final GigModel gig = GigModel.fromJson(data);
        return gig;
      } else {
        print('❌ Failed to fetch data. Status Code: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Error fetching gig package: $e');
      return null;
    }
  }

  GigModel? gigDetails;
  bool isLoading = false;

  Future<void> loadGig() async {
    setState(() => isLoading = true);
    gigDetails = await fetchGigPackage(packageId ?? 0);
    widget.maindata = gigDetails;
    subServicestosend = gigDetails!.services;
    setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();

    if (widget.maindata != null) {
      GigModel data = widget.maindata!;

      // Set top-level fields
      titleController.text = data.title;
      descriptionController.text = data.description;
      gigId = data.id.toString();

      /*   subServices = data.services.map((service) {
        print(service.id);
        return {
          "id": service.id,
          "title": TextEditingController(text: service.title),
          "description": TextEditingController(text: service.description),
          "price": TextEditingController(text: service.price),
          "category_id":
              TextEditingController(text: service.category.id!.toString()),
        };
      }).toList();*/

      // store as original model if needed for sending later
    }
  }

  Future<int?> submitPackage({
    required String title,
    required String description,
    required String providerSection,
  }) async {
    print("============================================");
    print("🚀 SUBMIT PACKAGE — START");
    print("============================================");

    const String url = "https://canbridge.devarch-digital.com/api/provider/packages";
    final String token = 'Bearer ${constants.token}';

    print("🔗 Endpoint URL:");
    print("   $url");

    print("🔑 Authorization Token:");
    print("   $token");

    print("📦 Payload Fields:");
    print("   • title            = '$title'");
    print("   • description      = '$description'");
    print("   • provider_section = '$providerSection'");

    final uri = Uri.parse(url);
    print("🌐 Parsed URI: $uri");

    print("🛠 Creating MultipartRequest...");
    var request = http.MultipartRequest('POST', uri);

    print("🧾 Setting headers...");
    request.headers['Authorization'] = token;

    print("🧩 Adding form fields...");
    request.fields['title'] = title;
    request.fields['description'] = description;
    //request.fields['provider_section'] = providerSection;

    print("📨 Final Request Details:");
    print("   • Method  : ${request.method}");
    print("   • URL     : ${request.url}");
    print("   • Headers : ${request.headers}");
    print("   • Fields  : ${request.fields}");

    try {
      print("⏳ Sending request...");
      final response = await request.send();

      print("📥 Response received!");
      print("   • Status Code: ${response.statusCode}");
      print("   • Reason     : ${response.reasonPhrase}");

      print("📖 Reading response body...");
      final responseBody = await response.stream.bytesToString();

      print("📄 Raw Response Body:");
      print(responseBody);

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ SUCCESS — Package created");

        print("🧠 Decoding JSON...");
        final decoded = jsonDecode(responseBody);

        print("📦 Decoded JSON:");
        print(decoded);

        final int packageId = decoded['package'];

        print("🎯 Extracted Package ID:");
        print("   👉 $packageId");

        print("============================================");
        print("🎉 SUBMIT PACKAGE — SUCCESS");
        print("============================================");

        return packageId;
      } else {
        print("❌ FAILED — Non-success status code");
        print("   • Status Code: ${response.statusCode}");
        print("   • Response Body:");
        print(responseBody);
      }
    } catch (e, stack) {
      print("🚨 EXCEPTION OCCURRED DURING PACKAGE SUBMISSION");
      print("   • Exception: $e");
      print("   • Stacktrace:");
      print(stack.toString());
    }

    print("============================================");
    print("🏁 SUBMIT PACKAGE — END (FAILED)");
    print("============================================");

    return null; // return null if failed
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0, // Remove shadow
          child: Center(
            child: BeautifulLoader(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: isKeyboardVisible
          ? null // hide button when keyboard is open
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (activeStep != 3)
                  Container(
                    height: 60,
                    child: Consumer(builder: (context, ref, child) {
                      return TextButtonWidget(
                        borderCircular: 40,
                        buttonWidth: MediaQuery.of(context).size.width * 0.9,
                        function: () async {
                          try {
                            _showLoadingDialog(); // ✅ Show loader immediately

                            if (gigId == null && activeStep != 0) {
                              Navigator.pop(context); // Close loader
                              Navigator.pop(context); // Pop main context
                              widget.updategigs();
                            } else if (activeStep == 0) {
                              final title = titleController.text.trim();
                              final description =
                                  descriptionController.text.trim();
                              final section = thirdcontroller.text.trim();

                              if (title.isNotEmpty && description.isNotEmpty) {
                                packageId = await submitPackage(
                                  title: title,
                                  description: description,
                                  providerSection: section,
                                );

                                if (packageId != null) {
                                  print('Stored package ID: $packageId');
                                  await loadGig();

                                  // ✅ Dismiss loader before updating UI

                                  setState(() {
                                    activeStep++;
                                  });
                                } else {
                                  toastWidget(
                                      message:
                                          "An error occurred while saving.",
                                      isError: true);
                                }
                              } else {
                                // ❌ Validation error
                                if (Navigator.canPop(context))
                                  Navigator.pop(context);
                                toastWidget(
                                    message:
                                        "Please fill in the title and description.",
                                    isError: true);
                                print("Please fill title and description");
                              }
                            }
                          } catch (e) {
                            // ❌ On exception
                            if (Navigator.canPop(context))
                              Navigator.pop(context);
                            toastWidget(message: "Error: $e", isError: true);
                            print("Error: $e");
                          } finally {
                            // ✅ Ensure loader dismissed even if something unexpected happens
                            if (Navigator.canPop(context))
                              Navigator.pop(context);
                          }
                        },
                        text: activeStep == 0
                            ? "Next"
                            : (gigId != null ? "Update" : 'Save'),
                        fontSize: constants.responsiveFontSize20,
                        padding: constants.responsivePadding15,
                        hasShadow: true,
                        isFilled: true,
                        buttonColor: ColorConstants().primaryColor,
                      );
                    }),
                  )
              ],
            ),
      backgroundColor: ColorConstants().screenColor,
      body: OverlayLoadingWidget(
        child: CoverWidget(
            child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.all(constants.responsivePadding20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        if (activeStep != 0) {
                          setState(() {
                            activeStep--;
                            return;
                          });
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      child: Icon(
                        Icons.arrow_back,
                        color: ColorConstants().secondaryColor,
                        // ),
                      ),
                    ),
                    HeadingWidget(
                      title:
                          gigId == null ? 'Package creation' : "Update package",
                      color: ColorConstants().secondaryColor,
                    ),
                    SizedBox(
                      width: 30,
                    ),
                    // QuestionMarkFAB(),
                  ],
                ),
              ),
              Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /*  if (activeStep == 0)
                      HeadingWidget(
                          title: "Service Package",
                          color: ColorConstants().primaryColor),*/
                    if (activeStep == 0)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 16, left: 16, bottom: 8),
                              child: Text(
                                "Services package title",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              )),
                          TextFieldWidget(
                            hintText: "Service Package Title",
                            controller: titleController,
                            isPassword: false,
                            validationFunction: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Service Package Title is required';
                              }
                              return null;
                            },
                            textInputType: TextInputType.emailAddress,
                            textFieldWidth: MediaQuery.of(context).size.width,
                            onValueChange: (value) {},
                            maxLines: 1,
                            borderCircular: 10,
                            icon: Icon(
                              Icons.title,
                              color: ColorConstants().primaryColor,
                            ),
                            showIcon: false,
                            isEnabled: true,
                            filledColor: ColorConstants().screenColor,
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 16, left: 16, bottom: 8),
                              child: Text(
                                "Services package description",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              )),
                          TextFieldWidget(
                            hintText:
                                "This package is perfectly for all people whoare coming to Canada for the first time andwant to get the best onboarding",
                            controller: descriptionController,
                            isPassword: false,
                            validationFunction: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Description is required';
                              }
                              return null;
                            },
                            textInputType: TextInputType.text,
                            textFieldWidth: MediaQuery.of(context).size.width,
                            onValueChange: (value) {},
                            maxLines: 3,
                            borderCircular: 10,
                            icon: Icon(
                              Icons.description,
                              color: ColorConstants().primaryColor,
                            ),
                            showIcon: false,
                            isEnabled: true,
                            filledColor: ColorConstants().screenColor,
                          ),
                          /*const SizedBox(
                            height: 10,
                          ),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 16, left: 16, bottom: 8),
                              child: Text(
                                "Tell others about yourself",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              )),
                          TextFieldWidget(
                            hintText:
                                "Hi! I'm Badr, a student living in Canada. I'm here to help you settle in smoothly",
                            controller: thirdcontroller,
                            isPassword: false,
                            validationFunction: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Description is required';
                              }
                              return null;
                            },
                            textInputType: TextInputType.text,
                            textFieldWidth: MediaQuery.of(context).size.width,
                            onValueChange: (value) {},
                            maxLines: 2,
                            borderCircular: 10,
                            icon: Icon(
                              Icons.description,
                              color: ColorConstants().primaryColor,
                            ),
                            showIcon: false,
                            isEnabled: true,
                            filledColor: ColorConstants().screenColor,
                          ),*/
                        ],
                      ),
                    if (activeStep == 1)
                      Container(
                        margin: EdgeInsets.only(
                            top: constants.responsivePadding20,
                            right: constants.responsivePadding20,
                            bottom: constants.responsivePadding20),
                        child: Row(
                          children: [
                            HeadingWidget(
                                title: "",
                                color: ColorConstants().primaryColor),
                            const Spacer(),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 300),
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    subServices.add({
                                      "title": TextEditingController(),
                                      "description": TextEditingController(),
                                      "price": TextEditingController(),
                                      "category_id": TextEditingController(),
                                      // "location": TextEditingController(),
                                      "milestones": [
                                        {
                                          "title": TextEditingController(),
                                          "description":
                                              TextEditingController(),
                                        }
                                      ]
                                    });
                                  });
                                  navigatorKey.currentState?.push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CreateSubServiceWidget(
                                        services:
                                            widget.maindata?.services ?? [],
                                        packageId: packageId ?? 0,
                                        rebuild: (packageId) {
                                          loadGig();
                                        },
                                        // data: subServices.last,
                                      ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  backgroundColor:
                                      Colors.white, // White background
                                  side: BorderSide(
                                      color: Colors.blue, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 6, horizontal: 12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Add new service',
                                      style: TextStyle(
                                        color: Colors.blue,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Icon(Icons.add,
                                        color:
                                            Colors.blue), // Icon on the right
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (activeStep == 1) ...[
                      if (subServicestosend.isNotEmpty)
                        for (int index = 0;
                            index < subServicestosend.length;
                            index++)
                          CartItem(
                            rebuild: loadGig,
                            packageId: packageId ?? 0,
                            services: subServicestosend,
                            data: subServicestosend[index],
                          )
                      else
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 100, 20, 0),
                          child: Center(
                            child: Text(
                              "No services found.\nPlease create services for your package to continue.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ),
                    ]
                  ],
                ),
              ),
              const SizedBox(
                height: 60,
              ),
            ],
          ),
        )),
      ),
    );
  }

  dynamic toText(dynamic value) {
    if (value is TextEditingController) {
      return value.text;
    }
    return value?.toString() ?? ""; // Convert null or other types to a string
  }
}

class CartItem extends StatefulWidget {
  final Function() rebuild;
  final ServiceModelbeta data;
  final List<ServiceModelbeta> services;
  final int packageId;
  const CartItem({
    Key? key,
    required this.data,
    required this.rebuild,
    required this.services,
    required this.packageId,
  }) : super(key: key);

  @override
  _CartItemState createState() => _CartItemState();
}

class _CartItemState extends State<CartItem> {
  late ServiceModelbeta itemData;
  bool isExpanded = false;

  @override
  void initState() {
    super.initState();
    itemData = widget.data;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: ColorConstants().borderColor,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
            child: Row(
  crossAxisAlignment: CrossAxisAlignment.center,
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Row(
      children: [
        Image.asset(
          getIconForService(itemData.category?.name ?? ""),
          width: 22,
          height: 22,
          color: ColorConstants().primaryColor,
        ),
        const SizedBox(width: 12),
      ],
    ),

    Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
         getDisplayName(itemData.title ?? ""),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
    ),

    IconButton(
      icon: const Icon(Icons.edit, color: Colors.blue),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditSubServiceWidget(
              packageId: widget.packageId,
              services: widget.services,
              data: itemData,
              rebuild: (updatedData) {
                widget.rebuild();
              },
            ),
          ),
        );
      },
    ),
  ],
)
          ),
       
        ],
      ),
    );
  }
}

class UpdateGigScreen extends StatefulWidget {
  UpdateGigScreen(
      {super.key,
      required this.initialData,
      required this.onUpdate,
      this.activeStep = 0});
  int activeStep = 0;

  GigModel initialData;
  final Function() onUpdate;

  @override
  State<UpdateGigScreen> createState() => _UpdateGigScreenState();
}

class _UpdateGigScreenState extends State<UpdateGigScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController sectionController =
      TextEditingController(text: "wesh");

  late List<ServiceModelbeta> subServices;
  List subServicesdynamic = [];
  Future fetchGigPackage() async {
    print("============================================");
    print("🚀 FETCHING GIG PACKAGE");
    print("============================================");

    final Dio dio = Dio();
    final String url =
        'https://canbridge.devarch-digital.com/api/provider/packages/${widget.initialData.id}';

    print("🔗 Request URL: $url");

    try {
      // Print token
      print("🔑 Using Token: ${constants.token}");

      // Set Authorization header
      final Map<String, String> headers = {
        'Authorization': 'Bearer ${constants.token}',
        'Accept': 'application/json',
      };

      print("📨 Request Headers:");
      headers.forEach((k, v) => print("   • $k: $v"));

      print("🌐 Sending GET request...");

      final response = await dio.get(
        url,
        options: Options(headers: headers),
      );

      print("📥 Received Response:");
      print("   • Status Code: ${response.statusCode}");
      print("   • Raw Body: ${response.data}");

      if (response.statusCode == 200) {
        print("✅ Status 200 OK — Parsing data...");

        final data = response.data['data'];

        print("📦 Parsed data object: $data");

        print("🧠 Mapping JSON → GigModel...");
        final parsedModel = GigModel.fromJson(data);

        print("🎯 Parsed Title: ${parsedModel.title}");
        print("📝 Parsed Description: ${parsedModel.description}");
        print("📌 Parsed Provider Section: ${parsedModel.providerSection}");
        print("🧩 Parsed Services count: ${parsedModel.services.length}");
        print("🧩 Parsed Services: ${subServices[0].category?.name ?? ""}");

        print("🔄 Updating State...");
        setState(() {
          widget.initialData = parsedModel;
          titleController.text = parsedModel.title;
          descriptionController.text = parsedModel.description;
          sectionController.text = parsedModel.providerSection ?? '';
          subServices = parsedModel.services;
        });

        print("📌 Controllers updated:");
        print("   • titleController: ${titleController.text}");
        print("   • descriptionController: ${descriptionController.text}");
        print("   • sectionController: ${sectionController.text}");
        print("   • services loaded: ${subServices.length}");

        print("🎉 DONE FETCHING PACKAGE");
      } else {
        print("❌ Failed to fetch data. Status Code: ${response.statusCode}");
        print("❌ Response body: ${response.data}");
        return null;
      }
    } catch (e) {
      if (e is DioException) {
        print("============================================");
        print("🚨 SERVER REJECTED REQUEST (422)");
        print("============================================");

        print("📌 Status Code: ${e.response?.statusCode}");
        print("📦 SERVER RESPONSE BODY:");
        print(e.response?.data);

        print("📤 SENT DATA:");
        print(e.requestOptions.data);

        if (e.response?.data is Map) {
          final data = e.response!.data as Map;

          if (data['message'] != null) {
            print("💬 Server message: ${data['message']}");
          }

          if (data['errors'] != null) {
            print("🧾 Validation errors:");
            (data['errors'] as Map).forEach((key, value) {
              print("   • $key → $value");
            });
          }
        }

        print("============================================");
      } else {
        print("❌ Unknown error: $e");
      }

      return false;
    }

    print("============================================");
    print("🏁 END OF FETCH GIG PACKAGE");
    print("============================================");
  }

  int activeStep = 0;
  @override
  void initState() {
    super.initState();
    // Prefill controllers with passed data
    titleController.text = widget.initialData.title;
    descriptionController.text = widget.initialData.description;
    sectionController.text = widget.initialData.providerSection ?? '';
    subServices = widget.initialData.services;
    activeStep = widget.activeStep;
  }

  /// Function to print all gig data from the form
  void printGigData() {
    final updatedGig = GigModel(
      status: widget.initialData.status,
      provider: widget.initialData.provider,
      createdAt: widget.initialData.createdAt,
      id: widget.initialData.id,
      title: titleController.text,
      description: descriptionController.text,
      providerSection: sectionController.text,
      services: subServices,
    );

    log("Updated Gig Data: ${jsonEncode(updatedGig.toJson())}");
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: ColorConstants().screenColor,
      resizeToAvoidBottomInset: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: isKeyboardVisible
          ? null // hide button when keyboard is open
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                    height: 60,
                    child: Consumer(builder: (context, ref, child) {
                      return TextButtonWidget(
                        borderCircular: 40,
                        buttonWidth: MediaQuery.of(context).size.width * 0.9,
                        function: () async {
                          if (activeStep == 0) {
                            await updateGigTitleAndDescription();
                            setState(() => activeStep = 1);
                          } else {
                            widget.onUpdate();
                            await fetchGigPackage();
                            Navigator.pop(context);
                          }
                        },
                        text: activeStep == 0 ? "Next" : "Close",
                        fontSize: constants.responsiveFontSize20,
                        padding: constants.responsivePadding15,
                        hasShadow: true,
                        isFilled: true,
                        buttonColor: ColorConstants().primaryColor,
                      );
                    })),
              ],
            ),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar like first screen
            Container(
              margin: EdgeInsets.all(constants.responsivePadding20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, size: 24),
                  ),
                  HeadingWidget(
                    title: "Edit package",
                    color: ColorConstants().secondaryColor,
                  ),
                  SizedBox(
                    width: 30,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (activeStep == 0) ...[
                      Form(
                          key: _formKey,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextFieldWidget(
                                  controller: titleController,
                                  hintText: "Service Package Title",
                                  isPassword: false,
                                  validationFunction: (value) =>
                                      value!.isEmpty ? "Title required" : null,
                                  textInputType: TextInputType.emailAddress,
                                  textFieldWidth:
                                      MediaQuery.of(context).size.width,
                                  onValueChange: (value) {},
                                  maxLines: 1,
                                  borderCircular: 10,
                                  icon: Icon(
                                    Icons.title,
                                    color: ColorConstants().primaryColor,
                                  ),
                                  showIcon: false,
                                  isEnabled: true,
                                  filledColor: ColorConstants().screenColor,
                                ),
                                const SizedBox(height: 12),
                                TextFieldWidget(
                                  controller: descriptionController,
                                  hintText: "Package Description",
                                  isPassword: false,
                                  validationFunction: (value) => value!.isEmpty
                                      ? "Description required"
                                      : null,
                                  textInputType: TextInputType.text,
                                  maxLines: 3,
                                  textFieldWidth:
                                      MediaQuery.of(context).size.width,
                                  onValueChange: (value) {},
                                  borderCircular: 10,
                                  icon: Icon(
                                    Icons.description,
                                    color: ColorConstants().primaryColor,
                                  ),
                                  showIcon: false,
                                  isEnabled: true,
                                  filledColor: ColorConstants().screenColor,
                                ),
                                /* const SizedBox(height: 12),
                                TextFieldWidget(
                                  controller: sectionController,
                                  hintText: "Tell others about yourself",
                                  isPassword: false,
                                  validationFunction: (value) => value!.isEmpty
                                      ? "Section required"
                                      : null,
                                  textInputType: TextInputType.text,
                                  textFieldWidth:
                                      MediaQuery.of(context).size.width,
                                  onValueChange: (value) {},
                                  maxLines: 2,
                                  borderCircular: 10,
                                  icon: Icon(
                                    Icons.description,
                                    color: ColorConstants().primaryColor,
                                  ),
                                  showIcon: false,
                                  isEnabled: true,
                                  filledColor: ColorConstants().screenColor,
                                ),*/
                                const SizedBox(height: 20)
                              ])),
                      const SizedBox(height: 16),
                    ],
                    if (activeStep == 1) ...[
                      // Example service list placeholder
                      Row(children: [
                        const Text(
                          "Services",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Expanded(
                            // <-- Fix: gives bounded width
                            child: Container(
                          margin: EdgeInsets.only(
                              top: constants.responsivePadding20,
                              right: constants.responsivePadding20,
                              bottom: constants.responsivePadding20),
                          child: Row(
                            children: [
                              HeadingWidget(
                                  title: "",
                                  color: ColorConstants().primaryColor),
                              const Spacer(),
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 300),
                                child: OutlinedButton(
                                  onPressed: () {
                                    subServicesdynamic.add({
                                      "title": TextEditingController(),
                                      "description": TextEditingController(),
                                      "price": TextEditingController(),
                                      "category_id": TextEditingController(),
                                      // "location": TextEditingController(),
                                      "milestones": [
                                        {
                                          "title": TextEditingController(),
                                          "description":
                                              TextEditingController(),
                                        }
                                      ]
                                    });

                                    navigatorKey.currentState?.push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            CreateSubServiceWidget(
                                          services:
                                              widget.initialData.services ?? [],
                                          packageId: widget.initialData.id ?? 0,
                                          rebuild: (packageId) async {
                                            await fetchGigPackage();
                                            widget.onUpdate();
                                          },
                                          //  data: subServicesdynamic,
                                        ),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor:
                                        Colors.white, // White background
                                    side: BorderSide(
                                        color: Colors.blue, width: 1.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 6, horizontal: 12),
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
                                      Icon(Icons.add,
                                          color:
                                              Colors.blue), // Icon on the right
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ))
                      ]),
                      const SizedBox(height: 8),
                      for (int index = 0; index < subServices.length; index++)
                        CartItem(
                          rebuild: () async {
                            print("i m updating");
                            widget.onUpdate();
                            await fetchGigPackage();
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UpdateGigScreen(
                                  initialData: widget.initialData,
                                  activeStep: 1,
                                  onUpdate: () {
                                    // Handle updated gig here (maybe refresh the list)
                                    widget.onUpdate();
                                  },
                                ),
                              ),
                            );
                          },
                          packageId: widget.initialData.id,
                          services: subServices,
                          data: subServices[index],
                        ),
                      const SizedBox(height: 80), // Space for floating button
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> updateGigTitleAndDescription() async {
    print("============================================");
    print("✏️ UPDATE GIG — TITLE & DESCRIPTION");
    print("============================================");

    final String newTitle = titleController.text.trim();
    final String newDescription = descriptionController.text.trim();

    print("📝 Current form values:");
    print("   • New title       : '$newTitle'");
    print("   • New description : '$newDescription'");

    print("📦 Existing gig values:");
    print("   • Old title       : '${widget.initialData.title}'");
    print("   • Old description : '${widget.initialData.description}'");

    // 🔴 Validation
    if (newTitle.isEmpty) {
      print("❌ VALIDATION FAILED: Title is empty");
      toastWidget(message: "Title is required", isError: true);
      return false;
    }

    if (newDescription.isEmpty) {
      print("❌ VALIDATION FAILED: Description is empty");
      toastWidget(message: "Description is required", isError: true);
      return false;
    }

    // ⛔ No changes
    if (newTitle == widget.initialData.title &&
        newDescription == widget.initialData.description) {
      print("ℹ️ NO CHANGES DETECTED — Skipping API call");
      return true;
    }

    final String url =
        "https://canbridge.devarch-digital.com/api/provider/packages/${widget.initialData.id}";

    print("🔗 API URL:");
    print("   $url");

    print("🔑 Using token:");
    print("   ${constants.token}");

    final Dio dio = Dio();

    try {
      print("🧾 Preparing FormData...");
      final form = FormData.fromMap({
        "_method": "PUT",
        "title": newTitle,
        "description": newDescription,
      });

      print("📤 FormData fields:");
      form.fields.forEach((f) => print("   • ${f.key}: ${f.value}"));

      print("🌐 Sending POST request...");
      final response = await dio.post(
        url,
        data: form,
        options: Options(headers: {
          "Authorization": "Bearer ${constants.token}",
          "Accept": "application/json",
          "Content-Type": "multipart/form-data",
        }),
      );

      print("📥 Response received:");
      print("   • Status Code: ${response.statusCode}");
      print("   • Body: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ UPDATE SUCCESSFUL");

        print("🔄 Updating local widget.initialData...");

        print("🎉 Local state updated successfully");
        return true;
      } else {
        print("❌ UPDATE FAILED — Non-success status");
        toastWidget(message: "Failed to update package", isError: true);
        return false;
      }
    } catch (e) {
      if (e is DioException) {
        print("============================================");
        print("🚨 SERVER REJECTED REQUEST (422)");
        print("============================================");

        print("📌 Status Code: ${e.response?.statusCode}");
        print("📦 SERVER RESPONSE BODY:");
        print(e.response?.data);

        print("📤 SENT DATA:");
        print(e.requestOptions.data);

        if (e.response?.data is Map) {
          final data = e.response!.data as Map;

          if (data['message'] != null) {
            print("💬 Server message: ${data['message']}");
          }

          if (data['errors'] != null) {
            print("🧾 Validation errors:");
            (data['errors'] as Map).forEach((key, value) {
              print("   • $key → $value");
            });
          }
        }

        print("============================================");
      } else {
        print("❌ Unknown error: $e");
      }

      return false;
    }
  }

  void _updateGig() {
    // Your update API call here
    print("Updating gig: ${titleController.text}");
    widget.onUpdate();
    Navigator.pop(context);
    ; // Close after updating
  }
}
