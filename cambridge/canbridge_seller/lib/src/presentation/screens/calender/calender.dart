import 'dart:developer';

import 'package:canbridge_seller_clean/src/presentation/screens/calender/widgets/day.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/cover.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/heading.dart';
import '../../widgets/text_button.dart';

class CalenderScreen extends StatefulWidget {
  CalenderScreen({super.key});

  static const routeName = "/Calender-Screen";

  @override
  State<CalenderScreen> createState() => _CalenderScreenState();
}

class _CalenderScreenState extends State<CalenderScreen> {
  String date = DateTime.now().toString().split(" ")[0];

  bool isEdit = false;

  String day = "Monday";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorConstants().screenColor,
      body: CoverWidget(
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
                  title: isEdit ? "Edit Calender" : 'View Calender',
                  color: ColorConstants().secondaryColor,
                ),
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
          ),
          Container(
            width: MediaQuery.of(context).size.width * 0.5,
            padding: EdgeInsets.all(constants.responsivePadding10),
            margin: EdgeInsets.all(constants.responsivePadding20),
            decoration: BoxDecoration(
              color: ColorConstants().secondaryColor.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(
                  color: ColorConstants().primaryColor,
                ),
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Date",
                  style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontSize: constants.responsiveFontSize17,
                      fontWeight: FontWeight.w400),
                ),
                Text(
                  date,
                  style: TextStyle(
                      color: ColorConstants().secondaryColor,
                      fontSize: constants.responsiveFontSize24,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.only(
                left: constants.responsivePadding20,
                right: constants.responsivePadding20),
            decoration: BoxDecoration(boxShadow: [
              BoxShadow(
                  offset: const Offset(0, 6),
                  blurRadius: 6,
                  color: ColorConstants().secondaryColor.withOpacity(0.25))
            ]),
            child: SfDateRangePicker(
              backgroundColor: ColorConstants().screenColor,
              selectionColor: ColorConstants().primaryColor,
              onSelectionChanged: (arg) {
                if (arg.value is DateTime) {
                  log("${arg.value}");

                  date = arg.value.toString().split(" ")[0];
                  setState(() {});
                }
              },
              selectionMode: DateRangePickerSelectionMode.single,
              initialSelectedRange: PickerDateRange(
                  DateTime.now().subtract(const Duration(days: 4)),
                  DateTime.now().add(const Duration(days: 3))),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          HeadingWidget(
              title: "Availability", color: ColorConstants().primaryColor),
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
          HeadingWidget(
              title: "Milestone", color: ColorConstants().primaryColor),
          TextButtonWidget(
            buttonWidth: MediaQuery.of(context).size.width,
            function: () async {
              FocusScope.of(context).unfocus();

              // if (_formKey.currentState!.validate()) {}
            },
            text: 'Save',
            fontSize: constants.responsiveFontSize20,
            padding: constants.responsivePadding15,
            hasShadow: true,
            isFilled: true,
            buttonColor: ColorConstants().primaryColor,
          ),
          const SizedBox(
            height: 20,
          )
        ],
      )),
    );
  }
}
