import 'dart:convert';

import 'package:canbridge_seller_clean/src/data/models/gig_model.dart';
import 'package:canbridge_seller_clean/src/data/models/sub_service_model.dart';
import 'package:canbridge_seller_clean/src/presentation/mediamanager/mediamanager.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/create_gig/textrpice.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/create_gig/widgets/create_sub_service.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/cover.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/overlay_loading.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/text_button.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';
import 'package:path_provider/path_provider.dart' as path_provider;

import '/src/presentation/widgets/location_search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../core/constants.dart';
import '../../../widgets/heading.dart';
import '../../../widgets/icon_button.dart';
import '../../../widgets/service_type_dropdown.dart';
import '../../../widgets/text_field.dart';
import 'mile_stone.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as pp;

class EditSubServiceWidget extends StatefulWidget {
  static const routeName = "/Create-Gig-Screen";
  final List<ServiceModelbeta> services;

  ServiceModelbeta data;
  final int packageId;
  Function(ServiceModelbeta) rebuild;
  // Constructor to accept data as a parameter
  EditSubServiceWidget(
      {Key? key,
      required this.data,
      required this.rebuild,
      required this.services,
      required this.packageId})
      : super(key: key);

  @override
  _EditSubServiceWidgetState createState() => _EditSubServiceWidgetState();
}

class _EditSubServiceWidgetState extends State<EditSubServiceWidget> {
  List<String> selectedImages = [];
  List<String> selectedImages2 = [];
  bool rideServiceEnabled = false;
  List<String> services = [
  "Residential address",
  "Social Insurance Number (SIN)",
  "Phone number",
  "Bank account",
  "Health card",
  "ID card",
  ];
  ServiceType? selectedServiceType; // Set this based on selected tab
  int catid = 0;
// Shared Controllers
  final carPassengerController = TextEditingController();
  final carPriceController = TextEditingController();

  final colocationPassengerController = TextEditingController();
  final colocationPriceController = TextEditingController();

  final othersDescriptionController = TextEditingController();
  final othersPriceController = TextEditingController();

  final rideHourlyRateController = TextEditingController(text: "50");
/*
  final rentalDescriptionController = TextEditingController();
  final rentalPriceController = TextEditingController();*/

// Image Lists
  List<String> carRegistrationImages = [];
  List<String> carPictures = [];

  List<String> roomPictures = [];

