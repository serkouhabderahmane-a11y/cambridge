import 'package:flutter/material.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class TimeCardWidget extends StatelessWidget {
  TimeCardWidget(
      {super.key,
      required this.time,
      required this.onPressedFunction,
      required this.condition});

  bool condition;
  String time;
  Function() onPressedFunction;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressedFunction,
      child: Container(
        padding: EdgeInsets.only(
            top: constants.responsivePadding5,
            bottom: constants.responsivePadding5,
            left: constants.responsivePadding15,
            right: constants.responsivePadding15),
        decoration: BoxDecoration(
            color: condition
                ? ColorConstants().primaryColor
                : ColorConstants().secondaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(5)),
        child: Text(
          time,
          style: TextStyle(
              color: condition
                  ? ColorConstants().screenColor
                  : ColorConstants().secondaryColor,
              fontWeight: FontWeight.w500,
              fontSize: constants.responsiveFontSize14),
        ),
      ),
    );
  }
}
