import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/calender/calender_events.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/confirm_order/confirm_order.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/drawer/drawer.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '/src/core/color_constants.dart';
import '/src/presentation/screens/work_calender/widgets/day.dart';
import '/src/presentation/widgets/card.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer';
import '../../../../main.dart';
import '../../widgets/cover.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';

class WorkCalenderScreen extends StatefulWidget {
  WorkCalenderScreen({super.key});

  static const routeName = "/Work-Calender-Screen";

  @override
  State<WorkCalenderScreen> createState() => _WorkCalenderScreenState();
}

class _WorkCalenderScreenState extends State<WorkCalenderScreen> {
  DateTime date = DateTime.now();

  String day = "Monday";
  bool isEdit = false;
  TimeOfDay? selectedTime;
  TimePickerEntryMode entryMode = TimePickerEntryMode.dial;
  Orientation? orientation;
  TextDirection textDirection = TextDirection.ltr;
  MaterialTapTargetSize tapTargetSize = MaterialTapTargetSize.padded;
  bool use24HourTime = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String tab = "Work Calender";
  List<Milestone> events = [];
  List<Milestone> Filterd_events = [];
  Map<DateTime, List<Milestone>> eventsMap = {};

  Future<void> fetchEvents() async {
    events = [];
    eventsMap = {};
    const String url =
        "/provider/calendar"; // Replace with your actual endpoint
    List<dynamic>? response = await get(url: url, haveToken: true);

    if (response != null) {
      // Map the response to a list of Milestone objects
      events = response
          .map((milestoneData) => Milestone.fromJson(milestoneData))
          .toList();
      getEventsByDate();
    }
  }