  List<int> selectedPaperServiceIndexes = [];
  Set<int> selectedIndexes = {1, 3};
  final List<TextEditingController> paperServicePriceControllers =
      List.generate(6, (_) => TextEditingController());
  final double pricePerService = 625;
  String type = "";
  @override
  void initState() {
    super.initState();

    // Text fields
    othersDescriptionController.text = widget.data.description ?? '';
    othersPriceController.text = widget.data.price ?? '';

    carPassengerController.text = widget.data.passengersCount?.toString() ?? '';
    carPriceController.text = widget.data.pricePerKm?.toString() ?? '';

    colocationPassengerController.text =
        widget.data.guestsCount?.toString() ?? '';
    colocationPriceController.text =
        widget.data.servicePricePerNight?.toString() ?? '';

    rideHourlyRateController.text =
        widget.data.rideServiceHourlyRate?.toString() ?? '';

    // Images
    selectedImages = List<String>.from(widget.data.carRegistration ?? []);
    selectedImages2 = List<String>.from(widget.data.carPictures ?? []);
    print(widget.data.carRegistration);
    carRegistrationImages =
        List<String>.from(widget.data.carRegistration ?? []);
    carPictures = List<String>.from(widget.data.carPictures ?? []);
    roomPictures = List<String>.from(widget.data.roomPictures ?? []);
    print("paperData");print(widget.data.paperServicesData );
    
    // Paper services - check both services and paperServicesData
    // Map keys from API to indices
    final Map<String, int> keyToIndex = {
      "address_of_residence": 0,
      "sim_number": 1,
      "phone_number": 2,
      "bank_account": 3,
      "health_card": 4,
      "id_card": 5,
    };
    
    // Try loading from services field first (new format)
    if (widget.data.services != null && widget.data.services!.isNotEmpty) {
      print("Loading paper services from services field");
      widget.data.services!.forEach((key, value) {
        final index = keyToIndex[key];
        if (index != null && index < paperServicePriceControllers.length) {
          // Check if selected
          if (value.selected == "1" || value.selected == 1) {
            selectedIndexes.add(index);
          }
          // Set price
          paperServicePriceControllers[index].text = value.price ?? '';
        }
      });
    }
    // Fallback to paperServicesData if services is empty
    else if (widget.data.paperServicesData != null) {
      print("Loading paper services from paperServicesData field");
      if (widget.data.paperServicesData is Map) {
        Map<dynamic, dynamic> paperData = Map<dynamic, dynamic>.from(widget.data.paperServicesData);
        paperData.forEach((key, value) {
          final index = keyToIndex[key.toString()];
          if (index != null && index < paperServicePriceControllers.length) {
            // Check if selected
            if (value is Map) {
              final selected = value['selected'];
              if (selected == "1" || selected == 1 || selected == "true") {
                selectedIndexes.add(index);
              }
              paperServicePriceControllers[index].text = value['price']?.toString() ?? '';
            } else if (value is PaperServiceItem) {
              if (value.selected == "1" || value.selected == 1 || value.selected == "true") {
                selectedIndexes.add(index);
              }
              paperServicePriceControllers[index].text = value.price ?? '';
            }
          }
        });
      }
    }

    print("Paper service loaded indexes: $selectedIndexes");
    print("Paper service loaded prices: ${paperServicePriceControllers.map((c) => c.text).toList()}");

    // Ride service
    rideServiceEnabled = widget.data.rideServiceIncluded ?? false;

    // Type
    type = widget.data.category?.name ?? '';
    print("🔎 Received category: '$type'");

    if (type.toLowerCase() == "airport pickup" || type.toLowerCase() == "car") {
      selectedServiceType = ServiceType.car;
      print("🚗 Selected: ServiceType.car");
    } else if (type.toLowerCase() == "accommodation assistance") {
      selectedServiceType = ServiceType.colocation;
      print("🏠 Selected: ServiceType.colocation");
    } else if (type.toLowerCase() == "rental services") {
      selectedServiceType = ServiceType.rental;
      print("📦 Selected: ServiceType.rental");
    } else if (type.toLowerCase() == "paper service") {
      selectedServiceType = ServiceType.paper;
      print("📄 Selected: ServiceType.paper");
    } else if (type.toLowerCase() == "ride") {
      selectedServiceType = ServiceType.ride;
      print("🚕 Selected: ServiceType.ride");
    } else if (type.toLowerCase() == "other services") {
      selectedServiceType = ServiceType.others;
      print("✨ Selected: ServiceType.others");
    } else {
      selectedServiceType = ServiceType.others;
      print("⚠️ Unknown category → defaulting to ServiceType.others");
    }

    // Category ID
    catid = widget.data.category?.id ?? 0;

    // ================= PRINT ALL DATA ORGANIZED =================
    print('''
-------------------- DATA SUMMARY --------------------
Description: ${othersDescriptionController.text}
Others Price: ${othersPriceController.text}

Car:
  Passengers: ${carPassengerController.text}
  Price per km: ${carPriceController.text}
  Registration Images: $carRegistrationImages
  Car Pictures: $carPictures

Colocation:
  Guests: ${colocationPassengerController.text}
  Price per night: ${colocationPriceController.text}
  Room Pictures: $roomPictures

Ride Service:
  Hourly Rate: ${rideHourlyRateController.text}
  Included: $rideServiceEnabled

Paper Services:
  Selected Indexes: $selectedPaperServiceIndexes
  Prices: ${paperServicePriceControllers.map((c) => c.text).toList()}

Type: $type
Selected Service Type: $selectedServiceType
Category ID: $catid
-------------------------------------------------------
''');
  }

