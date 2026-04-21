import 'package:canbridge_seller_clean/src/core/questions.dart';
import 'package:canbridge_seller_clean/src/data/models/order_history_model.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/confirm_order/confirm_order.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';

import '../../../data/models/order_details.dart';
import '/src/presentation/screens/service_details/widgets/check_terms_and_condition.dart';
import '/src/presentation/screens/service_details/widgets/date.dart';
import '/src/presentation/screens/service_details/widgets/sub_service.dart';
import '/src/presentation/widgets/cover.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/contact.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class ServiceDetailsScreen extends StatefulWidget {
  const ServiceDetailsScreen({super.key, required});

  static const routeName = "/Service-Details-Screen";

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  final TextEditingController termsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    OrdersDetails? arguments =
        ModalRoute.of(context)?.settings.arguments as OrdersDetails;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorConstants().screenColor,
      body: CoverWidget(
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
                    child: Container(
                      padding: EdgeInsets.all(constants.responsivePadding10),
                      decoration: BoxDecoration(
                          color: ColorConstants().secondaryColor,
                          shape: BoxShape.circle),
                      child: Icon(
                        Icons.arrow_back,
                        color: ColorConstants().screenColor,
                      ),
                    ),
                  ),
                  HeadingWidget(
                    title: 'Service Details',
                    color: ColorConstants().secondaryColor,
                  ),
                  QuestionMarkFAB(),
                ],
              ),
            ),
            /*HeadingWidget(
              title: arguments.title.toString(),
              color: ColorConstants().secondaryColor,
            ),
            Container(
              margin: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  right: constants.responsivePadding20),
              child: Text(
                arguments.description ?? "description unavailabale",
                style: TextStyle(
                  fontSize: constants.responsiveFontSize14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),*/
            Container(
              padding: EdgeInsets.all(constants.responsivePadding20),
              margin: EdgeInsets.symmetric(
                horizontal: constants.responsivePadding20,
                vertical: constants.responsivePadding10,
              ),
              decoration: BoxDecoration(
                color: ColorConstants().screenColor,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 0),
                    blurRadius: 9,
                    spreadRadius: 1,
                    color: ColorConstants().secondaryColor.withOpacity(0.25),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Order overview",
                        style: TextStyle(
                          color: ColorConstants().primaryColor,
                          fontSize: constants.responsiveFontSize18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "\$ 600", // Replace with dynamic pricing
                        style: TextStyle(
                          color: ColorConstants().primaryColor,
                          fontSize: constants.responsiveFontSize18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding:
                        EdgeInsets.only(bottom: constants.responsivePadding20),
                    child: Text(
                      "description",
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: constants.responsiveFontSize14,
                        color: ColorConstants().secondaryColor.withOpacity(0.6),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Container(
                    margin: EdgeInsets.only(
                        left: constants.responsivePadding20,
                        right: constants.responsivePadding20),
                    child: Text(
                      "Terms and Conditions",
                      style: TextStyle(
                          color: ColorConstants().primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: constants.responsiveFontSize14),
                    ),
                  ),

                  Container(
                    margin: EdgeInsets.only(
                        left: constants.responsivePadding20,
                        right: constants.responsivePadding20),
                    padding: EdgeInsets.all(constants.responsivePadding20),
                    /* decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color:
                            ColorConstants().secondaryColor.withOpacity(0.1)),*/
                    child: Column(
                      children: [
                        for (int i = 0;
                            i < arguments.termsAndConditions!.length;
                            i++)
                          CheckTermsAndConditionWidget(
                            state: arguments.status != "draft",
                            TermsAndCondition: arguments.termsAndConditions![i],
                          ),
                      ],
                    ),
                  ),
                  /* Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Subservices
                      Row(
                        children: [
                          Icon(Icons.list_alt,
                              color: ColorConstants().primaryColor),
                          const SizedBox(width: 10),
                          RichText(
                            text: TextSpan(
                              text: "Services: ",
                              style: TextStyle(
                                color: ColorConstants().primaryColor,
                                fontSize: constants.responsiveFontSize14,
                                fontWeight: FontWeight.w600,
                              ),
                              children: [
                                TextSpan(
                                  text: "5",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Location service
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              color: ColorConstants().primaryColor),
                          const SizedBox(width: 10),
                          RichText(
                            text: TextSpan(
                              text: "Location service: ",
                              style: TextStyle(
                                color: ColorConstants().primaryColor,
                                fontSize: constants.responsiveFontSize14,
                                fontWeight: FontWeight.w600,
                              ),
                              children: [
                                TextSpan(
                                  text: "No",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Service start date
                      Row(
                        children: [
                          Icon(Icons.calendar_today,
                              color: ColorConstants().primaryColor),
                          const SizedBox(width: 10),
                          RichText(
                            text: TextSpan(
                              text: "Service start: ",
                              style: TextStyle(
                                color: ColorConstants().primaryColor,
                                fontSize: constants.responsiveFontSize14,
                                fontWeight: FontWeight.w600,
                              ),
                              children: [
                                TextSpan(
                                  text: "1999-01-01 to 1999-01-01",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Proof availability
                      Row(
                        children: [
                          Icon(Icons.check_circle,
                              color: ColorConstants().primaryColor),
                          const SizedBox(width: 10),
                          RichText(
                            text: TextSpan(
                              text: "Travel proof: ",
                              style: TextStyle(
                                color: ColorConstants().primaryColor,
                                fontSize: constants.responsiveFontSize14,
                                fontWeight: FontWeight.w600,
                              ),
                              children: [
                                TextSpan(
                                  text: arguments.proof != null &&
                                          arguments.proof!.isNotEmpty
                                      ? "Available"
                                      : "Not available",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Spacer(),
                          IconButton(
                            icon: Icon(Icons.visibility,
                                color: (arguments.proof != null &&
                                        arguments.proof!.isNotEmpty)
                                    ? ColorConstants().primaryColor
                                    : ColorConstants().grey),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: Text("Proof Preview"),
                                    content: Container(
                                      height: 400,
                                      width: double.infinity,
                                      child: arguments.proof
                                              .toString()
                                              .endsWith('.pdf')
                                          ? pdf.PDFView(
                                              filePath: arguments.proof,
                                              enableSwipe: true,
                                              swipeHorizontal: true,
                                              autoSpacing: false,
                                              pageFling: true,
                                            )
                                          : isImage(arguments.proof.toString())
                                              ? Image.network(
                                                  arguments.proof.toString(),
                                                  fit: BoxFit.cover,
                                                )
                                              : Text(
                                                  "Unsupported file type",
                                                  style: TextStyle(
                                                    color: ColorConstants()
                                                        .secondaryColor
                                                        .withOpacity(0.6),
                                                    fontSize: constants
                                                        .responsiveFontSize10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
*/
                  // Proof preview button
                ],
              ),
            ),
            ContactWidget(client: arguments.customer!),
            HeadingWidget(
              title: 'service',
              color: ColorConstants().secondaryColor,
            ),
            for (int index = 0; index < arguments.subServices!.length; index++)
              SubServiceWidget(
                subService: arguments.subServices![index],
              ),
            const SizedBox(
              height: 10,
            ),
            /*  HeadingWidget(
              title: 'Contract',
              color: ColorConstants().secondaryColor,
            ),
            const SizedBox(
              height: 10,
            ),
            Container(
              padding: EdgeInsets.all(constants.responsivePadding20),
              margin: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  right: constants.responsivePadding20),
              decoration: BoxDecoration(
                  color: ColorConstants().screenColor,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                        color:
                            ColorConstants().secondaryColor.withOpacity(0.25),
                        offset: const Offset(0, 0),
                        blurRadius: 9,
                        spreadRadius: 1)
                  ]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Date",
                    style: TextStyle(
                        color: ColorConstants().secondaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: constants.responsiveFontSize18),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Start Date",
                            style: TextStyle(
                                color: ColorConstants()
                                    .secondaryColor
                                    .withOpacity(0.5),
                                fontSize: constants.responsiveFontSize12),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          DateWidget(
                            date: DateFormat.yMd()
                                .format(DateTime.parse(arguments.startDate!)),
                          )
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Completion Date",
                            style: TextStyle(
                                color: ColorConstants()
                                    .secondaryColor
                                    .withOpacity(0.5),
                                fontSize: constants.responsiveFontSize12),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          DateWidget(
                            date: DateFormat.yMd()
                                .format(DateTime.parse(arguments.endDate!)),
                          )
                        ],
                      )
                    ],
                  )
                ],
              ),
            ),*/
            const SizedBox(
              height: 20,
            ),
            /*  Container(
              padding: EdgeInsets.all(constants.responsivePadding20),
              margin: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  right: constants.responsivePadding20),
              decoration: BoxDecoration(
                  color: ColorConstants().screenColor,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                        color:
                            ColorConstants().secondaryColor.withOpacity(0.25),
                        offset: const Offset(0, 0),
                        blurRadius: 9,
                        spreadRadius: 1)
                  ]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [],
              ),
            ),
            const SizedBox(
              height: 20,
            ),*/

            const SizedBox(
              height: 10,
            ),
            TextButtonWidget(
              buttonWidth: MediaQuery.of(context).size.width,
              function: () async {
                FocusScope.of(context).unfocus();
                ApprouveOrder(arguments);
                // if (_formKey.currentState!.validate()) {}
              },
              text: arguments.status != "draft" ? "View calender" : 'Approve',
              fontSize: constants.responsiveFontSize20,
              padding: constants.responsivePadding15,
              hasShadow: true,
              isFilled: true,
              buttonColor: ColorConstants().primaryColor,
            ),
            const SizedBox(
              height: 20,
            ),
          ],
        ),
      )),
    );
  }

  bool areAllTermsApproved(List<TermsAndConditions>? termsAndConditions) {
    if (termsAndConditions == null || termsAndConditions.isEmpty) {
      return false; // Return false if the list is null or empty
    }
    return termsAndConditions.every((term) => term.isAccepted == 1);
  }

  bool isImage(String url) {
    print("/////////////////////////////////");
    print(url);
    const validExtensions = [
      '.png',
      '.jpg',
      '.jpeg',
      '.gif',
      '.bmp',
      '.webp',
      '.svg'
    ];

    // Convert the URL to lowercase for case-insensitive comparison
    final lowerCaseUrl = url.toLowerCase();

    // Check if the URL ends with any of the valid extensions
    return validExtensions.any((extension) => lowerCaseUrl.endsWith(extension));
  }

  Future<void> ApprouveOrder(OrdersDetails content) async {
    if (content.status == "draft") {
      if (!areAllTermsApproved(content.termsAndConditions)) {
        toastWidget(
            message: "approuve tems and condition first ", isError: true);
      }
      String baseUrl = "https://canbridge.devarch-digital.com/api";

      final url =
          Uri.parse('$baseUrl/provider/order/${content.id.toString()}/approve');
      try {
        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization':
                'Bearer ${constants.token}', // Send the token in the header
          },
          /* body: jsonEncode({
          "content": content,
        }),*/
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          print('Message sent successfully: ${response.body}');
          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (context) => ConfirmOrderScreen(order: content),
            ),
          );
        } else {
          print("Message send unsuccessful: " + response.body);
          final errorMessage =
              json.decode(response.body)['error'] ?? 'Unknown error';
          toastWidget(message: errorMessage, isError: true);
          throw Exception('Error sending message: $errorMessage');
        }
      } catch (error) {
        print(error);
      }
    } else {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => ConfirmOrderScreen(order: content),
        ),
      );
    }
  }
}
