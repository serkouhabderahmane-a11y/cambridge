import 'dart:convert';

import 'package:canbridge_seller_clean/src/data/models/gig_model.dart';
import 'package:canbridge_seller_clean/src/data/models/sub_service_model.dart';
import 'package:canbridge_seller_clean/src/presentation/mediamanager/mediamanager.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/create_gig/textrpice.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/create_gig/widgets/test.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/create_gig/widgets/flight_info_input_widget.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/details.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/cover.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/overlay_loading.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/text_button.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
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

enum ServiceType {
  car,
  colocation,
  paper,
  others,
  rental,
  ride,
}

class CreateSubServiceWidget extends StatefulWidget {
  static const routeName = "/Create-Gig-Screen";
  final List<ServiceModelbeta> services;

//  final dynamic? data;
  final Function(dynamic) rebuild;
  final int packageId; // 👈 Add this line

  CreateSubServiceWidget({
    Key? key,
    // required this.data,
    required this.rebuild,
    required this.services,
    required this.packageId, // 👈 Add this to constructor
  }) : super(key: key);

  @override
  _CreateSubServiceWidgetState createState() => _CreateSubServiceWidgetState();
}

class _CreateSubServiceWidgetState extends State<CreateSubServiceWidget> {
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
  Set<int> selectedIndexes = {0, 1, 2, 3, 4, 5};
  final List<TextEditingController> paperServicePriceControllers =
      List.generate(6, (_) => TextEditingController());
  final double pricePerService = 625;