  bool isAirportSelectedFunction() {
    // Your logic here
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
        resizeToAvoidBottomInset: true,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: isKeyboardVisible
            ? null // hide button when keyboard is open
            : Container(
                height: 60,
                child: TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  function: () async {
                    if (selectedServiceType != null) {
                      _showLoadingDialog();
                      printSelectedServiceData(selectedServiceType!);
                      await callAddServiceAPI(selectedServiceType!);
                      Navigator.pop(context);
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
                    if (text == "Airport Pickup") {
                      selectedServiceType = ServiceType.car;
                    } else if (text == "Flag Poling" ||
                        text == "Flag Pulling") {
                      selectedServiceType = ServiceType.car;

                      setState(() {});
                    } else if (text == "Accommodation Assistance" ||
                        text == "Rental Services") {
                      selectedServiceType = ServiceType.colocation;

                      setState(() {});
                    } else if (text == "Paper Services" ||
                        text == "Paper Service") {
                      selectedServiceType = ServiceType.paper;

                      setState(() {});
                    } else if (text == "Ride") {
                      selectedServiceType = ServiceType.ride;

                      setState(() {});
                    } else if (text == "Other Services") {
                      selectedServiceType = ServiceType.others;

                      setState(() {});
                    } else {}
                  },
                  controller: TextEditingController(text: getDisplayName(type)),
                  isAirportSelectedFunction: (bool) {
                    isAirportSelectedFunction();
                  },
                ),
                const SizedBox(height: 10),

// CAR
                if (type.toString().toLowerCase() == "airport pickup" ||
                    type.toString().toLowerCase() == "ride")
                  car(),

// COLOCATION
                if (type.toString().toLowerCase() ==
                        "accommodation assistance" ||
                    type.toString().toLowerCase() == "rental services")
                  Colocation(),

// PAPER
                if (type.toString().toLowerCase() == "paper service") paper(),

// OTHERS
                if (type.toString().toLowerCase() == "other services") Others(),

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
            "guests capasity",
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
  final screenWidth = MediaQuery.of(context).size.width;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      /// Car registration paper / Insurance
      const Padding(
        padding: EdgeInsets.only(top: 16, left: 16, bottom: 8),
        child: Text(
          "Car registration paper / Insurance",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),

      UploadFieldWidget(
        hintText: "Add pictures",
        selectedImages: carRegistrationImages,
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MediaManagerPage(
                initialMedia: carRegistrationImages,
              ),
            ),
          );

          if (result is List<File>) {
            setState(() {
              carRegistrationImages = result.map((f) => f.path).toList();
            });
          }
        },
      ),

      const SizedBox(height: 16),

      /// Car pictures
      const Padding(
        padding: EdgeInsets.only(left: 16, bottom: 8),
        child: Text(
          "Car pictures",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),

      UploadFieldWidget(
        hintText: "Add pictures",
        selectedImages: carPictures,
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MediaManagerPage(initialMedia: carPictures),
            ),
          );

