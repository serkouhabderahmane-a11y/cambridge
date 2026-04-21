import 'dart:convert';
import 'dart:developer';

import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/data/repository/api_repository.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/calender/calender_events.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '/src/presentation/widgets/card.dart';
import '/src/presentation/widgets/cover.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:table_calendar/table_calendar.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/calender.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';

class ConfirmOrderScreen extends StatefulWidget {
  OrdersDetails order;
  ConfirmOrderScreen({super.key, required this.order});

  static const routeName = "/Confirm-Order-Screen";

  @override
  State<ConfirmOrderScreen> createState() => _ConfirmOrderScreenState();
}

class _ConfirmOrderScreenState extends State<ConfirmOrderScreen> {
  String day = "Monday";

  TimeOfDay? selectedTime;

  TimePickerEntryMode entryMode = TimePickerEntryMode.dial;

  Orientation? orientation;

  TextDirection textDirection = TextDirection.ltr;

  MaterialTapTargetSize tapTargetSize = MaterialTapTargetSize.padded;
  List<Milestones> milestones = [];
  bool use24HourTime = false;
  List<Milestones> getMilestonesFromOrder() {
    if (widget.order.subServices != null) {
      for (SubServices subService in widget.order.subServices!) {
        if (subService.milestones != null) {
          milestones.addAll(subService.milestones!);
        }
      }
    }

    return milestones;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getMilestonesFromOrder();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: ColorConstants().screenColor,
        body: CoverWidget(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(constants.responsivePadding20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding:
                              EdgeInsets.all(constants.responsivePadding10),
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
                        title: 'View Calender',
                        color: ColorConstants().secondaryColor,
                      ),
                      const SizedBox()
                    ],
                  ),
                ),
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CalendarWithEvents(
                        onGetMilestones: (milestones) {},
                      ),
                      const SizedBox(height: 10),
                      ListView.separated(
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: milestones.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final milestone = milestones[i];
                          return CardWidget(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: constants.responsivePadding20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            milestone.title ?? "",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: constants
                                                  .responsiveFontSize13,
                                            ),
                                          ),
                                          Text(
                                            milestone.description ?? "",
                                            style: TextStyle(
                                              fontSize: constants
                                                  .responsiveFontSize12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Spacer(),
                                      if (milestone.startDate != null &&
                                          milestone.duration != null &&
                                          milestone.startTime != null)
                                        Positioned(
                                          top: 10,
                                          right: 10,
                                          child: Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                            size: 30,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),

                                  // Date Picker
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Date (${milestone.startDate?.toString().substring(0, 10) ?? "Not Selected"})",
                                        style: TextStyle(
                                          fontSize:
                                              constants.responsiveFontSize14,
                                          color: ColorConstants().fifthColor,
                                        ),
                                      ),
                                      TextButtonWidget(
                                        hasShadow: false,
                                        buttonWidth:
                                            MediaQuery.of(context).size.width *
                                                0.2,
                                        function: () async {
                                          final DateTime? date =
                                              await showDatePicker(
                                            context: context,
                                            initialDate: DateTime.now(),
                                            firstDate: DateTime(2000),
                                            lastDate: DateTime(2100),
                                          );
                                          if (date != null) {
                                            setState(() {
                                              milestone.startDate = DateTime(
                                                  date.year,
                                                  date.month,
                                                  date.day);
                                            });
                                          }
                                        },
                                        text: 'Pick',
                                        fontSize:
                                            constants.responsiveFontSize12,
                                        padding: constants.responsivePadding10,
                                        isFilled: true,
                                        buttonColor:
                                            ColorConstants().primaryColor,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Time Picker
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Time (${milestone.startTime ?? "Not Selected"})",
                                        style: TextStyle(
                                          fontSize:
                                              constants.responsiveFontSize14,
                                          color: ColorConstants().fifthColor,
                                        ),
                                      ),
                                      TextButtonWidget(
                                        hasShadow: false,
                                        buttonWidth:
                                            MediaQuery.of(context).size.width *
                                                0.2,
                                        function: () async {
                                          final TimeOfDay? time =
                                              await showTimePicker(
                                            context: context,
                                            initialTime: TimeOfDay.now(),
                                          );
                                          if (time != null) {
                                            setState(() {
                                              milestone.startTime =
                                                  "${time.hour}:${time.minute}";
                                            });
                                          }
                                        },
                                        text: 'Pick',
                                        fontSize:
                                            constants.responsiveFontSize12,
                                        padding: constants.responsivePadding10,
                                        isFilled: false,
                                        buttonColor:
                                            ColorConstants().primaryColor,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Duration Picker (duration input)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Duration (${(milestone.duration) ?? "Not Selected"} ${(milestone.duration != null) ? " min" : ""})",
                                        style: TextStyle(
                                          fontSize:
                                              constants.responsiveFontSize14,
                                          color: ColorConstants().fifthColor,
                                        ),
                                      ),
                                      TextButtonWidget(
                                        hasShadow: false,
                                        buttonWidth:
                                            MediaQuery.of(context).size.width *
                                                0.2,
                                        function: () async {
                                          final TextEditingController
                                              durationController =
                                              TextEditingController();
                                          final String? selectedDuration =
                                              await showDialog<String>(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: Text(
                                                    "Enter Duration (in minutes)"),
                                                content: TextField(
                                                  keyboardType:
                                                      TextInputType.number,
                                                  decoration: InputDecoration(
                                                    hintText:
                                                        'Enter duration in minutes',
                                                  ),
                                                  onChanged: (value) {
                                                    durationController.text =
                                                        value;
                                                  },
                                                ),
                                                actions: <Widget>[
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.of(context)
                                                          .pop(); // Cancel
                                                    },
                                                    child: Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () {
                                                      // Pass the entered value back
                                                      final enteredDuration =
                                                          durationController
                                                              .text; // Replace with input from TextField
                                                      Navigator.of(context)
                                                          .pop(enteredDuration);
                                                    },
                                                    child: Text('OK'),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                          // If the user entered a valid duration, update the milestone
                                          if (selectedDuration != null &&
                                              selectedDuration.isNotEmpty) {
                                            setState(() {
                                              milestone.duration =
                                                  selectedDuration;
                                            });
                                          }
                                        },
                                        text: 'Pick',
                                        fontSize:
                                            constants.responsiveFontSize12,
                                        padding: constants.responsivePadding10,
                                        isFilled: false,
                                        buttonColor:
                                            ColorConstants().primaryColor,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  function: () async {
                    FocusScope.of(context).unfocus();
                    loopAndSaveMilestones();
                  },
                  text: 'Save to Calender',
                  fontSize: constants.responsiveFontSize14,
                  padding: constants.responsivePadding15,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ));
  }

  void saveMilestoneToCalendar(Milestones milestone) async {
    String baseUrl = "https://canbridge.devarch-digital.com/api";

    Map<String, dynamic> body = {
      'milestone_id': milestone.id.toString(),
      'start_date': milestone.startDate?.toString().split(' ')[0],
      'start_time': milestone.startTime,
      'duration': milestone.duration,
    };

    final url = Uri.parse('$baseUrl/provider/calendar');
    print("saved 1 milestone ");
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json', 'Accept': 'application/json',
          'Authorization':
              'Bearer ${constants.token}', // Send the token in the header
        },
        body: jsonEncode(
          body,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Message sent successfully: ${response.body}');
      } else {
        print((milestone.startDate?.toString().split(' ')[0] ?? "") +
            "Message send unsuccessful: " +
            response.body);
        final errorMessage =
            json.decode(response.body)['error'] ?? 'Unknown error';
        throw Exception('Error sending message: $errorMessage');
      }
    } catch (error) {
      print("error");
      print(error);
    }
  }

  void loopAndSaveMilestones() async {
    for (var milestone in milestones) {
      // Check if both startDate and startTime exist
      if (milestone.startDate != null &&
          milestone.startTime != null &&
          milestone.duration != null) {
        saveMilestoneToCalendar(milestone); // Call the function if both are set
      } else {
        print(
            'Skipping milestone ${milestone.id} because date or time is missing');
      }
    }
    setState(() {});
  }
}

class Milestone {
  int id;
  int providerId;
  String title;
  String description;
  DateTime startDate;
  String startTime;
  String duration;
  DateTime createdAt;
  DateTime updatedAt;

  Milestone({
    required this.id,
    required this.providerId,
    required this.title,
    required this.description,
    required this.startDate,
    required this.startTime,
    required this.duration,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory method to create Milestone object from JSON
  factory Milestone.fromJson(Map<String, dynamic> json) {
    return Milestone(
      id: json['id'],
      providerId: json['provider_id'],
      title: json['title'],
      description: json['description'],
      startDate: DateTime.parse(json['start_date']),
      startTime: json['start_time'],
      duration: json['duration'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  // Method to convert Milestone object back to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider_id': providerId,
      'title': title,
      'description': description,
      'start_date': startDate.toIso8601String(),
      'start_time': startTime,
      'duration': duration,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
