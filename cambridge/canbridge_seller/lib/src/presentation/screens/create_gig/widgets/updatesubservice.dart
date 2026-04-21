/*import 'dart:convert';

import 'package:canbridge_seller_clean/src/data/models/gig_model.dart';
import 'package:canbridge_seller_clean/src/data/models/sub_service_model.dart';
import 'package:canbridge_seller_clean/src/presentation/mediamanager/mediamanager.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/create_gig/textrpice.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/create_gig/widgets/create_sub_service.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/cover.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/overlay_loading.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/text_button.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';

import '/src/presentation/widgets/location_search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/heading.dart';
import '../../../widgets/icon_button.dart';
import '../../../widgets/service_type_dropdown.dart';
import '../../../widgets/text_field.dart';
import 'mile_stone.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as pp;

class EditSubServiceWidgets extends StatefulWidget {
  static const routeName = "/Edit-Gig-Screen";

  final Function(dynamic) rebuild;
  final int packageId;
  final ServiceModelbeta service; // <-- Now strongly typed

  const EditSubServiceWidgets({
    Key? key,
    required this.rebuild,
    required this.packageId,
    required this.service,
  }) : super(key: key);

  @override
  _EditSubServiceWidgetsState createState() => _EditSubServiceWidgetsState();
}

class _EditSubServiceWidgetsState extends State<EditSubServiceWidgets> {
  final carPassengerController = TextEditingController();
  final carPriceController = TextEditingController();
  final colocationPassengerController = TextEditingController();
  final colocationPriceController = TextEditingController();
  final othersDescriptionController = TextEditingController();
  final othersPriceController = TextEditingController();
  final rideHourlyRateController = TextEditingController();
  final List<TextEditingController> paperServicePriceControllers =
      List.generate(6, (_) => TextEditingController());
  final double pricePerService = 625;
  List<String> services = [
    "Adresse de residence",
    "SIN number",
    "Phone number",
    "Bank account",
    "Health card",
    "ID card"
  ];
  List<String> carRegistrationImages = [];
  List<String> carPictures = [];
  List<String> roomPictures = [];
  Set<int> selectedIndexes = {};
  bool rideServiceEnabled = false;
  ServiceType? selectedServiceType;
  String type = "";
  int catid = 0;

  @override
  void initState() {
    super.initState();
    _fillFormWithServiceData();
  }

  void _fillFormWithServiceData() {
    final s = widget.service;

    type = s.type ?? "";
    catid = s.category?.id ?? 0;
    selectedServiceType = _mapTypeToServiceType(type);

    // Car service fields
    if (selectedServiceType == ServiceType.car) {
      carPassengerController.text = s.passengersCount?.toString() ?? "";
      carPriceController.text = s.pricePerKm?.toString() ?? "";
      carRegistrationImages = List<String>.from(s.carRegistration ?? []);
      carPictures = List<String>.from(s.carPictures ?? []);
    }

    // Colocation fields
    if (selectedServiceType == ServiceType.colocation) {
      colocationPassengerController.text = s.guestsCount?.toString() ?? "";
      colocationPriceController.text = s.servicePricePerNight?.toString() ?? "";
      roomPictures = List<String>.from(s.roomPictures ?? []);
    }

    // Paper service
    if (selectedServiceType == ServiceType.paper &&
        s.paperServicesData != null) {
      // Example: if paperServicesData is a list of { "index": 0, "price": 50 }
      final list = List<Map<String, dynamic>>.from(s.paperServicesData);
      for (final item in list) {
        selectedIndexes.add(item['index']);
        paperServicePriceControllers[item['index']].text =
            item['price'].toString();
      }
    }

    // Ride service
    rideServiceEnabled = s.rideServiceIncluded ?? false;
    rideHourlyRateController.text = s.rideServiceHourlyRate?.toString() ?? "";

    // Others
    if (selectedServiceType == ServiceType.others) {
      othersDescriptionController.text = s.description ?? "";
      othersPriceController.text = s.price ?? "";
    }
  }

  ServiceType? _mapTypeToServiceType(String type) {
    switch (type) {
      case "Airport Pickup":
      case "Ride":
        return ServiceType.car;
      case "Accommodation Assistance":
      case "Rental Services":
        return ServiceType.colocation;
      case "Paper Service":
        return ServiceType.paper;
      case "Other Services":
        return ServiceType.others;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
        resizeToAvoidBottomInset: false,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: isKeyboardVisible
            ? null // hide button when keyboard is open
            : Container(
                height: 60,
                child: TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  function: () async {
                    if (selectedServiceType != null) {
                      // _showLoadingDialog();
                      printSelectedServiceData(selectedServiceType!);
                      await callAddServiceAPI(
                          selectedServiceType!); //Navigator.pop(context);
                    } else {
                      print("no service selected");
                    }
                  },
                  text: 'Save',
                  fontSize: constants.responsiveFontSize20,
                  padding: constants.responsivePadding15,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                )),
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
                        Navigator.pop(context);
                      },
                      child: Icon(
                        Icons.arrow_back,
                        color: ColorConstants().secondaryColor,
                      ),
                    ),
                    HeadingWidget(
                      title: 'Add a Service',
                      color: ColorConstants().secondaryColor,
                    ),
                    const SizedBox(
                      width: 30,
                    )
                  ],
                ),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 20),
                Padding(
                    padding:
                        const EdgeInsets.only(top: 16, left: 16, bottom: 8),
                    child: Text(
                      "Service category",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    )),
                ServiceTypeDropdownWidget(
                  services: [],
                  builded: false,
                  chosencat: (text, ids) {
                    print("////////////////////////////////////////" + text);
                    setState(() {
                      catid = ids;
                      type = text;
                    });
                  },
                  controller: TextEditingController(),
                  isAirportSelectedFunction: (bool) {},
                ),
                const SizedBox(height: 10),
                if (type.toString() == "Airport Pickup" ||
                    type.toString() == "Ride")
                  car(),
                if (type.toString() == "Accommodation Assistance" ||
                    type.toString() == "Rental Services")
                  Colocation(),
                if (type.toString() == "Paper Service") paper(),
                if (type.toString() == "Other Services") Others(),
                SizedBox(
                  height: 120,
                )
              ]),
            ])))));
  }

  Widget Colocation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Room Pictures
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Room pictures",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: roomPictures, // 🟢 GLOBAL LIST
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MediaManagerPage(initialMedia: roomPictures),
              ),
            );

            if (result != null && result is List<File>) {
              setState(() {
                roomPictures = result.map((f) => f.path).toList();
              });
            }
          },
        ),

        // Max passengers
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Max passengers",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Max number of guests supported",
          controller: colocationPassengerController, // 🟢 GLOBAL CONTROLLER
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.group, color: ColorConstants().primaryColor),
          showIcon: false,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Passenger count is required';
            }
            return null;
          },
        ),

        // Price
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Service price per night",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Set your service price (C\$)",
          controller: colocationPriceController, // 🟢 GLOBAL CONTROLLER
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.attach_money, color: ColorConstants().primaryColor),
          showIcon: false,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Service price is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget car() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Car registration paper / Insurance
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Car registration paper / Insurance",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: carRegistrationImages, // 🟢 GLOBAL LIST
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    MediaManagerPage(initialMedia: carRegistrationImages),
              ),
            );
            if (result != null && result is List<File>) {
              setState(() {
                carRegistrationImages = result.map((f) => f.path).toList();
              });
            }
          },
        ),

        // Car pictures
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Car pictures",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: carPictures, // 🟢 GLOBAL LIST
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MediaManagerPage(initialMedia: carPictures),
              ),
            );

            if (result != null && result is List<File>) {
              setState(() {
                carPictures = result.map((f) => f.path).toList();
              });
            }
          },
        ),

        // Passenger count
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Max passengers",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Number of passengers",
          controller: carPassengerController, // 🟢 GLOBAL CONTROLLER
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {
            final parsed = int.tryParse(value ?? "0");
            if (parsed != null && parsed > 8) {
              // Reset value if it exceeds 8
              carPassengerController.text = "8";
              carPassengerController.selection = TextSelection.fromPosition(
                TextPosition(offset: carPassengerController.text.length),
              );
            }
          },
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.group, color: ColorConstants().primaryColor),
          showIcon: true,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Passenger count is required';
            }
            return null;
          },
        ),

        // Service price
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Service price",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Set your service price (C\$)",
          controller: carPriceController, // 🟢 GLOBAL CONTROLLER
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {
            setState(() {
              carPriceController;
            });
          },
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.attach_money, color: ColorConstants().primaryColor),
          showIcon: true,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Service price is required';
            }
            return null;
          },
        ),
        PriceCalculatorWidget(
          pricePerKm: carPriceController.text,
        )
      ],
    );
  }

  Widget paper() {
    double calculateTotalPrice() {
      double total = 0.0;

      // Loop through selected indexes and sum entered prices
      for (int i in selectedIndexes) {
        double? price = double.tryParse(paperServicePriceControllers[i].text);
        if (price != null) total += price;
      }

      // Add ride service if enabled
      if (rideServiceEnabled) {
        double? ridePrice = double.tryParse(rideHourlyRateController.text);
        if (ridePrice != null) total += ridePrice;
      }

      return total;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Paper service assistance details",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "${selectedIndexes.length}/6",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                SizedBox(height: 12),

                /// List of services
                Column(
                  children: List.generate(services.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        children: [
                          /// Custom radio
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (selectedIndexes.contains(index)) {
                                  selectedIndexes.remove(index);
                                } else {
                                  selectedIndexes.add(index);
                                }
                              });
                            },
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedIndexes.contains(index)
                                      ? ColorConstants().primaryColor
                                      : Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              child: selectedIndexes.contains(index)
                                  ? Center(
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: ColorConstants().primaryColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          SizedBox(width: 12),

                          /// Service name
                          Expanded(
                            child: Text(
                              services[index],
                              style: TextStyle(fontSize: 14),
                            ),
                          ),

                          /// Price box
                          SizedBox(
                            width: 100,
                            height: 40,
                            child: TextField(
                              controller:
                                  paperServicePriceControllers[index], // global
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: "Price (C\$)",
                                hintStyle:
                                    TextStyle(color: Colors.grey.shade500),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                enabledBorder: OutlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade500),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              style: TextStyle(fontSize: 14),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),

                SizedBox(height: 16),

                /// Total
                RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 14, color: Colors.black),
                    children: [
                      TextSpan(text: "Total Price: "),
                      TextSpan(
                        text: "C\$ ${calculateTotalPrice().toStringAsFixed(2)}",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16),

          /// Ride Service Toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Ride Service",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                Switch(
                  value: rideServiceEnabled,
                  onChanged: (value) {
                    setState(() {
                      rideServiceEnabled = value;
                    });
                  },
                  activeColor: ColorConstants().primaryColor,
                ),
              ],
            ),
          ),

          if (rideServiceEnabled) ...[
            SizedBox(height: 4),
            Text(
              "The ride service acts as an additional feature...",
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
            ),
            SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Ride service hourly rate",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: TextField(
                controller: rideHourlyRateController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Hourly Rate (C\$)",
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Icon(Icons.attach_money_outlined,
                        color: Colors.grey.shade400),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 14),
              ),
            ),
          ],

          SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget Others() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Services description",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText:
              "This service is perfectly for all people whoare coming to Canada for the first time andwant to get the best.",
          controller: othersDescriptionController, // ✅ GLOBAL CONTROLLER
          isPassword: false,
          textInputType: TextInputType.text,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {},
          maxLines: 3,
          borderCircular: 10,
          icon: Icon(Icons.group, color: ColorConstants().primaryColor),
          showIcon: false,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Description is required';
            }
            return null;
          },
        ),

        // Service price
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            "Service price",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Set your service price (C\$)",
          controller: othersPriceController, // ✅ GLOBAL CONTROLLER
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.attach_money, color: ColorConstants().primaryColor),
          showIcon: false,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return 'Service price is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Future<Map<ServiceType, int>> fetchCategoryIds() async {
    final Map<ServiceType, int> categoryIds = {};

    try {
      final dio = Dio();
      final String url =
          "https://canbridge.devarch-digital.com/api/common/categories";
      final String token = "Bearer ${constants.token}"; // if needed

      final response = await dio.get(
        url,
        options: Options(
          headers: {
            "Authorization": token,
            "Accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];

        for (var cat in data) {
          switch (cat['name'].toLowerCase()) {
            case 'airport pickup':
              categoryIds[ServiceType.car] = cat['id'];
              break;
            case 'rental services':
              categoryIds[ServiceType.rental] = cat['id'];
              break;
            case 'paper service':
              categoryIds[ServiceType.paper] = cat['id'];
              break;
            case 'ride':
              categoryIds[ServiceType.ride] = cat['id'];
              break;
            case 'other services':
              categoryIds[ServiceType.others] = cat['id'];
              break;
            case 'accommodation assistance':
              categoryIds[ServiceType.colocation] = cat['id'];
              break;
            default:
              print("Unknown category: ${cat['name']}");
          }
        }
      } else {
        print("❌ Failed to fetch categories: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Exception fetching categories: $e");
    }

    return categoryIds;
  }

  Future<void> callAddServiceAPI(ServiceType selectedServiceType) async {
    try {
      print("pst");
      final dio = Dio();
      final String url =
          "https://canbridge.devarch-digital.com/api/provider/packages/${widget.packageId}/add-service";
      final String token = "Bearer ${constants.token}";

      print("🔗 Request URL: $url");

      final Map<ServiceType, int> categoryIds = await fetchCategoryIds();

      final int? categoryId = categoryIds[selectedServiceType];
      if (categoryId == null) {
        print("❌ Category ID not found");
        Navigator.pop(context);
        return;
      }

      final formMap = <String, dynamic>{};
      formMap["_method"] = "PUT"; // Laravel method spoofing

      switch (selectedServiceType) {
        case ServiceType.car:
          if (carRegistrationImages.isEmpty || carPictures.isEmpty) {
            print("❌ Add car registration and pictures.");
            return;
          }

          final passengers = int.tryParse(carPassengerController.text) ?? 0;
          if (passengers > 8) {
            print("❌ Max 8 passengers allowed.");
            return;
          }

          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][price]": "0",
            "services[0][passengers_count]": carPassengerController.text,
            "services[0][price_per_km]": carPriceController.text,
            "services[0][car_registration]": await MultipartFile.fromFile(
              carRegistrationImages.first,
              filename: pp.basename(carRegistrationImages.first),
            ),
          });

          for (int i = 0; i < carPictures.length; i++) {
            formMap["services[0][car_pictures][$i]"] =
                await MultipartFile.fromFile(
              carPictures[i],
              filename: pp.basename(carPictures[i]),
            );
          }
          break;
        case ServiceType.ride:
          if (carRegistrationImages.isEmpty || carPictures.isEmpty) {
            print("❌ Add car registration and pictures.");
            return;
          }

          final passengers = int.tryParse(carPassengerController.text) ?? 0;
          if (passengers > 8) {
            print("❌ Max 8 passengers allowed.");
            return;
          }

          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][price]": "0",
            "services[0][passengers_count]": carPassengerController.text,
            "services[0][price_per_km]": carPriceController.text,
            "services[0][car_registration]": await MultipartFile.fromFile(
              carRegistrationImages.first,
              filename: pp.basename(carRegistrationImages.first),
            ),
          });

          for (int i = 0; i < carPictures.length; i++) {
            formMap["services[0][car_pictures][$i]"] =
                await MultipartFile.fromFile(
              carPictures[i],
              filename: pp.basename(carPictures[i]),
            );
          }
          break;

        case ServiceType.paper:
          if (selectedIndexes.isEmpty) {
            print("❌ No paper services selected.");
            return;
          }

          for (int index in selectedIndexes) {
            if (index >= services.length ||
                index >= paperServicePriceControllers.length) {
              print("❌ Selected index $index out of range.");
              return;
            }

            final serviceKey = services[index]; // e.g. "SIN number"
            final price = paperServicePriceControllers[index].text;

            // Correct structure: services[ServiceName][price] and category_id
            formMap["services[$serviceKey][price]"] = price;
            formMap["services[$serviceKey][category_id]"] = categoryId
                .toString(); // replace with your real category ID (e.g. 1)
          }

          // Required field
          formMap["address_of_residence"] = "test";

          // Optional ride service
          formMap["ride_service_included"] = rideServiceEnabled;
          if (rideServiceEnabled) {
            formMap["ride_service_hourly_rate"] = rideHourlyRateController.text;
          }

          // Optional (if updating via POST method override)
          formMap["_method"] = "PUT";

          break;

        case ServiceType.others:
          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][service_description]":
                othersDescriptionController.text,
            "services[0][service_price]": othersPriceController.text,
            "services[0][price]": othersPriceController.text,
          });
          break;

        case ServiceType.colocation:
          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][service_price_per_night]":
                colocationPriceController.text,
            "services[0][guests]": "2",
            "services[0][price]": "40",
            "services[0][guests_count]": colocationPassengerController.text,
          });

          for (int i = 0; i < roomPictures.length; i++) {
            formMap["services[0][room_pictures][$i]"] =
                await MultipartFile.fromFile(
              roomPictures[i],
              filename: pp.basename(roomPictures[i]),
            );
          }
          break;

        case ServiceType.rental:
          formMap.addAll({
            "services[0][category_id]": "$categoryId",
            "services[0][description]": colocationPassengerController.text,
            "services[0][price]": colocationPriceController.text,
          });

          for (int i = 0; i < roomPictures.length; i++) {
            formMap["services[0][room_pictures][$i]"] =
                await MultipartFile.fromFile(
              roomPictures[i],
              filename: pp.basename(roomPictures[i]),
            );
          }
          break;

        default:
          print("❌ Unsupported service type");
          return;
      }

      final formData = FormData.fromMap(formMap);
      for (var field in formData.fields) {
        print("📤 ${field.key}: ${field.value}");
      }
      final response = await dio.post(
        url,
        data: formData,
        options: Options(
          headers: {
            "Authorization": token,
            "Accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ Service(s) added successfully: ${response.data}");
        widget.rebuild(52);
        Navigator.pop(context);
      } else {
        print("❌ Error ${response.statusCode}: ${response.data}");
      }
    } catch (error) {
      print("❌ Exception: $error");
      if (error is DioException && error.response != null) {
        print("💥 Dio Error Response: ${error.response!.data}");
      }
    }
  }

  void printSelectedServiceData(ServiceType selectedServiceType) {
    switch (selectedServiceType) {
      case ServiceType.colocation:
        print('--- 🏠 Colocation Service ---');
        print('Room Pictures: $roomPictures');
        print('Passengers: ${colocationPassengerController.text}');
        print('Price per night: ${colocationPriceController.text} C\$');
        break;

      case ServiceType.car:
        print('--- 🚗 Car Service ---');
        print('Registration Images: $carRegistrationImages');
        print('Car Pictures: $carPictures');
        print('Passengers: ${carPassengerController.text}');
        print('Service Price: ${carPriceController.text} C\$');
        break;

      case ServiceType.paper:
        print('--- 📄 Paper Service ---');
        List<int> selectedList = selectedIndexes.toList();
        for (int i = 0; i < selectedList.length; i++) {
          int index = selectedList[i];
          final title = (index < services.length) ? services[index] : 'Unknown';
          final controller = (index < paperServicePriceControllers.length)
              ? paperServicePriceControllers[index]
              : null;

          print('Service: $title');
          print('Price: ${controller?.text ?? "N/A"} C\$');
        }
        print(
            'Total: C\$ ${(selectedList.length * pricePerService).toStringAsFixed(0)}');
        print('Ride Service Enabled: $rideServiceEnabled');
        if (rideServiceEnabled) {
          print('Hourly Rate: ${rideHourlyRateController.text} C\$');
        }
        break;

      case ServiceType.others:
        print('--- 🔧 Other Service ---');
        print('Description: ${othersDescriptionController.text}');
        print('Service Price: ${othersPriceController.text} C\$');
        break;

      case ServiceType.rental:
        print('--- 🏠 Rental Service ---');
        print('Description: ${colocationPassengerController.text}');
        print('Price: ${colocationPriceController.text} C\$');
        break;

      case ServiceType.ride:
        print('--- 🚕 Ride Service ---');
        print('Hourly Rate: ${rideHourlyRateController.text} C\$');
        break;
    }
  }
}
*/
