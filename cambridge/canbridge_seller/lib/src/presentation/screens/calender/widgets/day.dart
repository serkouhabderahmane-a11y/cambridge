import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class DayWidget extends StatelessWidget {
  DayWidget({super.key, required this.day, required this.condition});

  String day;
  bool condition;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
          left: constants.responsivePadding20,
          right: constants.responsivePadding20,
          top: constants.responsivePadding5,
          bottom: constants.responsivePadding5),
      decoration: BoxDecoration(
          color: condition
              ? ColorConstants().primaryColor
              : ColorConstants().secondaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(5)),
      child: Text(
        day,
        style: TextStyle(
            color: condition
                ? ColorConstants().screenColor
                : ColorConstants().secondaryColor,
            fontSize: constants.responsiveFontSize14,
            fontWeight: FontWeight.w400),
      ),
    );
  }
}
