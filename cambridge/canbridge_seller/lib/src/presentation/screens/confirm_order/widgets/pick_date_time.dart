import 'package:canbridge_seller_clean/src/presentation/screens/confirm_order/widgets/time_card.dart';
import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/calender.dart';
import '../../../widgets/heading.dart';
import '../../../widgets/text_button.dart';

class PickDateTimeDialog extends StatefulWidget {
  const PickDateTimeDialog({super.key});

  @override
  State<PickDateTimeDialog> createState() => _PickDateTimeDialogState();
}

class _PickDateTimeDialogState extends State<PickDateTimeDialog> {
  String date = DateTime.now().toString().split(" ")[0];
  String time = "1";
  String timePeriod = "AM";

  updateTime(String time) {
    this.time = time;
    setState(() {});
  }

  updateTimePeriod(String timePeriod) {
    this.timePeriod = timePeriod;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: constants.responsivePadding20),
              child: HeadingWidget(
                title: "Pick Date & Time",
                color: ColorConstants().secondaryColor,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Padding(
              padding: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  bottom: constants.responsivePadding20),
              child: Text(
                "Pick date",
                style: TextStyle(
                    fontSize: constants.responsiveFontSize15,
                    fontWeight: FontWeight.w600),
              ),
            ),
            CalenderWidget(
              onDateSelected: (selectedDate) {
                date = selectedDate;
                setState(() {});
              },
            ),
            Padding(
              padding: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  top: constants.responsivePadding20,
                  bottom: constants.responsivePadding20),
              child: Text(
                "Pick Time",
                style: TextStyle(
                    fontSize: constants.responsiveFontSize15,
                    fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  right: constants.responsivePadding20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TimeCardWidget(
                    time: "1",
                    onPressedFunction: () => updateTime("1"),
                    condition: time == "1",
                  ),
                  TimeCardWidget(
                    time: "2",
                    onPressedFunction: () => updateTime("2"),
                    condition: time == "2",
                  ),
                  TimeCardWidget(
                    time: "3",
                    onPressedFunction: () => updateTime("3"),
                    condition: time == "3",
                  ),
                  TimeCardWidget(
                    time: "4",
                    onPressedFunction: () => updateTime("4"),
                    condition: time == "4",
                  ),
                  TimeCardWidget(
                    time: "5",
                    onPressedFunction: () => updateTime("5"),
                    condition: time == "5",
                  ),
                  TimeCardWidget(
                    time: "6",
                    onPressedFunction: () => updateTime("6"),
                    condition: time == "6",
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Padding(
              padding: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  right: constants.responsivePadding20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TimeCardWidget(
                    time: "7",
                    onPressedFunction: () => updateTime("7"),
                    condition: time == "7",
                  ),
                  TimeCardWidget(
                    time: "8",
                    onPressedFunction: () => updateTime("8"),
                    condition: time == "8",
                  ),
                  TimeCardWidget(
                    time: "9",
                    onPressedFunction: () => updateTime("9"),
                    condition: time == "9",
                  ),
                  TimeCardWidget(
                    time: "10",
                    onPressedFunction: () => updateTime("10"),
                    condition: time == "10",
                  ),
                  TimeCardWidget(
                    time: "11",
                    onPressedFunction: () => updateTime("11"),
                    condition: time == "11",
                  ),
                  TimeCardWidget(
                    time: "12",
                    onPressedFunction: () => updateTime("12"),
                    condition: time == "12",
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  top: constants.responsivePadding20,
                  bottom: constants.responsivePadding20),
              child: Text(
                "Pick Time Period",
                style: TextStyle(
                    fontSize: constants.responsiveFontSize15,
                    fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                  left: constants.responsivePadding20,
                  right: constants.responsivePadding20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TimeCardWidget(
                    time: "AM",
                    onPressedFunction: () => updateTimePeriod("AM"),
                    condition: timePeriod == "AM",
                  ),
                  TimeCardWidget(
                    time: "PM",
                    onPressedFunction: () => updateTimePeriod("PM"),
                    condition: timePeriod == "PM",
                  ),
                  const SizedBox()
                ],
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            TextButtonWidget(
              buttonWidth: MediaQuery.of(context).size.width,
              function: () {},
              text: 'Save',
              fontSize: constants.responsiveFontSize14,
              padding: constants.responsivePadding15,
              hasShadow: false,
              isFilled: false,
              buttonColor: ColorConstants().primaryColor,
            ),
            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }
}