  void editMileStone(dynamic milestone) {
    // Retrieve the existing milestone controllers
    final titleController = milestone['title'] as TextEditingController;
    final descriptionController =
        milestone['description'] as TextEditingController;

    // Show modal bottom sheet to edit the milestone
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                height: 350,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.edit,
                          size: 24,
                          color: ColorConstants().primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Edit Milestone",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Title TextField
                    TextFieldWidget(
                      onValueChange: (value) {},
                      hintText: "Title",
                      controller: titleController,
                      isPassword: false,
                      validationFunction: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Title is required';
                        }
                        return null;
                      },
                      textInputType: TextInputType.text,
                      textFieldWidth: MediaQuery.of(context).size.width,
                      maxLines: 1,
                      borderCircular: 10,
                      icon: Icon(Icons.title,
                          color: ColorConstants().primaryColor),
                      showIcon: false,
                      isEnabled: true,
                      filledColor: ColorConstants().thirdColor,
                    ),
                    const SizedBox(height: 20),
                    // Description TextField
                    TextFieldWidget(
                      onValueChange: (value) {},
                      hintText: "Description",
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
                      maxLines: 2,
                      borderCircular: 10,
                      icon: Icon(Icons.description,
                          color: ColorConstants().primaryColor),
                      showIcon: false,
                      isEnabled: true,
                      filledColor: ColorConstants().thirdColor,
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        "Note: Modify the milestone details and save your changes.",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Align(
                      alignment: Alignment.center,
                      child: TextButtonWidget(
                        buttonWidth: MediaQuery.of(context).size.width * 0.4,
                        function: () {
                          print('Updated Title: ${titleController.text}');
                          print(
                              'Updated Description: ${descriptionController.text}');

                          Navigator.pop(context); // Close the modal
                          widget.rebuild(52); // Rebuild parent widget if needed
                          setState(() {});
                        },
                        text: 'Save Changes',
                        fontSize: constants.responsiveFontSize14,
                        padding: 10,
                        hasShadow: false,
                        isFilled: true,
                        buttonColor: ColorConstants().primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ));
      },
    );
  }

  String type = "";
  @override
  void initState() {
    super.initState();
    printServicesSnapshot();
  }

  bool isAirportSelectedFunction() {
    // Your logic here
    return true;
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
                    /*  Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TestUploadPage(),
                  ),
                );*/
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
                  services: widget.services,
                  builded: false,
                  chosencat: (text, ids) {
                    setState(() {
                      catid = ids;
                      type = text;
                    });

                    if (text == "Airport Pickup") {
                      selectedServiceType = ServiceType.car;
                      setState(() {});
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
                    print("////////////////////////////////////////" +
                        selectedServiceType.toString());
                  },
                  controller: TextEditingController(),
                  isAirportSelectedFunction: (bool) {
                    isAirportSelectedFunction();
                  },
                ),
                const SizedBox(height: 10),
                if (type.toString() == "Airport Pickup" ||
                    type.toString() == "Ride")
                  car(type.toString()),
                if (type.toString() == "Accommodation Assistance" ||
                    type.toString() == "Rental Services")
                  Colocation(type.toString()),
                if (type.toString() == "Paper Service") paper(),
                if (type.toString() == "Other Services") Others(),
                SizedBox(
                  height: 120,
                )
              ]),
            ])))));
  }

  Widget Colocation(String type) {
    final isAssistance = type == "Accommodation Assistance";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pictures
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAssistance ? "Property pictures" : "Room pictures",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: isAssistance ? "Add property photos" : "Add room photos",
          selectedImages: roomPictures,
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

        // Occupants Count
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAssistance ? "Maximum occupants" : "guests capasity",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: isAssistance
              ? "Enter the maximum number of occupants"
              : "Enter maximum number of guests",
          controller: colocationPassengerController,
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
              return isAssistance
                  ? 'Occupant count is required'
                  : 'guests capasity is required';
            }
            return null;
          },
        ),

        // Price
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAssistance
                ? "Estimated service fee for rental assistance"
                : "Room price per night",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: isAssistance
              ? "Enter the estimated rental price (C\$)"
              : "Set your room price (C\$)",
          controller: colocationPriceController,
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {},
          maxLines: 1,
          borderCircular: 10,
          icon: Icon(Icons.attach_money, color: ColorConstants().primaryColor),
          showIcon: true,
          isEnabled: true,
          filledColor: ColorConstants().screenColor,
          validationFunction: (value) {
            if (value == null || value.isEmpty) {
              return isAssistance
                  ? 'Estimated rental price is required'
                  : 'Room price is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget car(String type) {
    // Dynamic labels depending on service type
    final isAirportPickup = type == "Airport Pickup";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Car registration paper / Insurance
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAirportPickup
                ? "Car registration paper / Insurance "
                : "Car registration paper / Insurance",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: carRegistrationImages,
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
            isAirportPickup ? "Car pictures " : "Car pictures",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        UploadFieldWidget(
          hintText: "Add pictures",
          selectedImages: carPictures,
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => MediaManagerPage(initialMedia: carPictures)),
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
            "Max passengers ",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: "Number of passengers ",
          controller: carPassengerController,
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {
            final parsed = int.tryParse(value ?? "0");
            if (parsed != null && parsed > 8) {
              carPassengerController.text = "8";
              carPassengerController.selection = TextSelection.fromPosition(
                TextPosition(offset: carPassengerController.text.length),
              );
            }
          },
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

        // Service price
        Padding(
          padding: const EdgeInsets.only(top: 16, left: 16, bottom: 8),
          child: Text(
            isAirportPickup ? "Price per km " : "Price per km",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFieldWidget(
          hintText: isAirportPickup
              ? "We recommend around C\$3 per km"
              : "We recommend around C\$3 per km",
          controller: carPriceController,
          isPassword: false,
          textInputType: TextInputType.number,
          textFieldWidth: MediaQuery.of(context).size.width,
          onValueChange: (value) {
            setState(() {});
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
        ),
     /*   if (isAirportPickup) ...[
          const SizedBox(height: 8),
          FlightInfoInputWidget(
            onFlightRetrieved: (flight) {
              setState(() {});
            },
          ),
        ],*/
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
                ),const SizedBox(height: 16),

/// IMPORTANT NOTE
Container(
  padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(
    color: Colors.orange.withOpacity(0.08),
    borderRadius: BorderRadius.circular(10),
    border: Border.all(
      color: Colors.orange.withOpacity(0.3),
    ),
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        Icons.info_outline,
        size: 20,
        color: Colors.orange.shade700,
      ),
      const SizedBox(width: 10),
      Expanded(
        child: RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade800,
              height: 1.4,
            ),
            children: const [
              TextSpan(
                text:
                    "When listing a paper service, please include vehicle transit in your total service fee. ",
              ),
              TextSpan(
                text: "The provider must have their own car.",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    ],
  ),
),
                SizedBox(height: 12),

                /// List of services
              Column(
  children: List.generate(services.length, (index) {
    final isSelected = selectedIndexes.contains(index);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// MAIN ROW
          Row(
            children: [
              /// Custom radio
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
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
                      color: isSelected
                          ? ColorConstants().primaryColor
                          : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  child: isSelected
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

              const SizedBox(width: 12),

              /// Service name + note
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      services[index],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    /// NOTE (only when selected)
                    if (isSelected)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          "Sellers usually charge \$${averagePrices[index]} for this service",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              /// Price box
              SizedBox(
                width: 100,
                height: 40,
                child: TextField(
                  controller: paperServicePriceControllers[index],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: "Price (C\$)",
                    hintStyle: TextStyle(color: Colors.grey.shade500),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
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
                  style: const TextStyle(fontSize: 14),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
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
          ],*/

          SizedBox(height: 16),
        ],
      ),
    );
  }
final List<String> averagePrices = [
  "25",
  "40",
  "15",
  "30",
  "50",
  "80",
];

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

  Future<MultipartFile> _stringToMultipart(String pathOrUrl) async {
    File file;

    if (pathOrUrl.startsWith("http")) {
      file = await _urlToFile(pathOrUrl, pp.basename(pathOrUrl));
    } else {
      file = File(pathOrUrl);
    }

    // Ensure filename has extension
    String filename = pp.basename(file.path);
    if (!filename.contains('.')) {
      filename += ".jpg"; // fallback
    }

    // Detect MIME type using full path
    String? mimeType = lookupMimeType(file.path);
    mimeType ??= "image/jpeg";

    final parts = mimeType.split('/');
    print("another file: ");
    print(file.path);
    print(filename);
    return await MultipartFile.fromFile(
      file.path,
      filename: filename,
      //contentType: MediaType(parts[0], parts[1]),
    );
  }

  Future<void> callAddServiceAPI(ServiceType selectedServiceType) async {
    try {
      print("\n══════════════════════════════════════");
      print("🚀 callAddServiceAPI START");
      print("🧩 Selected type: $selectedServiceType");
      print("══════════════════════════════════════\n");

      final dio = Dio();
      final url =
          "https://canbridge.devarch-digital.com/api/provider/packages/${widget.packageId}/add-service";
      final token = "Bearer ${constants.token}";

      print("🔗 URL: $url");
      print("🔐 TOKEN EXISTS: ${token.isNotEmpty}");

      final int categoryId = catid;
      print("🎯 SELECTED CATEGORY ID: $categoryId");

      final Map<String, dynamic> formMap = {
        "_method": "PUT",
      };

      // Backend category groups
      const rentalCategoryIds = {3, 7}; // rental + colocation
      const paperCategoryId = 4;

      print("\n🔄 REBUILDING OLD SERVICES (STRICT SCHEMA)");
      print("📊 Services received: ${widget.services.length}");
      print("────────────────────────────────");

      int writeIndex = 0;

      for (final s in widget.services) {
        final prefix = "services[$writeIndex]";
        final int serviceCategoryId = s.category!.id;

        print("\n🔹 SERVICE WRITE INDEX: $writeIndex");
        print("   📂 Category ID : $serviceCategoryId");
        print("   💰 Price       : ${s.price}");

        // ── REQUIRED FOR ALL ───────────────────────
        formMap["$prefix[category_id]"] = serviceCategoryId.toString();

        // ── PAPER SERVICE ──────────────────────────
        if (serviceCategoryId == paperCategoryId) {
          print("   📄 Rebuilding PAPER service");

          if (s.services == null || s.services!.isEmpty) {
            throw Exception("Paper service missing nested services");
          }

          double total = 0;

          s.services!.forEach((key, paper) {
            formMap["$prefix[services][$key][price]"] = paper.price.toString();
            formMap["$prefix[services][$key][selected]"] = 1;
            total += double.parse(paper.price?.toString() ?? "0.0");
          });

          formMap["$prefix[price]"] = total.toString();
        }

        // ── RENTAL / COLOCATION ────────────────────
        else if (rentalCategoryIds.contains(serviceCategoryId)) {
          formMap["$prefix[price]"] = s.price ?? "0";
          formMap["$prefix[guest_count]"] = s.guestsCount?.toString() ?? "1";
          formMap["$prefix[guests_count]"] = s.guestsCount?.toString() ?? "1";
          formMap["$prefix[room_price_per_night]"] =
              s.servicePricePerNight?.toString() ?? s.price ?? "0";
          formMap["$prefix[service_price_per_night]"] =
              s.servicePricePerNight?.toString() ?? s.price ?? "0";
        }

        // ── CAR / RIDE / OTHERS ────────────────────
        else {
          formMap["$prefix[price]"] = s.price ?? "0";

          if (s.passengersCount != null) {
            formMap["$prefix[passengers_count]"] = s.passengersCount.toString();
          }

          if (s.pricePerKm != null) {
            formMap["$prefix[price_per_km]"] = s.pricePerKm.toString();
          }
        }

        // ── FILES ──────────────────────────────────
        if (s.carRegistration?.isNotEmpty == true) {
          formMap["$prefix[car_registration]"] =
              await _stringToMultipart(s.carRegistration!.first);
        }

        if (s.carPictures?.isNotEmpty == true) {
          for (int i = 0; i < s.carPictures!.length; i++) {
            formMap["$prefix[car_pictures][$i]"] =
                await _stringToMultipart(s.carPictures![i]);
          }
        }

        if (s.roomPictures?.isNotEmpty == true) {
          for (int i = 0; i < s.roomPictures!.length; i++) {
            formMap["$prefix[room_pictures][$i]"] =
                await _stringToMultipart(s.roomPictures![i]);
          }
        }
        if (s.description?.isNotEmpty == true) {
          formMap["$prefix[service_description]"] = s.description.toString();
          formMap["$prefix[description]"] = s.description.toString();
        }
        if (s.price?.isNotEmpty == true) {
          formMap["$prefix[service_price]"] = s.price.toString();
          formMap["$prefix[price]"] = s.price.toString();
        }

        print("   🟢 SERVICE PRESERVED (VALID)");
        writeIndex++;
      }

      print("\n📦 SERVICES PRESERVED COUNT: $writeIndex");

      // ─────────────────────────────────────────────
      // ➕ ADD NEW SERVICE
      // ─────────────────────────────────────────────

      final prefix = "services[$writeIndex]";
      print("\n🆕 ADDING NEW SERVICE AT INDEX: $writeIndex");
      print("📂 Category ID: $categoryId");

      switch (selectedServiceType) {
        case ServiceType.car:
        case ServiceType.ride:
          formMap.addAll({
            "$prefix[category_id]": "$categoryId",
            "$prefix[price]": "0",
            "$prefix[passengers_count]": carPassengerController.text,
            "$prefix[price_per_km]": carPriceController.text,
            "$prefix[car_registration]":
                await _stringToMultipart(carRegistrationImages.first),
          });

          for (int i = 0; i < carPictures.length; i++) {
            formMap["$prefix[car_pictures][$i]"] =
                await _stringToMultipart(carPictures[i]);
          }
          break;

        case ServiceType.rental:
        case ServiceType.colocation:
          formMap.addAll({
            "$prefix[category_id]": "$categoryId",
            "$prefix[guest_count]": colocationPassengerController.text,
            "$prefix[guests_count]": colocationPassengerController.text,
            "$prefix[price]": colocationPriceController.text,
            "$prefix[room_price_per_night]": colocationPriceController.text,
            "$prefix[service_price_per_night]": colocationPriceController.text,
            "$prefix[description]": colocationPassengerController.text,
          });

          for (int i = 0; i < roomPictures.length; i++) {
            formMap["$prefix[room_pictures][$i]"] =
                await _stringToMultipart(roomPictures[i]);
          }
          break;

        case ServiceType.paper:
          double total = 0;
          final keys = [
            "health_card",
            "id_card",
            "address_of_residence",
            "sim_number",
            "phone_number",
            "bank_account",
          ];

          for (int i = 0; i < keys.length; i++) {
            final price = paperServicePriceControllers[i].text;
            if (selectedIndexes.contains(i)) {
              formMap["$prefix[services][${keys[i]}][price]"] = price;
              formMap["$prefix[services][${keys[i]}][selected]"] = 1;
              total += double.tryParse(price) ?? 0;
            }
          }

          formMap["$prefix[category_id]"] = "$categoryId";
          formMap["$prefix[price]"] = total.toString();
          break;

        case ServiceType.others:
          formMap.addAll({
            "$prefix[category_id]": "$categoryId",
            "$prefix[price]": othersPriceController.text,
            "$prefix[service_price]": othersPriceController.text,
            "$prefix[description]": othersDescriptionController.text,
            "$prefix[service_description]": othersDescriptionController.text,
          });
          break;
      }

      // ─────────────────────────────────────────────
      // 🚀 SEND
      // ─────────────────────────────────────────────

      final formData = FormData.fromMap(formMap);

      print("\n════════ 📦 FINAL FORMDATA DEBUG ════════");
      print("\n🧾 FIELDS:");
      for (final f in formData.fields) {
        print("  • ${f.key} = ${f.value}");
      }

      print("\n📁 FILES:");
      for (final f in formData.files) {
        print("  • ${f.key} -> ${f.value.filename}");
      }
      print("════════════════════════════════════════\n");

      print("📡 SENDING REQUEST...");
      final response = await dio.post(
        url,
        data: formData,
        options: Options(headers: {
          "Authorization": token,
          "Accept": "application/json",
        }),
      );

      print("✅ RESPONSE STATUS: ${response.statusCode}");
      print("📦 RESPONSE BODY: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        widget.rebuild(52);
        Navigator.pop(context);
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        print("❌ API ERROR ${e.response!.statusCode}");
        print(e.response!.data);
      } else {
        print("❌ ERROR: $e");
      }
    }
  }

  void printServicesSnapshot({String title = "SERVICES SNAPSHOT"}) {
    print("");
    print("══════════════════════════════════════════════════════");
    print("🧾 $title");
    print("📦 Total services: ${widget.services.length}");
    print("══════════════════════════════════════════════════════");

    for (int i = 0; i < widget.services.length; i++) {
      final s = widget.services[i];

      print("");
      print("──────────────────────────────────────────────────────");
      print("🔹 Service #$i");
      print("──────────────────────────────────────────────────────");

      print("📂 Category");
      print("   • ID   : ${s.category?.id}");
      print("   • Name : ${s.category?.name}");

      print("💰 Pricing");
      print("   • Price               : ${s.price}");
      print("   • Price / km          : ${s.pricePerKm}");
      print("   • Price / night       : ${s.servicePricePerNight}");

      print("👥 Capacity");
      print("   • Passengers          : ${s.passengersCount}");
      print("   • Guests              : ${s.guestsCount}");

      print("🚗 Ride");
      print("   • Included            : ${s.rideServiceIncluded}");
      print("   • Hourly rate         : ${s.rideServiceHourlyRate}");

      print("📝 Description");
      print("   • ${s.description ?? "—"}");

      print("📸 Media");
      print("   • Car registration   : ${s.carRegistration?.length ?? 0}");
      print("   • Car pictures       : ${s.carPictures?.length ?? 0}");
      print("   • Room pictures      : ${s.roomPictures?.length ?? 0}");

      final bool isPaper = s.category?.name?.toLowerCase() == "paper";

      print("📄 Paper service");
      print("   • Is paper category  : $isPaper");
    }

    print("");
    print("══════════════════════════════════════════════════════");
    print("🧾 END OF SERVICES SNAPSHOT");
    print("══════════════════════════════════════════════════════");
    print("");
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