  Future<List<dynamic>?> get({
    required String url,
    required bool haveToken,
  }) async {
    String baseUrl = "https://canbridge.devarch-digital.com/api";
    var completeUrl = Uri.parse("$baseUrl$url");
    var requestHeader = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (haveToken) {
      requestHeader['Authorization'] = 'Bearer ${constants.token}';
    }

    try {
      var response = await http.get(completeUrl, headers: requestHeader);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        log("Error: ${response.body}");
        return null;
      }
    } catch (error) {
      log("$error", name: "error");
      return null;
    }
  }

  void getEventsByDate() {
    setState(() {
      Filterd_events = events.where((event) {
        return event.startDate.year == date.year &&
            event.startDate.month == date.month &&
            event.startDate.day == date.day;
      }).toList();
    });
    print(Filterd_events);
  }

  updateTab(String tab) {
    this.tab = tab;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      backgroundColor: ColorConstants().screenColor,
      /* drawer: DrawerWidget(
        tab: tab,
        updateTab: updateTab,
      ),*/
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
                        onTap: () {},
                        child: SvgPicture.asset("assets/svgs/menu_icon.svg")),
                    HeadingWidget(
                      title: isEdit ? "Edit Calender" : 'Work Calender',
                      color: ColorConstants().secondaryColor,
                    ),
                    const SizedBox()
                  ],
                ),
              ),
              /* CalenderWidget(
                onDateSelected: (selectedDate) {
                  date = selectedDate;
                  setState(() {});
                },
              ),*/
              CalendarWithEvents(
                onGetMilestones: (milestones) {
                  date = milestones;
                  getEventsByDate();
                },
              ),
              const SizedBox(
                height: 20,
              ),
              HeadingWidget(
                title: 'MileStones for ' + date.toString().substring(0, 10),
                color: ColorConstants().primaryColor,
              ),
              const SizedBox(
                height: 10,
              ),
              const SizedBox(height: 10),
              ListView.separated(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: Filterd_events.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final milestone = Filterd_events[i];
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    milestone.title ?? "",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: constants.responsiveFontSize13,
                                    ),
                                  ),
                                  Text(
                                    milestone.description ?? "",
                                    style: TextStyle(
                                      fontSize: constants.responsiveFontSize12,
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Date (${milestone.startDate.toString().substring(0, 10)})",
                                style: TextStyle(
                                  fontSize: constants.responsiveFontSize14,
                                  color: ColorConstants().fifthColor,
                                ),
                              ),
                              TextButtonWidget(
                                hasShadow: false,
                                buttonWidth:
                                    MediaQuery.of(context).size.width * 0.2,
                                function: () async {
                                  final DateTime? date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (date != null) {
                                    setState(() {
                                      milestone.startDate = DateTime(
                                          date.year, date.month, date.day);
                                    });
                                  }
                                },
                                text: 'Pick',
                                fontSize: constants.responsiveFontSize12,
                                padding: constants.responsivePadding10,
                                isFilled: true,
                                buttonColor: ColorConstants().primaryColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Time Picker
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Time (${milestone.startTime ?? "Not Selected"})",
                                style: TextStyle(
                                  fontSize: constants.responsiveFontSize14,
                                  color: ColorConstants().fifthColor,
                                ),
                              ),
                              TextButtonWidget(
                                hasShadow: false,
                                buttonWidth:
                                    MediaQuery.of(context).size.width * 0.2,
                                function: () async {
                                  final TimeOfDay? time = await showTimePicker(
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
                                fontSize: constants.responsiveFontSize12,
                                padding: constants.responsivePadding10,
                                isFilled: false,
                                buttonColor: ColorConstants().primaryColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Duration Picker (duration input)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Duration (${(milestone.duration) ?? "Not Selected"} ${(milestone.duration != null) ? " min" : ""})",
                                style: TextStyle(
                                  fontSize: constants.responsiveFontSize14,
                                  color: ColorConstants().fifthColor,
                                ),
                              ),
                              TextButtonWidget(
                                hasShadow: false,
                                buttonWidth:
                                    MediaQuery.of(context).size.width * 0.2,
                                function: () async {
                                  final TextEditingController
                                      durationController =
                                      TextEditingController();
                                  final String? selectedDuration =
                                      await showDialog<String>(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title:
                                            Text("Enter Duration (in minutes)"),
                                        content: TextField(
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            hintText:
                                                'Enter duration in minutes',
                                          ),
                                          onChanged: (value) {
                                            durationController.text = value;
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
                                      milestone.duration = selectedDuration;
                                    });
                                  }
                                },
                                text: 'Pick',
                                fontSize: constants.responsiveFontSize12,
                                padding: constants.responsivePadding10,
                                isFilled: false,
                                buttonColor: ColorConstants().primaryColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          TextButtonWidget(
                            buttonWidth: MediaQuery.of(context).size.width,
                            function: () async {
                              FocusScope.of(context).unfocus();
                              saveMilestoneToCalendar(milestone);
                            },
                            text: 'Save to Calender',
                            fontSize: constants.responsiveFontSize14,
                            padding: constants.responsivePadding15,
                            hasShadow: false,
                            isFilled: true,
                            buttonColor: ColorConstants().primaryColor,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  HeadingWidget(
                      title: "Not Availability Day",
                      color: ColorConstants().primaryColor),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      if (isEdit) {
                        isEdit = false;
                      } else {
                        isEdit = true;
                      }
                      setState(() {});
                    },
                  )
                ],
              ),
              if (isEdit == false)
                Container(
                  margin: EdgeInsets.all(
                    constants.responsivePadding20,
                  ),
                  child: DayWidget(
                    condition: true,
                    day: day,
                  ),
                ),
              if (isEdit)
                Container(
                  margin: EdgeInsets.all(
                    constants.responsivePadding20,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () {
                              day = "Monday";
                              setState(() {});
                            },
                            child: DayWidget(
                              condition: day == "Monday",
                              day: "Monday",
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              day = "Tuesday";
                              setState(() {});
                            },
                            child: DayWidget(
                              condition: day == "Tuesday",
                              day: "Tuesday",
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              day = "Wednesday";
                              setState(() {});
                            },
                            child: DayWidget(
                              condition: day == "Wednesday",
                              day: "Wednesday",
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () {
                              day = "Thursday";
                              setState(() {});
                            },
                            child: DayWidget(
                              condition: day == "Thursday",
                              day: "Thursday",
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              day = "Friday";
                              setState(() {});
                            },
                            child: DayWidget(
                              condition: day == "Friday",
                              day: "Friday",
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              day = "Saturday";
                              setState(() {});
                            },
                            child: DayWidget(
                              condition: day == "Saturday",
                              day: "Saturday",
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              day = "Sunday";
                              setState(() {});
                            },
                            child: DayWidget(
                              condition: day == "Sunday",
                              day: "Sunday",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (isEdit)
                const SizedBox(
                  height: 20,
                ),
              if (isEdit)
                TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  function: () {},
                  text: 'Save',
                  fontSize: constants.responsiveFontSize20,
                  padding: constants.responsivePadding15,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                ),
              if (isEdit)
                const SizedBox(
                  height: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void saveMilestoneToCalendar(Milestone milestone) async {
    String baseUrl = "https://canbridge.devarch-digital.com/api";
    print(milestone.startDate);
    Map<String, dynamic> body = {
      'milestone_id': milestone.id.toString(),
      'start_date': formatDate(milestone.startDate.toString()),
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

  String formatDate(String dateString) {
    try {
      DateTime parsedDate = DateTime.parse(dateString);
      return "${parsedDate.year}-${parsedDate.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}";
    } catch (e) {
      throw FormatException("Invalid date format: $dateString");
    }
  }
}