          if (result is List<File>) {
            setState(() {
              carPictures = result.map((f) => f.path).toList();
            });
          }
        },
      ),

      const SizedBox(height: 16),

      /// Max passengers
      const Padding(
        padding: EdgeInsets.only(left: 16, bottom: 8),
        child: Text(
          "Max passengers",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),

      TextFieldWidget(
        hintText: "Number of passengers",
        controller: carPassengerController,
        isPassword: false,
        textInputType: TextInputType.number,
        textFieldWidth: screenWidth,
        maxLines: 1,
        borderCircular: 10,
        showIcon: false,
        isEnabled: true,
        filledColor: ColorConstants().screenColor,
        icon: Icon(Icons.group, color: ColorConstants().primaryColor),
        onValueChange: (value) {
          final parsed = int.tryParse(value ?? "");

          if (parsed != null && parsed > 8) {
            carPassengerController.text = "8";
            carPassengerController.selection = TextSelection.fromPosition(
              TextPosition(offset: carPassengerController.text.length),
            );
          }
        },
        validationFunction: (value) {
          if (value == null || value.isEmpty) {
            return 'Passenger count is required';
          }
          return null;
        },
      ),

      const SizedBox(height: 16),

      /// Service price
      const Padding(
        padding: EdgeInsets.only(left: 16, bottom: 8),
        child: Text(
          "Service price",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),

      TextFieldWidget(
        hintText: "Set your service price (C\$)",
        controller: carPriceController,
        isPassword: false,
        textInputType: TextInputType.number,
        textFieldWidth: screenWidth,
        maxLines: 1,
        borderCircular: 10,
        showIcon: true,
        isEnabled: true,
        filledColor: ColorConstants().screenColor,
        icon: Icon(Icons.attach_money, color: ColorConstants().primaryColor),
        onValueChange: (_) {
          setState(() {}); // refresh price calculator
        },
        validationFunction: (value) {
          if (value == null || value.isEmpty) {
            return 'Service price is required';
          }
          return null;
        },
      ),

      const SizedBox(height: 16),

      /// Price calculator
      PriceCalculatorWidget(
        pricePerKm: carPriceController.text,
      ),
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
/*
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
*/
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
    print("====================================");
    print("📡 FETCHING CATEGORY IDS...");
    print("====================================");

    final Map<ServiceType, int> categoryIds = {};

    try {
      final dio = Dio();
      final String url =
          "https://canbridge.devarch-digital.com/api/common/categories";
      final String token = "Bearer ${constants.token}";

      print("🔗 URL: $url");
      print("🔐 Token: $token");
      print("🛠 Headers being sent:");
      print({
        "Authorization": token,
        "Accept": "application/json",
      });

      print("\n🚀 Sending GET request…");

      final response = await dio.get(
        url,
        options: Options(
          headers: {
            "Authorization": token,
            "Accept": "application/json",
          },
        ),
      );

      print("\n📥 RESPONSE RECEIVED!");
      print("Status Code: ${response.statusCode}");
      print("Headers:\n${response.headers.map}");
      print("Raw Response Data Preview:");
      print(response.data.toString().substring(
          0,
          response.data.toString().length > 500
              ? 500
              : response.data.toString().length));

      if (response.statusCode == 200) {
        print("✅ Server returned SUCCESS (200)");

        final List<dynamic> data = response.data['data'];

        print("📦 Categories Count: ${data.length}");

        for (var cat in data) {
          final name = cat['name'];
          final id = cat['id'];

          print("\n➡️ Category Found: $name (ID: $id)");

          switch (name.toString().toLowerCase()) {
            case 'airport pickup':
              categoryIds[ServiceType.car] = id;
              print("   ✔️ Mapped to ServiceType.car");
              break;

            case 'rental services':
              categoryIds[ServiceType.rental] = id;
              print("   ✔️ Mapped to ServiceType.rental");
              break;

            case 'paper service':
              categoryIds[ServiceType.paper] = id;
              print("   ✔️ Mapped to ServiceType.paper");
              break;

            case 'ride':
              categoryIds[ServiceType.ride] = id;
              print("   ✔️ Mapped to ServiceType.ride");
              break;

            case 'other services':
              categoryIds[ServiceType.others] = id;
              print("   ✔️ Mapped to ServiceType.others");
              break;

            case 'accommodation assistance':
              categoryIds[ServiceType.colocation] = id;
              print("   ✔️ Mapped to ServiceType.colocation");
              break;

            default:
              print("   ⚠️ Unknown category: $name - NOT MAPPED");
          }
        }
      } else {
        print("❌ FAILED - Status code: ${response.statusCode}");
        print("Server Data: ${response.data}");
      }
    } catch (e, stack) {
      print("❌ EXCEPTION THROWN!");
      print("Error: $e");
      print("Stack Trace:");
      print(stack);
    }

    print("\n====================================");
    print("🏁 FINAL CATEGORY MAP:");
    categoryIds.forEach((key, value) {
      print(" - ${key.toString()} => $value");
    });
    print("====================================\n");

    return categoryIds;
  }

  Future<void> callAddServiceAPI(ServiceType selectedServiceType) async {
    print("🚀 callAddServiceAPI started with type: $selectedServiceType");

    _showLoadingDialog();

    try {
      final dio = Dio();
      final String url =
          "https://canbridge.devarch-digital.com/api/provider/packages/${widget.packageId}/add-service";
      final String token = "Bearer ${constants.token}";

      print("🔗 Request URL: $url");

      // Fetch category IDs
      final Map<ServiceType, int> categoryIds = await fetchCategoryIds();
      final int? categoryId = categoryIds[selectedServiceType];

      if (categoryId == null) {
        print("❌ Category ID not found");
        Navigator.pop(context);
        return;
      }

      final formMap = <String, dynamic>{};
      formMap["_method"] = "PUT";

      print("🔄 Adding OLD services (${widget.services.length})");

      // -------------------------------------------------------------------------
      // 1️⃣ KEEP OLD SERVICES (same as your second function)
      // -------------------------------------------------------------------------
      for (int i = 0; i < widget.services.length; i++) {
        final s = widget.services[i];
        final prefix = "services[$i]";

        // Keep only services with different category
        if (s.category?.id == categoryId) continue;

        print("➡️ Keeping old service #$i");

        formMap["$prefix[category_id]"] = s.category?.id.toString() ?? "";
        formMap["$prefix[price]"] = s.price ?? "";

        // Car Registration
        if (s.carRegistration != null && s.carRegistration!.isNotEmpty) {
          final url = s.carRegistration!.first;
          final file = await _urlToFile(url, pp.basename(url));
          formMap["$prefix[car_registration]"] =
              await MultipartFile.fromFile(file.path);
        }

        // Car Pictures
        if (s.carPictures != null) {
          for (int j = 0; j < s.carPictures!.length; j++) {
            final file = await _urlToFile(
                s.carPictures![j], pp.basename(s.carPictures![j]));
            formMap["$prefix[car_pictures][$j]"] =
                await MultipartFile.fromFile(file.path);
          }
        }

        // Room Pictures
        if (s.roomPictures != null) {
          for (int j = 0; j < s.roomPictures!.length; j++) {
            final file = await _urlToFile(
                s.roomPictures![j], pp.basename(s.roomPictures![j]));
            formMap["$prefix[room_pictures][$j]"] =
                await MultipartFile.fromFile(file.path);
          }
        }

        // Passengers
        if (s.passengersCount != null) {
          formMap["$prefix[passengers_count]"] = s.passengersCount.toString();
        }

        // guests capasity
        if (s.guestsCount != null) {
          formMap["$prefix[guests_count]"] = s.guestsCount.toString();
        }

        // Per-night price
        if (s.servicePricePerNight != null) {
          formMap["$prefix[service_price_per_night]"] =
              s.servicePricePerNight.toString();
        }

        // Price per km
        if (s.pricePerKm != null) {
          formMap["$prefix[price_per_km]"] = s.pricePerKm.toString();
        }

        // Paper service old structure (keep old data)
        if (s.paperServicesData != null) {
          if (s.paperServicesData is Map) {
            s.paperServicesData!.forEach((key, value) {
              String price = "0";
              String selected = "0";
              if (value is PaperServiceItem) {
                price = value.price?.toString() ?? "0";
                selected = value.selected?.toString() ?? "0";
              } else if (value is Map) {
                price = value['price']?.toString() ?? "0";
                selected = value['selected']?.toString() ?? "0";
              }
              formMap["$prefix[paper_services_data][$key][price]"] = price;
              formMap["$prefix[paper_services_data][$key][selected]"] = selected;
            });
          }
        }

        // Ride service included
        if (s.rideServiceIncluded == true) {
          formMap["$prefix[ride_service_included]"] = "1";
          formMap["$prefix[ride_service_hourly_rate]"] =
              s.rideServiceHourlyRate?.toString() ?? "0";
        }
      }

      // -------------------------------------------------------------------------
      // 2️⃣  ADD NEW SERVICE (same logic you used originally)
      // -------------------------------------------------------------------------

      final newIndex =
          formMap.keys.where((k) => k.startsWith("services[")).length;

      final prefix = "services[$newIndex]";

      switch (selectedServiceType) {
        case ServiceType.car:
        case ServiceType.ride:
          print("🚗 Adding new car/ride service…");

          final passengers = int.tryParse(carPassengerController.text) ?? 0;
          if (passengers > 8) {
            print("❌ Max 8 passengers allowed.");
            Navigator.pop(context);
            return;
          }
          if (carRegistrationImages.isEmpty || carPictures.isEmpty) {
            print("❌ Missing car registration or pictures.");
            Navigator.pop(context);
            return;
          }

          final regFile = await getLocalFile(carRegistrationImages.first);

          formMap.addAll({
            "$prefix[category_id]": categoryId.toString(),
            "$prefix[price]": "0",
            "$prefix[passengers_count]": carPassengerController.text,
            "$prefix[price_per_km]": carPriceController.text,
            "$prefix[car_registration]": await MultipartFile.fromFile(
              regFile.path,
              filename: pp.basename(regFile.path),
            ),
          });

          for (int i = 0; i < carPictures.length; i++) {
            final img = await getLocalFile(carPictures[i]);
            formMap["$prefix[car_pictures][$i]"] =
                await MultipartFile.fromFile(img.path);
          }
          break;

        case ServiceType.paper:
          print("📄 Adding new paper service…");

          if (selectedIndexes.isEmpty) {
            print("❌ No paper services selected.");
            Navigator.pop(context);
            return;
          }

          List<String> keys = [
            "health_card",
            "id_card",
            "address_of_residence",
            "sim_number",
            "phone_number",
            "bank_account",
          ];

          double total = 0;

          for (int i = 0; i < keys.length; i++) {
            final k = keys[i];
            final val = paperServicePriceControllers[i].text.trim();
            final selected = selectedIndexes.contains(i);

            formMap["$prefix[services][$k][price]"] = selected ? val : "0";
            formMap["$prefix[services][$k][selected]"] = selected ? "1" : "0";

            total += selected ? (double.tryParse(val) ?? 0) : 0;
          }

          formMap["$prefix[category_id]"] = categoryId.toString();
          formMap["$prefix[price]"] = total.toString();
          formMap["address_of_residence"] = "test";

          break;

        case ServiceType.others:
          formMap.addAll({
            "$prefix[category_id]": categoryId.toString(),
            "$prefix[service_description]": othersDescriptionController.text,
            "$prefix[service_price]": othersPriceController.text,
            "$prefix[price]": othersPriceController.text,
          });
          break;

        case ServiceType.colocation:
          formMap.addAll({
            "$prefix[category_id]": categoryId.toString(),
            "$prefix[service_price_per_night]": colocationPriceController.text,
            "$prefix[guests_count]": colocationPassengerController.text,
            "$prefix[price]": "40",
          });

          for (int i = 0; i < roomPictures.length; i++) {
            final f = await getLocalFile(roomPictures[i]);
            formMap["$prefix[room_pictures][$i]"] =
                await MultipartFile.fromFile(f.path);
          }
          break;

        case ServiceType.rental:
          formMap.addAll({
            "$prefix[category_id]": categoryId.toString(),
            "$prefix[description]": colocationPassengerController.text,
            "$prefix[price]": colocationPriceController.text,
          });

          for (int i = 0; i < roomPictures.length; i++) {
            final f = await getLocalFile(roomPictures[i]);
            formMap["$prefix[room_pictures][$i]"] =
                await MultipartFile.fromFile(f.path);
          }
          break;

        default:
          print("❌ Unsupported type");
          Navigator.pop(context);
          return;
      }

      // -------------------------------------------------------------------------
      // 3️⃣ SEND REQUEST
      // -------------------------------------------------------------------------
      final response = await dio.post(
        url,
        data: FormData.fromMap(formMap),
        options: Options(
          headers: {
            "Authorization": token,
            "Accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ Service(s) added successfully");
        Navigator.pop(context);
        Navigator.pop(context);

        widget.rebuild(widget.data);
      } else {
        print("❌ Error: ${response.data}");
        Navigator.pop(context);
      }
    } catch (e) {
      Navigator.pop(context);
      print("❌ Exception: $e");
    }
  }

  Future<File> getLocalFile(String pathOrUrl) async {
    // 1️⃣ Already a local file
    final file = File(pathOrUrl);
    if (file.existsSync()) {
      print("📁 Local file detected: $pathOrUrl");
      return file;
    }

    // 2️⃣ It's an online URL → download
    if (pathOrUrl.startsWith("http")) {
      print("🌐 Downloading remote file: $pathOrUrl");

      final filename = pp.basename(pathOrUrl);
      final downloaded = await _urlToFile(pathOrUrl, filename);

      print("📥 File downloaded locally to: ${downloaded.path}");
      return downloaded;
    }

    // 3️⃣ Invalid input
    throw Exception("❌ Not a valid file path or URL: $pathOrUrl");
  }

  Future<File> _urlToFile(String url, String filename) async {
    final response = await http.get(Uri.parse(url));

    // Use app temp dir instead of system temp
    final tempDir = await path_provider.getTemporaryDirectory();

    // Preserve extension
    final ext =
        pp.extension(filename).isNotEmpty ? pp.extension(filename) : ".jpg";

    // Ensure unique name
    final file =
        File('${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}$ext');

    print("📂 Saving file locally at: ${file.path}");

    await file.writeAsBytes(response.bodyBytes);
    return file;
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
}
