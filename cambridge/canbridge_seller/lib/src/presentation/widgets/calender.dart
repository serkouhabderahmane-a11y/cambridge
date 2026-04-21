import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';

class CalenderWidget extends StatelessWidget {
  CalenderWidget({super.key, required this.onDateSelected});

  Function(String) onDateSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            onDateSelected(arg.value.toString().split(" ")[0]);
            // date = arg.value.toString().split(" ")[0];
            // setState(() {});
          }
        },
        selectionMode: DateRangePickerSelectionMode.single,
        initialSelectedRange: PickerDateRange(
            DateTime.now().subtract(const Duration(days: 4)),
            DateTime.now().add(const Duration(days: 3))),
      ),
    );
  }
}
